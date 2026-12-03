#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Build native or architecture-specific release binaries.

set -euo pipefail

cd "$(dirname "$0")/.."

host_arch=$(uname -m)

# Build the AMD64 release executable.

build_amd64() {
    if [[ "$host_arch" == aarch64 ]]; then
        export CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER=x86_64-linux-gnu-gcc
    fi

    cargo build --locked --release \
        --target x86_64-unknown-linux-gnu
}

# Build the ARM64 release executable.

build_arm64() {
    if [[ "$host_arch" == x86_64 ]]; then
        export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc
    fi

    cargo build --locked --release \
        --target aarch64-unknown-linux-gnu
}

# Build for the native host architecture.

build_native() {
    case "$host_arch" in
        x86_64)
            build_amd64
            ;;

        aarch64)
            build_arm64
            ;;

        *)
            echo "ERROR: Unsupported architecture." >&2
            exit 1
            ;;
    esac
}

# Select the requested build target.

case "${1:-native}" in
    native)
        build_native
        ;;

    amd64)
        build_amd64
        ;;

    arm64)
        build_arm64
        ;;

    all)
        build_amd64
        build_arm64
        ;;

    *)
        echo "Usage: build.sh [native|amd64|arm64|all]" >&2
        exit 2
        ;;
esac
