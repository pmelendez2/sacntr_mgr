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
bash scripts/check-release-artifacts.sh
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

### CI jobs

| Job | Documentation-only plan | Full plan |
| --- | --- | --- |
| `verify` | Publication and static checks | Complete verification |
| `artifact-transfer` | Skipped | Download and verify packages |
| `isolated` | Required acceptance gate | Required acceptance gate |

The `verify` job classifies changes and executes the applicable checks.
Full verification includes application behavior, security, both
architectures, release packages and isolated installation.

The shared setup pins the Rust toolchain and uses precompiled
cargo-audit. Successful full main builds populate the Cargo cache.
Pull requests may restore the cache but do not update it.

Full verification uploads both release archives and their SHA-256
checksum files. The separate `artifact-transfer` job downloads and
independently verifies the four expected files.

The `isolated` job remains the required branch protection check.
It evaluates the selected CI plan and upstream job results.

### Required CI acceptance

| Plan | Verification result | Artifact transfer | Acceptance |
| --- | --- | --- | --- |
| Documentation | Success | Skipped | Pass |
| Full | Success | Success | Pass |
| All other combinations | Any | Any | Fail |

Missing or invalid plans, failed verification and unexpected artifact
transfer results prevent successful required CI acceptance.

The acceptance logic is implemented in:

    bash scripts/check-ci-results.sh

The script consumes the CI plan and upstream job results through
environment variables. Automated regression tests exercise valid,
invalid, missing, failed, cancelled and skipped results.

### Release artifact verification

Use the following command after creating release packages:

    bash scripts/check-release-artifacts.sh

The artifact verifier requires exactly four files: AMD64 and ARM64
release archives and their corresponding SHA-256 checksum files.

It rejects missing or unexpected files, directories and symbolic links.
It also validates archive contents, binary architecture and checksums.

Keep downloaded releases and historical verification files outside
the package output directory, `dist/`.

Automated regression tests exercise valid and corrupted packages,
incorrect architecture, missing contents and unexpected artifacts.

### CI verification scope

A successful documentation-only `isolated` check confirms that
publication, security and static documentation checks passed.
It does not indicate that application binaries were rebuilt.

Review the Classify changes step in the `verify` job to confirm
the selected verification scope.

Documentation-only runs skip compilation, release packaging,
installation lifecycle testing and artifact transfer.

Full CI verifies packages before upload and after download.
CI artifact transfer does not create or publish GitHub releases.

Release verification remains independent of documentation-only
CI results. Release workflows always use clean, uncached compilation
environments and verify downloaded artifacts before draft creation.

### Historical CI performance

| Verified execution | Duration |
| --- | ---: |
| Original full CI | 450 seconds |
| Optimized cold-cache main | 81 seconds |
| Optimized warm-cache main | 90 seconds |
| Documentation-only PR | 20 seconds |
| Final main CI before documentation correction | 60 seconds |

Combined verification and compilation decreased from 40 to 24 seconds
after cache restoration. External package mirrors affect overall
duration.

These measurements precede the separate artifact transfer and required
acceptance jobs. Their startup and transfer overhead is not included.

### Artifact-aware CI performance

The following measurements were recorded during GitHub Actions
maintenance acceptance on December 2, 2026.

| Component | Full PR | Full main |
| --- | ---: | ---: |
| Environment setup | 477 seconds | 58 seconds |
| Application verification | 17 seconds | 6 seconds |
| Architecture builds | 33 seconds | 16 seconds |
| Artifact upload | 2 seconds | 3 seconds |
| Complete verification job | 545 seconds | 104 seconds |
| Artifact transfer job | 7 seconds | 7 seconds |
| Required acceptance gate | 4 seconds | 10 seconds |
| Combined job duration | 556 seconds | 121 seconds |

The PR experienced a Cargo cache miss and prolonged system
prerequisite installation. Main restored the Cargo cache
successfully and completed environment setup substantially faster.

These are observed execution durations, not controlled benchmarks.
Runner provisioning, package installation and cache availability
affect performance. Combined job duration excludes scheduling
delays between jobs.

Both executions successfully verified release packages before
upload and after independent download. The transferred artifact
digest and both package checksums matched.

Verification references:

- [Full PR CI](https://github.com/pmelendez2/sacntr_mgr/actions/runs/46964631761)
- [Full main CI](https://github.com/pmelendez2/sacntr_mgr/actions/runs/46978434911)
- [Maintenance PR](https://github.com/pmelendez2/sacntr_mgr/pull/28)


## Third-party notices

Regenerate when Cargo.lock changes, including dependency updates:

```bash
python3 scripts/generate-third-party-notices.py
python3 scripts/generate-third-party-notices.py --check
```

Review generated notices and execute the complete verification script
before committing dependency changes:

    bash scripts/verify.sh

Automated checks do not replace legal review.

## Release process

Use a signed version tag matching `release/VERSION` only after the target
commit passes CI and publication checks. Release automation generates a draft;
independently verify assets and checksums before publishing. Native ARM64
runtime acceptance is separate from cross-build verification.
