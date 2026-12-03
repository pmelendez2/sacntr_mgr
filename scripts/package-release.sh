#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Assemble release archives and generate SHA-256 checksums.

set -euo pipefail

cd "$(dirname "$0")/.."

version=$(cat release/VERSION)

# Validate release metadata before creating packages.

python3 scripts/check-release-notes.py

mkdir -p dist

# Assemble a distribution archive for each supported architecture.

for target in \
    x86_64-unknown-linux-gnu \
    aarch64-unknown-linux-gnu; do
    name="sacntr_mgr-$version-$target"

    temp=$(mktemp -d)
    trap 'rm -rf -- "$temp"' EXIT

    package="$temp/$name"

    mkdir -p "$package/bin" "$package/scripts"

    # Install the compiled executable.

    install -m 0755 \
        "target/$target/release/sacntr_mgr" \
        "$package/bin/"

    # Include documentation, examples and licensing.

    cp -r LICENSE THIRD_PARTY_NOTICES.txt README.md \
        VERSION.md CODE_OF_CONDUCT.md AIUSAGE.md \
        docs examples "$package/"

    # Include installation lifecycle scripts.

    cp scripts/{install,uninstall}.sh "$package/scripts/"

    # Create the distribution archive.

    tar -czf "dist/$name.tar.gz" -C "$temp" "$name"

    # Generate the distribution checksum.

    (
        cd dist
        sha256sum "$name.tar.gz" >"$name.tar.gz.sha256"
    )

    # Remove temporary packaging files.

    rm -rf -- "$temp"
    trap - EXIT

    printf 'Packaged: %s.tar.gz\n' "$name"
done
