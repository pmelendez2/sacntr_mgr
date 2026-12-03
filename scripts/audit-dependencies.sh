#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Verify Rust dependencies against security advisories.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

# Optionally install the audit utility.

if [[ "${1:-}" == --install ]]; then
    if ! cargo audit --version >/dev/null 2>&1; then
        cargo install --locked cargo-audit
    fi
fi

# Verify the required development utility is available.

if ! cargo audit --version >/dev/null 2>&1; then
    echo "ERROR: cargo-audit missing." >&2
    echo "Install: cargo install --locked cargo-audit" >&2
    exit 1
fi

# Audit the locked dependency versions.

cargo audit --file Cargo.lock --deny warnings
