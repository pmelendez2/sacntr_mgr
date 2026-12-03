#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Verify installation, upgrade, configuration preservation,
# independent configuration validation and uninstallation.

set -euo pipefail

# Locate the repository and release archive.

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

version=$(cat release/VERSION)

case $(uname -m) in
    x86_64)
        target=x86_64-unknown-linux-gnu
        ;;

    aarch64)
        target=aarch64-unknown-linux-gnu
        ;;

    *)
        echo "ERROR: Unsupported architecture." >&2
        exit 1
        ;;
esac

name="sacntr_mgr-$version-$target"
archive="$root/dist/$name.tar.gz"

test -f "$archive"

# Isolate testing from the actual user environment.

workdir=$(mktemp -d)
trap 'rm -rf -- "$workdir"' EXIT

export HOME="$workdir/home"
export SACNTR_MGR_INSTALL_DIR="$workdir/bin"

mkdir -p "$HOME"

tar -xzf "$archive" -C "$workdir"
cd "$workdir/$name"

bin="$SACNTR_MGR_INSTALL_DIR/sacntr_mgr"
config_dir="$HOME/.config/sacntr_mgr"
config="$config_dir/sacntr_mgr.toml"
example="$PWD/examples/sacntr_mgr.example.toml"

# Verify a fresh installation.

echo
echo "=== Fresh installation ==="

bash scripts/install.sh

test -x "$bin"
test -d "$config_dir"
test -f "$config"

test "$(stat -c '%a' "$config_dir")" = 700
test "$(stat -c '%a' "$config")" = 600

cmp "$example" "$config"
cmp bin/sacntr_mgr "$bin"

test "$("$bin" --version)" = "sacntr_mgr $version"

"$bin" --validate-config
"$bin" --help
"$bin" -l
"$bin" -l all --dry-run
"$bin" -u all --dry-run
"$bin" -s all --dry-run

echo "PASS: Fresh installation"

# Verify preservation of an existing configuration.

echo
echo "=== Reinstallation ==="

printf '\n# Synthetic user customization\n' >>"$config"

original=$(sha256sum "$config")

output=$(bash scripts/install.sh)

printf '%s\n' "$output"

test "$(sha256sum "$config")" = "$original"

cmp bin/sacntr_mgr "$bin"

grep -Fq "Existing configuration preserved." <<<"$output"
grep -Fq "$example" <<<"$output"

echo "PASS: Existing configuration preserved"
echo "PASS: Example configuration location displayed"

# Simulate upgrading an older installed executable.

echo
echo "=== Existing installation upgrade ==="

printf '#!/bin/sh\nexit 1\n' >"$bin"
chmod 0755 "$bin"

bash scripts/install.sh

cmp bin/sacntr_mgr "$bin"

test "$(sha256sum "$config")" = "$original"

"$bin" --validate-config

echo "PASS: Existing installation upgraded"

# Verify that invalid configuration does not block installation.

echo
echo "=== Installation with invalid configuration ==="

cp "$config" "$workdir/valid-config"

printf '\ninvalid = [\n' >>"$config"

invalid=$(sha256sum "$config")

printf '#!/bin/sh\nexit 1\n' >"$bin"
chmod 0755 "$bin"

output=$(bash scripts/install.sh)

printf '%s\n' "$output"

cmp bin/sacntr_mgr "$bin"

test "$(sha256sum "$config")" = "$invalid"

grep -Fq "Existing configuration preserved." <<<"$output"
grep -Fq "$example" <<<"$output"

echo "PASS: Invalid configuration did not block installation"
echo "PASS: Invalid configuration preserved"

# Independently validate the configuration.

if "$bin" --validate-config; then
    echo "ERROR: Invalid configuration accepted." >&2
    exit 1
fi

echo "PASS: Independent configuration validation"

# Restore valid configuration and verify application readiness.

echo
echo "=== Configuration recovery ==="

cp "$workdir/valid-config" "$config"

"$bin" --validate-config

echo "PASS: Configuration recovery"

# Verify that uninstallation preserves configuration.

echo
echo "=== Uninstallation ==="

original=$(sha256sum "$config")

bash scripts/uninstall.sh

test ! -e "$bin"
test -d "$config_dir"
test "$(sha256sum "$config")" = "$original"

echo "PASS: Uninstallation preserves configuration"

echo
echo "PASS: Installation lifecycle regression tests"
