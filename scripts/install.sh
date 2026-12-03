#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Install sacntr_mgr from a source build or release package.
# Preserve existing user configuration.

set -euo pipefail

# Locate the source checkout or extracted release package.

cd "$(dirname "$0")/.."

# Require installation from a normal user account.

if [[ $(id -u) == 0 ]]; then
    echo "Run as your normal user, not sudo." >&2
    exit 1
fi

# Determine the supported native architecture.

case $(uname -m) in
    x86_64)
        arch=x86_64-unknown-linux-gnu
        ;;

    aarch64)
        arch=aarch64-unknown-linux-gnu
        ;;

    *)
        echo "ERROR: Unsupported architecture." >&2
        exit 1
        ;;
esac

# Locate the packaged or locally built executable.

bin=bin/sacntr_mgr

if [[ ! -f "$bin" ]]; then
    bin="target/$arch/release/sacntr_mgr"

    if [[ ! -f "$bin" ]]; then
        bin=target/release/sacntr_mgr
    fi
fi

if [[ ! -x "$bin" ]]; then
    echo "ERROR: Build the application first." >&2
    exit 1
fi

"$bin" --version

# Establish the canonical configuration directory.
# Preserve existing directory and file permissions.

config_dir="$HOME/.config/sacntr_mgr"
config="$config_dir/sacntr_mgr.toml"

if [[ ! -d "$config_dir" ]]; then
    (
        umask 077
        mkdir -p "$config_dir"
    )
fi

# Prepare configuration for new installations.
# Existing user configuration must never block an upgrade.

example_config="$PWD/examples/sacntr_mgr.example.toml"

if [[ ! -e "$config" && ! -L "$config" ]]; then
    (
        umask 077
        set -o noclobber
        cat "$example_config" >"$config"
    )

    printf '\nCreated configuration:\n'
    printf '    %s\n' "$config"
else
    printf '\nExisting configuration detected:\n'
    printf '    %s\n' "$config"

    printf '\nExisting configuration preserved.\n'

    printf '\nExample configuration:\n'
    printf '    %s\n' "$example_config"

    printf '\nReview the example for new or changed settings.\n'
fi

# Install the executable at the selected destination.

install_dir="${SACNTR_MGR_INSTALL_DIR:-/usr/local/bin}"

if [[ "$install_dir" == /usr/local/bin ]]; then
    sudo install -m 0755 "$bin" "$install_dir/sacntr_mgr"
else
    mkdir -p "$install_dir"
    install -m 0755 "$bin" "$install_dir/sacntr_mgr"
fi

# Verify the installed executable.

cmp "$bin" "$install_dir/sacntr_mgr"
"$install_dir/sacntr_mgr" --version

# Report the completed installation.

printf '\nInstalled binary:\n'
printf '    %s/sacntr_mgr\n' "$install_dir"

printf '\nConfiguration:\n'
printf '    %s\n' "$config"

printf '\nTo validate your configuration:\n'
printf '    sacntr_mgr --validate-config\n'

printf '\nInstallation complete.\n'
