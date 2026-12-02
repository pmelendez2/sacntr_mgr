#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ $(id -u) != 0 ]] || { echo 'Run as your normal user, not sudo.' >&2; exit 1; }
case $(uname -m) in
    x86_64) arch=x86_64-unknown-linux-gnu ;;
    aarch64) arch=aarch64-unknown-linux-gnu ;;
    *) echo 'Unsupported architecture' >&2; exit 1 ;;
esac
bin=bin/sacntr_mgr
if [[ ! -f $bin ]]; then
    bin="target/$arch/release/sacntr_mgr"
    [[ -f $bin ]] || bin=target/release/sacntr_mgr
fi
[[ -x $bin ]] || { echo 'Build the application first.' >&2; exit 1; }
"$bin" --version
config="$HOME/.config/sacntr_mgr.toml"
legacy="$HOME/.config/sacntr_mgr/sacntr_mgr.toml"
if [[ ! -e $config && ! -L $config && -f $legacy ]]; then
    echo 'Existing configuration requires review; use ~/.config/sacntr_mgr.toml.' >&2
    exit 1
fi
mkdir -p "$HOME/.config"
if [[ ! -e $config && ! -L $config ]]; then
    (umask 077; set -o noclobber; cat examples/sacntr_mgr.example.toml > "$config")
else
    "$bin" -c "$config" --validate-config
fi
install_dir="${SACNTR_MGR_INSTALL_DIR:-/usr/local/bin}"

if [[ "$install_dir" == /usr/local/bin ]]; then
    sudo install -m 0755 "$bin" "$install_dir/sacntr_mgr"
else
    mkdir -p "$install_dir"
    install -m 0755 "$bin" "$install_dir/sacntr_mgr"
fi

printf 'Installed binary: %s/sacntr_mgr\n' "$install_dir"
printf 'Configuration: %s\nEdit before starting services.\n' "$config"
