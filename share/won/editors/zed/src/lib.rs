use zed_extension_api as zed;

struct WonExtension;

impl WonExtension {
    fn resolve_won_binary(&self, worktree: &zed::Worktree) -> zed::Result<String> {
        if let Some(path) = worktree.which("won") {
            return Ok(path);
        }
        let env = worktree.shell_env();
        for (k, v) in &env {
            if k == "WON_HOME" && !v.is_empty() {
                return Ok(format!("{}/bin/won", v.trim_end_matches('/')));
            }
        }
        for (k, v) in &env {
            if k == "HOME" && !v.is_empty() {
                return Ok(format!("{}/.won/bin/won", v.trim_end_matches('/')));
            }
        }
        Err("Could not find `won` binary in PATH, $WON_HOME/bin, or ~/.won/bin. Install WON from https://github.com/KitiLab/WON".to_string())
    }
}

impl zed::Extension for WonExtension {
    fn new() -> Self {
        Self
    }

    fn language_server_command(
        &mut self,
        _language_server_id: &zed::LanguageServerId,
        worktree: &zed::Worktree,
    ) -> zed::Result<zed::Command> {
        let bin = self.resolve_won_binary(worktree)?;
        Ok(zed::Command {
            command: bin,
            args: vec!["lsp".to_string()],
            env: worktree.shell_env(),
        })
    }
}

zed::register_extension!(WonExtension);
