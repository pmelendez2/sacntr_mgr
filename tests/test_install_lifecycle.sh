#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

version=$(cat release/VERSION)

case $(uname -m) in
    x86_64) target=x86_64-unknown-linux-gnu ;;
    aarch64) target=aarch64-unknown-linux-gnu ;;
    *) echo "Unsupported test architecture" >&2; exit 1 ;;
esac

name="sacntr_mgr-$version-$target"
archive="$root/dist/$name.tar.gz"

test -f "$archive"

workdir=$(mktemp -d)
trap 'rm -rf -- "$workdir"' EXIT

export HOME="$workdir/home"
export SACNTR_MGR_INSTALL_DIR="$workdir/bin"

mkdir -p "$HOME"

tar -xzf "$archive" -C "$workdir"
cd "$workdir/$name"

bin="$SACNTR_MGR_INSTALL_DIR/sacntr_mgr"
config="$HOME/.config/sacntr_mgr.toml"
legacy="$HOME/.config/sacntr_mgr/sacntr_mgr.toml"

echo "=== Fresh installation ==="

bash scripts/install.sh

test -x "$bin"
test -f "$config"
test "$(stat -c '%a' "$config")" = 600

cmp examples/sacntr_mgr.example.toml "$config"

test "$("$bin" --version)" = "sacntr_mgr $version"

"$bin" --validate-config
"$bin" --help
"$bin" -l
"$bin" -l all --dry-run
"$bin" -u all --dry-run
"$bin" -s all --dry-run

echo "PASS: Fresh installation"

echo "=== Reinstallation preserves configuration ==="

printf '\n# Synthetic user customization\n' >> "$config"

original=$(sha256sum "$config")

bash scripts/install.sh

test "$(sha256sum "$config")" = "$original"

echo "PASS: Configuration preservation"

echo "=== Invalid configuration rejection ==="

cp "$config" "$workdir/valid-config"

printf '\ninvalid = [\n' >> "$config"

invalid=$(sha256sum "$config")

if bash scripts/install.sh; then
    echo "ERROR: Invalid configuration accepted" >&2
    exit 1
fi

test "$(sha256sum "$config")" = "$invalid"

cp "$workdir/valid-config" "$config"

echo "PASS: Invalid configuration rejected and preserved"

echo "=== Uninstallation ==="

original=$(sha256sum "$config")

bash scripts/uninstall.sh

test ! -e "$bin"
test "$(sha256sum "$config")" = "$original"

echo "PASS: Uninstallation preserves configuration"

echo "=== Legacy configuration migration protection ==="

mkdir -p "$(dirname "$legacy")"
mv "$config" "$legacy"

original=$(sha256sum "$legacy")

if bash scripts/install.sh; then
    echo "ERROR: Legacy configuration was not protected" >&2
    exit 1
fi

test ! -e "$bin"
test ! -e "$config"
test "$(sha256sum "$legacy")" = "$original"

echo "PASS: Legacy configuration protected"

echo "=== Migrated configuration installation ==="

cp "$legacy" "$config"
chmod 600 "$config"

bash scripts/install.sh

test -x "$bin"
"$bin" --validate-config

test "$(sha256sum "$legacy")" = "$original"

bash scripts/uninstall.sh

echo "PASS: Installation lifecycle regression tests"
