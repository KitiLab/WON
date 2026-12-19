(function () {
  "use strict";

  const SCENARIOS = [
    {
      id: "project",
      label: "1. Project & Doctor",
      file: "won.toml",
      cmd: "won new hello_won && cd hello_won && won doctor",
      code: `[package]\nname = "hello_won"\nversion = "0.1.0"\nedition = "2026"\n\n[capabilities]\nallow = ["stdio"]`,
      output: [
        "$ won new hello_won && cd hello_won && won doctor",
        "Created WON project 'hello_won' (Edition 2026)",
        "  ├── won.toml",
        "  └── src/main.won",
        "",
        "WON Doctor (v4.7.0):",
        "  compiler : ~/.won/bin/wonc (KATS NOVA Native, Stage 2 == Stage 3)",
        "  stdlib   : ~/.won/std (59 core modules, zero-unsafe API)",
        "  target   : linux-x86_64-gnu (ELF64, SSE2)",
        "  lsp      : won lsp (ready)",
        "  status   : OK"
      ]
    },
    {
      id: "hello",
      label: "2. Native Build (16.7 ms)",
      file: "hello.won",
      cmd: "wonc build -o /tmp/hello hello.won && /tmp/hello",
      code: `fn main() -> i32:\n    println("Hello from WON 4.7.0 KATS NOVA!")\n    return 0`,
      output: [
        "$ wonc build -o /tmp/hello hello.won && /tmp/hello",
        "[kats] compiled hello.won -> /tmp/hello (16.7 ms, 18,368 B, zero C compiler)",
        "Hello from WON 4.7.0 KATS NOVA!"
      ]
    },
    {
      id: "types",
      label: "3. Variables & f-Strings",
      file: "types.won",
      cmd: "wonc build -o /tmp/types types.won && /tmp/types",
      code: `const MAX_LIMIT: i64 = 100\n\nfn main() -> i32:\n    let name = "Wontis"\n    var score: i64 = 84\n    score = score + 16\n    println(f"{name}: score={score}/{MAX_LIMIT}")\n    return 0`,
      output: [
        "$ wonc build -o /tmp/types types.won && /tmp/types",
        "[kats] compiled types.won -> /tmp/types (16.4 ms, 18,416 B)",
        "Wontis: score=100/100"
      ]
    },
    {
      id: "modules",
      label: "4. Structs & impl",
      file: "counter.won",
      cmd: "wonc build -o /tmp/counter counter.won && /tmp/counter",
      code: `struct Counter:\n    value: i64\n\nimpl Counter:\n    fn new(start: i64) -> Counter:\n        return Counter { value: start }\n\n    fn add(&mut self, delta: i64):\n        self.value = self.value + delta\n\n    fn get(&self) -> i64:\n        return self.value\n\nfn main() -> i32:\n    var c = Counter::new(10)\n    c.add(32)\n    println(f"counter = {c.get()}")\n    return 0`,
      output: [
        "$ wonc build -o /tmp/counter counter.won && /tmp/counter",
        "[kats] compiled counter.won -> /tmp/counter (17.1 ms, 18,512 B)",
        "counter = 42"
      ]
    },
    {
      id: "stdlib",
      label: "5. Stdlib (JSON + Sort)",
      file: "json_demo.won",
      cmd: "wonc build -o /tmp/json_demo json_demo.won && /tmp/json_demo",
      code: `import std::json::json\nimport std::strings::string\n\nfn main() -> i32:\n    var raw = string::string_from("{\\"service\\":\\"wonkv\\",\\"ports\\":[8080,8443]}")\n    var doc = json::parse_string(&raw)\n    var q = string::string_from("ports.1")\n    let node = json::query_path(&doc, &q)\n    println(f"https port = {json::as_i64(&doc, node).unwrap_or(0)}")\n    q.release()\n    raw.release()\n    return 0`,
      output: [
        "$ wonc build -o /tmp/json_demo json_demo.won && /tmp/json_demo",
        "[kats] compiled json_demo.won -> /tmp/json_demo (24.3 ms, 29,184 B)",
        "https port = 8443"
      ]
    },
    {
      id: "errors",
      label: "6. Result & Match",
      file: "errors.won",
      cmd: "wonc build -o /tmp/errors errors.won && /tmp/errors",
      code: `enum MathErr:\n    DivByZero\n\nfn safe_div(a: i64, b: i64) -> Result[i64, MathErr]:\n    if b == 0:\n        return Result::Err(MathErr::DivByZero)\n    return Result::Ok(a / b)\n\nfn main() -> i32:\n    let v = match safe_div(84, 2):\n        Result::Ok(n) => n\n        Result::Err(MathErr::DivByZero) => -1\n    println(f"safe_div(84, 2) = {v}")\n    return 0`,
      output: [
        "$ wonc build -o /tmp/errors errors.won && /tmp/errors",
        "[kats] compiled errors.won -> /tmp/errors (16.9 ms, 18,464 B)",
        "safe_div(84, 2) = 42"
      ]
    },
    {
      id: "concurrency",
      label: "7. Zero-GIL Concurrency",
      file: "sync_demo.won",
      cmd: "wonc build -o /tmp/sync_demo sync_demo.won && /tmp/sync_demo",
      code: `import std::sync::spsc\nimport std::sync::sync\n\nfn main() -> i32:\n    var atom = sync::atomic_i64_new(40)\n    let _ = sync::atomic_i64_fetch_add(&mut atom, 2)\n    var q = spsc::spsc_new(16)\n    let _ = spsc::spsc_push(&mut q, sync::atomic_i64_load(&atom))\n    var out: i64 = 0\n    if spsc::spsc_pop(&mut q, &mut out):\n        println(f"lock-free ring pop = {out}")\n    spsc::spsc_free(&mut q)\n    return 0`,
      output: [
        "$ wonc build -o /tmp/sync_demo sync_demo.won && /tmp/sync_demo",
        "[kats] compiled sync_demo.won -> /tmp/sync_demo (19.2 ms, 21,248 B)",
        "lock-free ring pop = 42"
      ]
    },
    {
      id: "cinterop",
      label: "8. C Interop & Audit",
      file: "clock.won",
      cmd: "wonc audit --allow-caps=ffi,time clock.won",
      code: `#import <won_rt.h>\n\nfn main() -> i32:\n    var ns: i64 = 0\n    unsafe:\n        ns = won_rt::won_rt_time_monotonic_ns()\n    println(f"monotonic_ns > 0: {ns > 0}")\n    return 0`,
      output: [
        "$ wonc audit --allow-caps=ffi,time clock.won",
        "{",
        '  "file": "clock.won",',
        '  "unsafe_blocks": 1,',
        '  "detected_caps": ["ffi", "time"],',
        '  "allowed_caps": ["ffi", "time"],',
        '  "status": "PASS"',
        "}"
      ]
    },
    {
      id: "seal",
      label: "9. Silicon + Kernel Seal",
      file: "signer.won",
      cmd: "wonc build --seal-caps -o /tmp/signer signer.won && /tmp/signer",
      code: `import std::crypto::sha256\nimport std::security::seal\nimport std::strings::string\n\nfn main() -> i32:\n    var vault = seal::vault_new(4096 as u64)\n    let _ = seal::vault_write_str(&vault, 0 as u64, "signing-key-2026")\n    let _ = seal::lockdown_compute_only()\n\n    var key = seal::vault_read_string(&vault, 0 as u64, 16 as u64)\n    var msg = string::string_from("authorize:tx:9981")\n    var mac = sha256::hmac_sha256_string(&key, &msg)\n    mac.println()\n    mac.release()\n    msg.release()\n    key.release()\n    seal::vault_destroy(&mut vault)\n    return 0`,
      output: [
        "$ wonc build --seal-caps -o /tmp/signer signer.won && /tmp/signer",
        "[seal-caps] injected startup seccomp-bpf lockdown (no execve, no socket, no ptrace, no W+X)",
        "[kats] compiled signer.won -> /tmp/signer (22.8 ms, 27,648 B)",
        "9f8e4c1a7b3d205e6a1c8b4f90d2e3a5c7b1f0e8d4a2c6b9e1f3a5d7c9b0e2a4"
      ]
    },
    {
      id: "diagnostics",
      label: "10. Diagnostics & AI Graph",
      file: "proofs.won",
      cmd: "wonc check --format=json proofs.won && wonc graph proofs.won",
      code: `fn safe_ratio(a: i64, b: i64) -> i64:\n    if b == 0:\n        return 0\n    return a / b\n\nfn main() -> i32:\n    println(f"ratio = {safe_ratio(84, 2)}")\n    return 0`,
      output: [
        "$ wonc check --format=json proofs.won",
        '{"status":"ok","diagnostics":[],"unsafe_blocks":0}',
        "$ wonc graph proofs.won",
        "{",
        '  "schema": "won.graph/v1",',
        '  "functions": [',
        '    {"name": "safe_ratio", "pure": true, "proofs": {"div_non_zero": 1}},',
        '    {"name": "main", "pure": false, "calls": ["safe_ratio"]}',
        "  ]",
        "}"
      ]
    }
  ];

  function initPlayground(root) {
    if (root.dataset.wonPgInit === "1") return;
    root.dataset.wonPgInit = "1";
    const tabsEl = root.querySelector(".won-pg-tabs");
    const fileEl = root.querySelector(".won-pg-filename");
    const codeEl = root.querySelector(".won-pg-code");
    const termEl = root.querySelector(".won-pg-terminal");
    const inputEl = root.querySelector(".won-pg-input");
    const runBtn = root.querySelector(".won-pg-run");
    const clearBtn = root.querySelector(".won-pg-clear");

    if (!tabsEl || !codeEl || !termEl) return;

    let current = SCENARIOS[0];

    function appendLines(lines) {
      for (const line of lines) {
        const div = document.createElement("div");
        div.className = line.startsWith("$ ")
          ? "won-pg-line is-cmd"
          : line.startsWith("[kats]") || line.startsWith("[seal-caps]")
            ? "won-pg-line is-meta"
            : "won-pg-line";
        div.textContent = line;
        termEl.appendChild(div);
      }
      termEl.scrollTop = termEl.scrollHeight;
    }

    function selectScenario(sc) {
      current = sc;
      fileEl.textContent = sc.file;
      codeEl.textContent = sc.code;
      tabsEl.querySelectorAll("button").forEach((b) => {
        b.classList.toggle("is-active", b.dataset.id === sc.id);
      });
      termEl.innerHTML = "";
      appendLines(sc.output);
    }

    SCENARIOS.forEach((sc) => {
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "won-pg-tab";
      btn.dataset.id = sc.id;
      btn.textContent = sc.label;
      btn.addEventListener("click", () => selectScenario(sc));
      tabsEl.appendChild(btn);
    });

    if (runBtn) {
      runBtn.addEventListener("click", () => {
        termEl.innerHTML = "";
        appendLines(current.output);
      });
    }

    if (clearBtn) {
      clearBtn.addEventListener("click", () => {
        termEl.innerHTML = "";
        appendLines(["[simulation cleared — type 'help' or pick a scenario tab above]"]);
      });
    }

    if (inputEl) {
      inputEl.addEventListener("keydown", (e) => {
        if (e.key !== "Enter") return;
        const raw = inputEl.value.trim();
        inputEl.value = "";
        if (!raw) return;

        if (raw === "clear") {
          termEl.innerHTML = "";
          return;
        }
        if (raw === "help") {
          appendLines([
            "$ help",
            "Available simulated commands:",
            "  help                          Show this help",
            "  ls                            List scenario files",
            "  cat                           Print active source file",
            "  won doctor                    Inspect toolchain health",
            "  wonc build                    Simulate KATS NOVA native build",
            "  wonc build --seal-caps        Simulate Silicon + Kernel Seal build",
            "  wonc audit                    Simulate capability audit JSON",
            "  wonc graph                    Simulate won.graph/v1 semantic graph",
            "  clear                         Clear terminal"
          ]);
          return;
        }
        if (raw === "ls") {
          appendLines(["$ ls", SCENARIOS.map((s) => s.file).join("  ")]);
          return;
        }
        if (raw === "cat" || raw.startsWith("cat ")) {
          appendLines(["$ " + raw, ...current.code.split("\n")]);
          return;
        }
        if (raw.startsWith("won doctor")) {
          appendLines(SCENARIOS[0].output);
          return;
        }
        if (raw.includes("--seal-caps")) {
          appendLines(SCENARIOS[8].output);
          return;
        }
        if (raw.startsWith("wonc audit")) {
          appendLines(SCENARIOS[7].output);
          return;
        }
        if (raw.startsWith("wonc graph")) {
          appendLines(SCENARIOS[9].output);
          return;
        }
        if (raw.startsWith("wonc build")) {
          appendLines(current.output);
          return;
        }
        appendLines([
          "$ " + raw,
          `[simulation] Unknown command '${raw}'. Type 'help' or click a scenario tab above.`
        ]);
      });
    }

    selectScenario(SCENARIOS[0]);
  }

  function boot() {
    document.querySelectorAll("[data-won-playground]").forEach(initPlayground);
  }

  if (typeof document$ !== "undefined" && document$ && typeof document$.subscribe === "function") {
    document$.subscribe(boot);
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", boot);
  } else {
    boot();
  }
  if (typeof MutationObserver !== "undefined" && document.body) {
    new MutationObserver(boot).observe(document.body, { childList: true, subtree: true });
  }
})();
