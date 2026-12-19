# Interactive CLI Demonstrations

Explore **WON `v4.6.0` (`4.6.A` KATS NOVA)** across 10 guided scenarios — from creating a project and compiling ~17 ms native binaries to capability auditing, Silicon + Kernel Seal, and `won.graph/v1` semantic graphs.

!!! info "Transparent Simulation Notice"
    Because native ELF64/Mach-O binaries, `seccomp-bpf`, and Intel MPK/PKU hardware keys cannot execute inside a browser tab, the terminal below is an **interactive client-side simulation** whose outputs are grounded in real `wonc` / `won` v4.6.0 KATS NOVA runs. To execute natively on Linux or macOS, install WON in one command from the [Quickstart](getting-started.md).

<div class="won-pg" data-won-playground>
  <div class="won-pg-header">
    <div class="won-pg-brand">
      <img src="../assets/wontis-avatar.png" alt="Wontis — WON Mascot" class="won-pg-avatar" />
      <div>
        <div class="won-pg-title">WON Interactive CLI Sandbox</div>
        <div class="won-pg-sub">Interactive Simulation · Verified against <code>wonc</code> v4.6.0 KATS NOVA</div>
      </div>
    </div>
    <div class="won-pg-actions">
      <button type="button" class="won-btn won-btn-primary won-pg-run">Run Scenario</button>
      <button type="button" class="won-btn won-btn-secondary won-pg-clear">Clear</button>
    </div>
  </div>

  <div class="won-pg-tabs" role="tablist" aria-label="WON CLI Scenarios"></div>

  <div class="won-pg-panes">
    <div class="won-pg-pane">
      <div class="won-pg-pane-bar">
        <span class="won-pg-dot"></span>
        <span class="won-pg-filename">won.toml</span>
      </div>
      <pre class="won-pg-code"></pre>
    </div>
    <div class="won-pg-pane">
      <div class="won-pg-pane-bar">
        <span class="won-pg-dot is-term"></span>
        <span>Simulated Terminal (type <code>help</code>, <code>won doctor</code>, <code>wonc build --seal-caps</code>, <code>wonc graph</code>)</span>
      </div>
      <div class="won-pg-terminal" aria-live="polite"></div>
      <div class="won-pg-prompt">
        <span>$</span>
        <input type="text" class="won-pg-input" placeholder="Type a command (e.g. help, won doctor, wonc audit) and press Enter..." aria-label="Simulated WON terminal input" />
      </div>
    </div>
  </div>
</div>

## Run These Locally on Real Hardware

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
won doctor
bash tools/verify_all.sh
```
