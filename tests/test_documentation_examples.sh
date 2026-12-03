#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cargo build --locked
bin="$PWD/target/debug/sacntr_mgr"
export HOME="$work/home"
mkdir -p "$HOME/.config/sacntr_mgr" "$work/bin"
cp examples/sacntr_mgr.example.toml "$HOME/.config/sacntr_mgr/sacntr_mgr.toml"
# Reject any unexpected external operation, even if Docker is installed.
for command in docker age; do
    printf '#!/bin/sh\nexit 99\n' >"$work/bin/$command"
    chmod +x "$work/bin/$command"
done
ln -s "$bin" "$work/bin/sacntr_mgr"
export PATH="$work/bin:$PATH"
python3 - <<'PY'
from pathlib import Path
import re
import shlex
import subprocess
for name in ('README.md', 'docs/USAGE.md', 'examples/CONFIG_TOML.md'):
    text = Path(name).read_text()
    for block in re.findall(r'^```bash\n(.*?)^```', text, re.M | re.S):
        for line in block.splitlines():
            args = shlex.split(line)
            if not args or args[0] != 'sacntr_mgr':
                raise SystemExit(f'Unexpected executable example: {line}')
            if not (set(args) & {'--dry-run', '--validate-config', '--help',
                                 '--version'} or args[-1] == '-l'):
                raise SystemExit(f'Unsafe executable example: {line}')
            subprocess.run(args, check=True)
PY
sacntr_mgr --version | grep -Fx "sacntr_mgr $(cat release/VERSION)"
sacntr_mgr --config examples/sacntr_mgr.example.toml --validate-config
printf 'PASS: Executable documentation examples\n'
