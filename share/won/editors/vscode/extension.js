"use strict";

const vscode = require("vscode");
const { spawn } = require("child_process");
const fs = require("fs");
const os = require("os");
const path = require("path");

function detectBinary(configuredPath, binaryName) {
  if (configuredPath && configuredPath.trim().length > 0) {
    return configuredPath.trim();
  }
  const candidates = [];
  if (process.env.WON_HOME) {
    candidates.push(path.join(process.env.WON_HOME, "bin", binaryName));
  }
  const home = os.homedir();
  candidates.push(
    path.join(home, ".won", "bin", binaryName),
    path.join("/usr/local/bin", binaryName),
    path.join("/opt/homebrew/bin", binaryName),
    path.join(home, ".local", "bin", binaryName)
  );
  for (const c of candidates) {
    try {
      fs.accessSync(c, fs.constants.X_OK);
      return c;
    } catch (_) {}
  }
  return binaryName;
}

class WonLspClient {
  constructor(output) {
    this.output = output;
    this.proc = null;
    this.buffer = Buffer.alloc(0);
    this.nextId = 1;
    this.pending = new Map();
    this.diagnostics = vscode.languages.createDiagnosticCollection("won");
    this.initialized = false;
  }

  start() {
    const cfg = vscode.workspace.getConfiguration("won");
    if (!cfg.get("lsp.enable", true)) {
      this.output.appendLine("[won-lsp] Disabled via won.lsp.enable");
      return;
    }

    const bin = detectBinary(cfg.get("lsp.path", ""), "won");
    const rootUri =
      vscode.workspace.workspaceFolders && vscode.workspace.workspaceFolders.length > 0
        ? vscode.workspace.workspaceFolders[0].uri.toString()
        : null;

    this.output.appendLine(`[won-lsp] Starting: ${bin} lsp`);
    try {
      this.proc = spawn(bin, ["lsp"], { stdio: ["pipe", "pipe", "pipe"] });
    } catch (err) {
      this.output.appendLine(`[won-lsp] Failed to spawn ${bin}: ${err.message}`);
      return;
    }

    this.proc.on("error", (err) => {
      this.output.appendLine(`[won-lsp] Process error: ${err.message}`);
      this.proc = null;
      this.initialized = false;
    });

    this.proc.on("exit", (code, signal) => {
      this.output.appendLine(`[won-lsp] Exited (code=${code}, signal=${signal})`);
      this.proc = null;
      this.initialized = false;
      for (const [, reject] of this.pending.values()) {
        reject(new Error("won lsp process exited"));
      }
      this.pending.clear();
    });

    this.proc.stderr.on("data", (chunk) => {
      this.output.append(chunk.toString("utf8"));
    });

    this.proc.stdout.on("data", (chunk) => this._onData(chunk));

    this.sendRequest("initialize", {
      processId: process.pid,
      rootUri,
      capabilities: {
        textDocument: {
          hover: { contentFormat: ["markdown", "plaintext"] },
          completion: { completionItem: { snippetSupport: false } },
          definition: {},
          documentSymbol: {},
          publishDiagnostics: {}
        }
      }
    })
      .then(() => {
        this.initialized = true;
        this.sendNotification("initialized", {});
        for (const doc of vscode.workspace.textDocuments) {
          if (doc.languageId === "won") {
            this.notifyDidOpen(doc);
          }
        }
      })
      .catch((err) => {
        this.output.appendLine(`[won-lsp] Initialize failed: ${err.message}`);
      });
  }

  stop() {
    if (this.proc) {
      try {
        this.sendNotification("exit", {});
        this.proc.kill();
      } catch (_) {}
      this.proc = null;
    }
    this.initialized = false;
    this.pending.clear();
    this.diagnostics.clear();
  }

  restart() {
    this.stop();
    this.start();
  }

  _writeMessage(obj) {
    if (!this.proc || !this.proc.stdin.writable) {
      return false;
    }
    const body = Buffer.from(JSON.stringify(obj), "utf8");
    const header = Buffer.from(`Content-Length: ${body.length}\r\n\r\n`, "utf8");
    this.proc.stdin.write(Buffer.concat([header, body]));
    return true;
  }

  sendRequest(method, params) {
    const id = this.nextId++;
    return new Promise((resolve, reject) => {
      if (!this._writeMessage({ jsonrpc: "2.0", id, method, params })) {
        reject(new Error("won lsp is not running"));
        return;
      }
      this.pending.set(id, [resolve, reject]);
    });
  }

  sendNotification(method, params) {
    this._writeMessage({ jsonrpc: "2.0", method, params });
  }

  notifyDidOpen(doc) {
    if (!this.initialized || doc.languageId !== "won") return;
    this.sendNotification("textDocument/didOpen", {
      textDocument: {
        uri: doc.uri.toString(),
        languageId: "won",
        version: doc.version,
        text: doc.getText()
      }
    });
  }

  notifyDidChange(doc) {
    if (!this.initialized || doc.languageId !== "won") return;
    this.sendNotification("textDocument/didChange", {
      textDocument: { uri: doc.uri.toString(), version: doc.version },
      contentChanges: [{ text: doc.getText() }]
    });
  }

  notifyDidSave(doc) {
    if (!this.initialized || doc.languageId !== "won") return;
    this.sendNotification("textDocument/didSave", {
      textDocument: { uri: doc.uri.toString() }
    });
  }

  notifyDidClose(doc) {
    if (!this.initialized || doc.languageId !== "won") return;
    this.sendNotification("textDocument/didClose", {
      textDocument: { uri: doc.uri.toString() }
    });
    this.diagnostics.delete(doc.uri);
  }

  _onData(chunk) {
    this.buffer = Buffer.concat([this.buffer, chunk]);
    while (true) {
      const sepIdx = this.buffer.indexOf("\r\n\r\n");
      if (sepIdx === -1) break;
      const headerStr = this.buffer.slice(0, sepIdx).toString("ascii");
      const match = /Content-Length:\s*(\d+)/i.exec(headerStr);
      if (!match) {
        this.buffer = this.buffer.slice(sepIdx + 4);
        continue;
      }
      const len = parseInt(match[1], 10);
      const total = sepIdx + 4 + len;
      if (this.buffer.length < total) break;
      const bodyStr = this.buffer.slice(sepIdx + 4, total).toString("utf8");
      this.buffer = this.buffer.slice(total);
      try {
        this._handleMessage(JSON.parse(bodyStr));
      } catch (err) {
        this.output.appendLine(`[won-lsp] JSON parse error: ${err.message}`);
      }
    }
  }

  _handleMessage(msg) {
    if (typeof msg.id !== "undefined" && this.pending.has(msg.id)) {
      const [resolve, reject] = this.pending.get(msg.id);
      this.pending.delete(msg.id);
      if (msg.error) {
        reject(new Error(msg.error.message || "LSP error"));
      } else {
        resolve(msg.result);
      }
      return;
    }

    if (msg.method === "textDocument/publishDiagnostics" && msg.params) {
      const uri = vscode.Uri.parse(msg.params.uri);
      const diags = (msg.params.diagnostics || []).map((d) => {
        const range = new vscode.Range(
          d.range.start.line,
          d.range.start.character,
          d.range.end.line,
          d.range.end.character
        );
        const sev =
          d.severity === 1
            ? vscode.DiagnosticSeverity.Error
            : d.severity === 2
              ? vscode.DiagnosticSeverity.Warning
              : vscode.DiagnosticSeverity.Information;
        const diag = new vscode.Diagnostic(range, d.message, sev);
        diag.source = "won";
        return diag;
      });
      this.diagnostics.set(uri, diags);
    }
  }
}

let client = null;
let wonTerminal = null;

function runInWonTerminal(commandText) {
  if (!wonTerminal || wonTerminal.exitStatus !== undefined) {
    wonTerminal = vscode.window.createTerminal("WON");
  }
  wonTerminal.show(true);
  wonTerminal.sendText(commandText);
}

function getActiveWonFile() {
  const editor = vscode.window.activeTextEditor;
  if (!editor || editor.document.languageId !== "won") {
    vscode.window.showWarningMessage("Open a .won file first.");
    return null;
  }
  return editor.document.uri.fsPath;
}

function shellQuote(p) {
  return "'" + p.replace(/'/g, "'\\''") + "'";
}

function activate(context) {
  const output = vscode.window.createOutputChannel("WON Language Server");
  client = new WonLspClient(output);
  client.start();

  const selector = { language: "won", scheme: "file" };

  context.subscriptions.push(
    output,
    client.diagnostics,
    vscode.commands.registerCommand("won.restartLsp", () => client.restart()),
    vscode.commands.registerCommand("won.buildFile", () => {
      const file = getActiveWonFile();
      if (!file) return;
      const cfg = vscode.workspace.getConfiguration("won");
      const wonc = detectBinary(cfg.get("compiler.path", ""), "wonc");
      const outBin = file.replace(/\.won$/, "");
      runInWonTerminal(`${shellQuote(wonc)} build -o ${shellQuote(outBin)} ${shellQuote(file)}`);
    }),
    vscode.commands.registerCommand("won.runFile", () => {
      const file = getActiveWonFile();
      if (!file) return;
      const cfg = vscode.workspace.getConfiguration("won");
      const wonc = detectBinary(cfg.get("compiler.path", ""), "wonc");
      const outBin = path.join(os.tmpdir(), path.basename(file, ".won"));
      runInWonTerminal(`${shellQuote(wonc)} build -o ${shellQuote(outBin)} ${shellQuote(file)} && ${shellQuote(outBin)}`);
    }),
    vscode.commands.registerCommand("won.sealBuildFile", () => {
      const file = getActiveWonFile();
      if (!file) return;
      const cfg = vscode.workspace.getConfiguration("won");
      const wonc = detectBinary(cfg.get("compiler.path", ""), "wonc");
      const outBin = file.replace(/\.won$/, "") + "_sealed";
      runInWonTerminal(`${shellQuote(wonc)} build --seal-caps -o ${shellQuote(outBin)} ${shellQuote(file)}`);
    }),
    vscode.commands.registerCommand("won.auditFile", () => {
      const file = getActiveWonFile();
      if (!file) return;
      const cfg = vscode.workspace.getConfiguration("won");
      const wonc = detectBinary(cfg.get("compiler.path", ""), "wonc");
      runInWonTerminal(`${shellQuote(wonc)} audit ${shellQuote(file)}`);
    }),
    vscode.workspace.onDidOpenTextDocument((doc) => client.notifyDidOpen(doc)),
    vscode.workspace.onDidChangeTextDocument((e) => client.notifyDidChange(e.document)),
    vscode.workspace.onDidSaveTextDocument((doc) => client.notifyDidSave(doc)),
    vscode.workspace.onDidCloseTextDocument((doc) => client.notifyDidClose(doc)),
    vscode.languages.registerHoverProvider(selector, {
      async provideHover(doc, pos) {
        if (!client.initialized) return null;
        try {
          const res = await client.sendRequest("textDocument/hover", {
            textDocument: { uri: doc.uri.toString() },
            position: { line: pos.line, character: pos.character }
          });
          if (!res || !res.contents) return null;
          const text = typeof res.contents === "string" ? res.contents : res.contents.value || "";
          return text ? new vscode.Hover(new vscode.MarkdownString(text)) : null;
        } catch (_) {
          return null;
        }
      }
    }),
    vscode.languages.registerDefinitionProvider(selector, {
      async provideDefinition(doc, pos) {
        if (!client.initialized) return null;
        try {
          const res = await client.sendRequest("textDocument/definition", {
            textDocument: { uri: doc.uri.toString() },
            position: { line: pos.line, character: pos.character }
          });
          if (!res) return null;
          const locs = Array.isArray(res) ? res : [res];
          return locs.map(
            (l) =>
              new vscode.Location(
                vscode.Uri.parse(l.uri),
                new vscode.Range(
                  l.range.start.line,
                  l.range.start.character,
                  l.range.end.line,
                  l.range.end.character
                )
              )
          );
        } catch (_) {
          return null;
        }
      }
    }),
    vscode.languages.registerCompletionItemProvider(
      selector,
      {
        async provideCompletionItems(doc, pos) {
          if (!client.initialized) return [];
          try {
            const res = await client.sendRequest("textDocument/completion", {
              textDocument: { uri: doc.uri.toString() },
              position: { line: pos.line, character: pos.character }
            });
            const items = Array.isArray(res) ? res : (res && res.items) || [];
            return items.map((it) => new vscode.CompletionItem(it.label, vscode.CompletionItemKind.Function));
          } catch (_) {
            return [];
          }
        }
      },
      ".",
      ":"
    ),
    vscode.languages.registerDocumentSymbolProvider(selector, {
      async provideDocumentSymbols(doc) {
        if (!client.initialized) return [];
        try {
          const res = await client.sendRequest("textDocument/documentSymbol", {
            textDocument: { uri: doc.uri.toString() }
          });
          if (!Array.isArray(res)) return [];
          return res.map((s) => {
            const r = s.range || (s.location && s.location.range);
            const range = r
              ? new vscode.Range(r.start.line, r.start.character, r.end.line, r.end.character)
              : new vscode.Range(0, 0, 0, 0);
            return new vscode.SymbolInformation(s.name, vscode.SymbolKind.Function, "", new vscode.Location(doc.uri, range));
          });
        } catch (_) {
          return [];
        }
      }
    })
  );
}

function deactivate() {
  if (client) {
    client.stop();
  }
}

module.exports = { activate, deactivate };
