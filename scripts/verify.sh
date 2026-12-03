#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Execute comprehensive development verification.

set -euo pipefail

cd "$(dirname "$0")/.."

# Verify Python utilities and documentation.

python3 -m unittest discover -s tests -p 'test_*.py'

python3 scripts/check-docs.py --strict-metadata
python3 scripts/check-doc-release.py
python3 scripts/check-release-notes.py

# Verify source formatting.

cargo fmt --all --check

shfmt -i 4 -ci -d \
    scripts/*.sh \
    tests/*.sh \
    .githooks/pre-push

black --check scripts/*.py tests/*.py

# Verify Rust compilation and application behavior.

cargo check --locked --all-targets
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked --all-targets

# Verify executable documentation examples.

bash tests/test_documentation_examples.sh

# Run documentation tests only for library targets.

metadata=$(cargo metadata --locked --no-deps --format-version 1)

if python3 -c '
import json
import sys

data = json.load(sys.stdin)

has_library = any(
    "lib" in target["kind"]
    for package in data["packages"]
    for target in package["targets"]
)

sys.exit(0 if has_library else 1)
' <<<"$metadata"; then
    cargo test --locked --doc
else
    echo "SKIP: Documentation tests (binary-only package)"
fi

# Validate the distributed example configuration.

cargo run --locked -- \
    -c examples/sacntr_mgr.example.toml \
    --validate-config

# Verify dependency security and licensing.

bash scripts/audit-dependencies.sh

python3 scripts/generate-third-party-notices.py --check

# Verify shell script syntax and static analysis.

for script in \
    scripts/*.sh \
    tests/*.sh \
    .githooks/pre-push; do
    bash -n "$script"
    shellcheck "$script"
done

echo "PASS: Development verification"
