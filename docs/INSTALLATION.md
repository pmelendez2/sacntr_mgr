<!-- SPDX-License-Identifier: MIT -->

# Install on Linux

**Purpose:** Install a verified release, prepare configuration and validate readiness before managing standalone Compose projects.

**Intended audience:** Linux users and administrators.

Development target: <!-- current-version:sacntr_mgr -->0.1.1<!-- /current-version:sacntr_mgr -->

## 1. Prerequisites

Use a compatible 64-bit Linux GNU libc environment with Docker Engine,
Docker Compose v2, Bash, `curl`, `tar`, `sha256sum` and `install`. AGE is
required only for services that declare encrypted variables. The normal
user must be authorized to operate Docker. The default binary installation
uses `sudo`; do not run the installer itself with sudo.

```bash
uname -m
docker compose version
```

| Architecture | `uname -m` | Release target |
| --- | --- | --- |
| AMD64 | `x86_64` | `x86_64-unknown-linux-gnu` |
| ARM64 | `aarch64` | `aarch64-unknown-linux-gnu` |

## 2. Download and install a published release

Select a published version from the
[official releases page](https://github.com/pmelendez2/sacntr_mgr/releases).
The commands below use the source release target. Do not use a version
until its release assets are available. Run the appropriate block on the
matching Linux architecture, as your normal user. Each block stops if a
command fails and uses a new temporary download directory.

### AMD64

```bash
(
    VERSION=0.1.1
    NAME="sacntr_mgr-$VERSION-x86_64-unknown-linux-gnu"
    BASE="https://github.com/pmelendez2/sacntr_mgr/releases/download/v$VERSION"
    WORK=$(mktemp -d) || exit 1
    cd "$WORK" || exit 1
    curl -fLO "$BASE/$NAME.tar.gz" || exit 1
    curl -fLO "$BASE/$NAME.tar.gz.sha256" || exit 1
    sha256sum -c "$NAME.tar.gz.sha256" || exit 1
    tar -xzf "$NAME.tar.gz" || exit 1
    cd "$NAME" || exit 1
    bash scripts/install.sh || exit 1
    /usr/local/bin/sacntr_mgr --version || exit 1
    printf 'Extracted release: %s\n' "$PWD"
)
```

### ARM64

```bash
(
    VERSION=0.1.1
    NAME="sacntr_mgr-$VERSION-aarch64-unknown-linux-gnu"
    BASE="https://github.com/pmelendez2/sacntr_mgr/releases/download/v$VERSION"
    WORK=$(mktemp -d) || exit 1
    cd "$WORK" || exit 1
    curl -fLO "$BASE/$NAME.tar.gz" || exit 1
    curl -fLO "$BASE/$NAME.tar.gz.sha256" || exit 1
    sha256sum -c "$NAME.tar.gz.sha256" || exit 1
    tar -xzf "$NAME.tar.gz" || exit 1
    cd "$NAME" || exit 1
    bash scripts/install.sh || exit 1
    /usr/local/bin/sacntr_mgr --version || exit 1
    printf 'Extracted release: %s\n' "$PWD"
)
```

Keep the extracted directory for the uninstall script and example
configuration. The installer behavior described below applies to the
corrected source and releases containing the installer fix; the original
0.1.0 archive does not contain this correction.

The installer creates `~/.config/sacntr_mgr/` with mode 0700 when absent.
New configuration files are created with mode 0600 at:

    ~/.config/sacntr_mgr/sacntr_mgr.toml

Existing configuration directory and file permissions are preserved.
Existing configuration is preserved without modification. Installation
continues even if the existing configuration is invalid.

When an existing configuration is detected, the installer displays the
absolute path to the distributed example
configuration. Compare the example with your existing configuration
to identify new or changed settings.

Configuration validation is a separate operation performed using
`sacntr_mgr --validate-config` before managing services.

Users upgrading from the original implementation should review their
configuration table names. The independent release uses `services`
instead of `stacks`. Update the table names where required while
preserving existing service definitions and settings. The installer
does not automatically modify existing configuration.

## 3. Configure and verify

Edit your configuration file to reference your actual Compose projects. See
[configuration reference](../examples/CONFIG_TOML.md) for all sections.

```bash
vi "$HOME/.config/sacntr_mgr/sacntr_mgr.toml"
sacntr_mgr --validate-config &&
sacntr_mgr -l &&
sacntr_mgr -l all --dry-run
```

The example is fictional. Schema validation does not verify live Compose
files, Docker access or AGE credentials. Review the preview before operating
on real projects. See [usage](USAGE.md).

## 4. Alternative: build from source

Install Git, Rust with Cargo, and a native C linker. From a source checkout
of the desired version, run:

```bash
bash scripts/build.sh native && bash scripts/install.sh
```

For cross-builds from AMD64, install `gcc-aarch64-linux-gnu`,
`libc6-dev-arm64-cross` and the Rust ARM64 target. See the
[development guide](DEVELOPMENT.md) for repository verification.

## 5. Alternate installation destination

From the extracted archive or built source root:

```bash
SACNTR_MGR_INSTALL_DIR="$HOME/.local/bin" bash scripts/install.sh
"$HOME/.local/bin/sacntr_mgr" --version
```

Ensure the directory is on your PATH if using the bare command name.
The default destination is `/usr/local/bin`.

## 6. Uninstall

From the extracted archive or source root, run:

```bash
bash scripts/uninstall.sh
```

For an alternate installation, use the same destination:

```bash
SACNTR_MGR_INSTALL_DIR="$HOME/.local/bin" bash scripts/uninstall.sh
```

Uninstallation removes the executable only. It preserves user configuration
and does not stop or remove containers.
