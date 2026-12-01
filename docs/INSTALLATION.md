# Installation

## Purpose
Install the Linux executable and prepare user configuration.

## Intended Audience
Linux administrators.

Install Docker with Compose v2 and AGE if encrypted variables are needed.
For a release archive, verify its SHA-256 checksum using `sha256sum -c`,
extract it, enter its directory, and run `bash scripts/install.sh` as your
normal user. The installer uses sudo only for binary installation.

For source builds, install Rust with Cargo, a native C linker and, for
cross-compiling ARM64 on AMD64, `gcc-aarch64-linux-gnu` and the Rust target
`aarch64-unknown-linux-gnu`. Run `bash scripts/build.sh native`, then
`bash scripts/install.sh`.

Edit `~/.config/sacntr_mgr.toml`. Existing configuration is never
replaced. Validate with `sacntr_mgr --validate-config`.

## Migration from the original application

Before installing, copy the old `~/.config/sacntr_mgr/sacntr_mgr.toml`
to the new `~/.config/sacntr_mgr.toml` only if the destination does not
exist. Keep the original. Edit the new copy: change each top-level
`[stacks.NAME]` and `[stacks.NAME.env]` to `[services.NAME]` and
`[services.NAME.env]`. Preserve existing `compose`, `project_name`,
`runtime`, secrets and environment values. Validate with the candidate
binary before installing. There is no legacy schema alias.

## Uninstall

Run `bash scripts/uninstall.sh`. This preserves configurations and does
not stop or remove containers.
