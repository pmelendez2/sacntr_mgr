<!-- SPDX-License-Identifier: MIT -->

# Development and verification

**Purpose:** Describe development, testing, version management and release procedures.

**Intended audience:** Contributors and maintainers.


## Development environment

Install Rust with Cargo, rustfmt, Clippy, Python 3.11 or newer, a native C
linker, cargo-audit, ShellCheck, Actionlint and Gitleaks. For ARM64 builds on
AMD64, install the cross compiler and development libc, then add both targets.

```bash
rustup target add x86_64-unknown-linux-gnu aarch64-unknown-linux-gnu
git config core.hooksPath .githooks
cargo fmt --all
bash scripts/verify.sh
bash scripts/build.sh all
bash scripts/package-release.sh
python3 scripts/check-package.py
bash tests/test_install_lifecycle.sh
```

Tests use isolated configuration and mock commands or safe previews.
Do not commit private data. Use signed commits on feature or fix branches,
merge through pull requests and enforce signed commits and the `isolated`
check on protected main. See [AI usage](../AIUSAGE.md).

## Documentation verification

```bash
python3 scripts/check-docs.py --strict-metadata
python3 scripts/check-doc-release.py
python3 scripts/manage_doc_versions.py --check
python3 -m unittest discover -s tests -p 'test_*.py'
```

Static tests verify document inventory, headings, tables, links, version
references, CLI contracts, configuration and installation examples. Full CI
also executes documented preview commands against the compiled application.
Package validation checks distribution completeness and archive checksums.
These checks supplement, rather than replace, human review of prose.

## Version management

The source authority is `release/VERSION`. Update Cargo package and lock
versions together when preparing a new release. Synchronize marked document
versions using:

```bash
python3 scripts/manage_doc_versions.py --sync
python3 scripts/manage_doc_versions.py --check
```

Create the matching release notes and review release links. Historical release
notes and dated verification records are not rewritten by synchronization.

## Continuous integration

Documentation-only pull requests and main pushes skip compilation
while publication and static checks remain active.

Pull requests are classified using their merge base and head commit.
Main pushes are classified using the complete previous-to-current
commit range.

When the change range cannot be resolved or classified, CI defaults
to full verification. This includes missing previous commits, invalid
commit references and empty change ranges.

Full CI verifies application behavior, security, both architectures,
packages and isolated installation. The shared setup pins the Rust
toolchain and uses precompiled cargo-audit.

Successful full main builds populate the Cargo cache. Pull requests
may restore the cache but do not update it.

The required `isolated` check remains active for both full and
documentation-only changes.

Release workflows always use clean, uncached compilation environments.

### CI verification scope

A successful documentation-only `isolated` check confirms that
publication, security and static documentation checks passed.
It does not indicate that application binaries were rebuilt.

Review the Classify changes step and subsequent job steps to
confirm the selected verification scope. Documentation-only
runs skip compilation, release packaging and installation
lifecycle testing.

Release verification remains independent of documentation-only
CI results.

| Verified execution | Duration |
| --- | ---: |
| Original full CI | 450 seconds |
| Optimized cold-cache main | 81 seconds |
| Optimized warm-cache main | 90 seconds |
| Documentation-only PR | 20 seconds |
| Final main CI before documentation correction | 60 seconds |

Combined verification and compilation decreased from 40 to 24 seconds after
cache restoration. External package mirrors affect overall duration.

## Third-party notices

Regenerate when Cargo.lock changes:

```bash
python3 scripts/generate-third-party-notices.py
python3 scripts/generate-third-party-notices.py --check
```

Review generated notices before committing. Automated checks do not replace
legal review.

## Release process

Use a signed version tag matching `release/VERSION` only after the target
commit passes CI and publication checks. Release automation generates a draft;
independently verify assets and checksums before publishing. Native ARM64
runtime acceptance is separate from cross-build verification.
