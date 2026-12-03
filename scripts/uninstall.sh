#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Remove the installed executable.
# Preserve configuration and running containers.

set -euo pipefail

# Resolve the executable installation directory.

install_dir="${SACNTR_MGR_INSTALL_DIR:-/usr/local/bin}"

# Remove only the executable.

if [[ "$install_dir" == /usr/local/bin ]]; then
    sudo rm -f -- "$install_dir/sacntr_mgr"
else
    rm -f -- "$install_dir/sacntr_mgr"
fi

# Report completion.

printf 'Removed executable: %s/sacntr_mgr\n' "$install_dir"
printf 'User configuration and containers preserved.\n'
