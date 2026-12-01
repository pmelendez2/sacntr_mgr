# Development

## Purpose
Describe development and release verification.

## Intended Audience
Contributors and maintainers.

Run `cargo fmt --all`, `bash scripts/verify.sh`, `bash scripts/build.sh all`
and `bash scripts/package-release.sh`. Install cargo-audit, ShellCheck,
Actionlint and Gitleaks. Tests use isolated configuration and mock commands.
Enable the repository hook with `git config core.hooksPath .githooks`.
Use signed commits on feature or fix branches and merge through PRs.
Require signed commits and the `isolated` check on protected main.
Keep releases private until privacy, license, CI, both architectures,
installation and governance are verified. Signed version tags must match
`release/VERSION`. Release automation creates a draft for final review.
Review and publish it only after the milestone is verified.


## Continuous integration

CI and release workflows share a version-pinned build setup action.

Full CI verifies formatting, compilation, Clippy, automated tests,
dependency auditing, privacy, shell scripts, both architectures,
release packages and the isolated installation lifecycle.

Documentation-only pull requests skip application compilation.
Publication and documentation checks remain active.

Cargo dependencies and compilation artifacts are cached for routine CI.
Only successful main-branch builds populate shared caches. Production
release builds do not restore or save CI compilation caches.

## Third-party notices

Regenerate dependency license notices whenever Cargo.lock changes:

```bash
python3 scripts/generate-third-party-notices.py
python3 scripts/generate-third-party-notices.py --check
```

Review the generated notices before committing dependency changes.

Release archives include the application license and third-party notices.

## Installation regression testing

After building and packaging both architectures, execute:

```bash
bash tests/test_install_lifecycle.sh
```

This uses an isolated temporary home and installation directory.
It does not modify production binaries or container configurations.

## CI performance and cache verification

The shared build environment action installs missing system
prerequisites, configures the pinned Rust toolchain, restores
the Cargo cache, and installs the precompiled dependency
audit tool.

Full CI validates application behavior, dependency security,
AMD64 and ARM64 builds, release packages, and the installation
lifecycle.

Initial CI performance measurements:

| Execution | Duration |
| --- | ---: |
| Original full CI baseline | 450 seconds |
| Optimized main branch, cold cache | 81 seconds |
| Optimized main branch, warm cache | 90 seconds |

Combined application verification and compilation decreased
from 40 seconds to 24 seconds after cache restoration.

Overall execution time varies with runner availability and
external package repository performance. Cache effectiveness
should be evaluated using confirmed cache restoration and
application build timings rather than total execution time alone.

The shared Cargo cache is populated by successful main branch
builds. Pull requests can restore the cache without publishing
new cache entries.
