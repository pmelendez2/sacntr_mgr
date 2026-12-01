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
cross-compiling ARM64 on AMD64, `gcc-aarch64-linux-gnu`, `libc6-dev-arm64-cross` and the Rust target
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


## Release archive installation

Download the archive and corresponding SHA-256 checksum for your
Linux architecture from the project releases page.

For AMD64, the installation sequence is:

```bash
VERSION=0.1.0
NAME="sacntr_mgr-$VERSION-x86_64-unknown-linux-gnu"

sha256sum -c "$NAME.tar.gz.sha256"
tar -xzf "$NAME.tar.gz"
cd "$NAME"
bash scripts/install.sh
sacntr_mgr --version
sacntr_mgr --validate-config
```

For ARM64, substitute `aarch64-unknown-linux-gnu` for the target.

Edit the installed example before executing live container operations.

## Alternate installation destination

The installer and uninstaller support `SACNTR_MGR_INSTALL_DIR` for
user-managed installation directories and isolated testing.

The default destination remains `/usr/local/bin`.

Use the same alternate destination for installation and uninstallation.
