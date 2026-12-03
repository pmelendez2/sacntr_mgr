#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Verify repository readiness before publication.

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

# Require a clean working tree.

if [[ -n "$(git status --porcelain)" ]]; then
    echo "ERROR: Clean worktree required." >&2
    exit 1
fi

# Validate privacy, documentation and release metadata.

python3 scripts/check-privacy.py
python3 scripts/check-release-notes.py
python3 scripts/check-docs.py --strict-metadata
python3 scripts/check-doc-release.py

python3 -m unittest discover \
    -s tests -p 'test_documentation.py'

# Scan repository history for sensitive information.

if command -v gitleaks >/dev/null; then
    gitleaks git --redact=100 .
else
    docker run --rm \
        -v "$PWD:/work:ro" \
        -w /work \
        ghcr.io/gitleaks/gitleaks:v8.30.1 \
        git --redact=100 .
fi

# Verify whitespace integrity of the committed changes.

git show --check --format=oneline HEAD
