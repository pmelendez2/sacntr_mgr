#!/usr/bin/env bash
set -euo pipefail
install_dir="${SACNTR_MGR_INSTALL_DIR:-/usr/local/bin}"

if [[ "$install_dir" == /usr/local/bin ]]; then
    sudo rm -f -- "$install_dir/sacntr_mgr"
else
    rm -f -- "$install_dir/sacntr_mgr"
fi
printf 'User configuration and containers preserved.\n'
