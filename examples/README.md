# Configuration example

Copy `sacntr_mgr.example.toml` to `~/.config/sacntr_mgr.toml` and edit it.
The template uses fictional paths and names; it is not a live deployment.
Each `[services.NAME]` identifies a complete Compose project, not a single
Compose YAML service. Set `compose` to an existing Compose file and
`project_name` to its project name. Set `runtime.since_time` and `log_tail`
for logs. Optional `[services.NAME.env]` contains non-secret variables.
Use the `secrets` list for required environment variable names; values
belong in the encrypted file, not the TOML. The decrypted format is
KEY=VALUE, optionally prefixed by export and enclosed in matching quotes.
Configure `age_file`, `identity_dir`, and `identity_suffix`; optional
`identity_names` maps hostnames to identity names. Paths are literal;
use absolute paths appropriate to your system. `all` is reserved.
Validate with `sacntr_mgr --validate-config` before use.
