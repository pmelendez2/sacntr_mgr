<!-- SPDX-License-Identifier: MIT -->

# Development Guide

**Purpose:**

Define development, source formatting, verification, security,
CI/CD and release management standards for sacntr_mgr.

**Intended audience:**

Developers, contributors and repository maintainers responsible
for implementing, testing and publishing sacntr_mgr.

## Source formatting

All source code and scripts must remain readable, maintainable,
and consistently formatted.

Use an 80-column target where practical.

### Rust

- Use the repository Rust formatting configuration.
- Run Cargo formatting before committing.
- Resolve all Clippy warnings.
- Do not suppress warnings without documented justification.

### Shell scripts

- Use four spaces for indentation.
- Separate logical sections with blank lines.
- Expand conditional and control-flow blocks.
- Use descriptive comments where they improve readability.
- Validate scripts with Bash and ShellCheck.
- Format scripts with shfmt.

### Python

- Use four spaces for indentation.
- Format Python source using Black.
- Follow the settings defined in pyproject.toml.
- Use explicit validation errors for release verification.

## Development prerequisites

Development verification requires:

- Rust, Cargo, rustfmt and Clippy
- Python 3.11 or newer
- Black
- shfmt
- ShellCheck
- cargo-audit
- Gitleaks
- Actionlint (used by CI)
- Git and a native C linker
- AMD64 and ARM64 build prerequisites

Install the native build prerequisites and, for ARM64 cross-builds on AMD64,
`gcc-aarch64-linux-gnu` and `libc6-dev-arm64-cross`.

```bash
rustup target add x86_64-unknown-linux-gnu aarch64-unknown-linux-gnu
git config core.hooksPath .githooks
```

The shared CI setup pins Rust and cargo-audit and installs missing system
prerequisites. Check formatter versions when diagnosing differences between
local and CI formatting results.

## Formatting commands

Execute from the repository root:

```bash
cargo fmt --all

shfmt -i 4 -ci -w \
    scripts/*.sh \
    tests/*.sh \
    .githooks/pre-push

black scripts/*.py tests/*.py

git diff --check
```

## Development verification

Execute the comprehensive verification script:

```bash
bash scripts/verify.sh
```

Do not commit source changes until the applicable verification
checks pass.

## Documentation verification

Run the metadata, version and regression checks from the repository root:

```bash
python3 scripts/check-docs.py --strict-metadata
python3 scripts/check-doc-release.py
python3 scripts/manage_doc_versions.py --check
python3 -m unittest discover -s tests -p 'test_*.py'
```

Static tests verify document inventory, required headings, tables, links,
version references, CLI contracts, configuration and installation examples.
Full CI also executes documented preview commands against the compiled
application. Review prose and examples as well as automated results.

## Configuration privacy

Use synthetic configuration fixtures in all repository tests
and documentation examples.

Do not commit personal configuration files, hostnames,
credentials, identity files or private infrastructure paths.

Configuration parsing diagnostics must not disclose
configuration values.

## CI/CD

CI classifies changes conservatively.

Documentation-only changes skip application compilation and
release packaging while retaining publication and documentation
checks.

Application, script, build configuration and workflow changes
require full verification.

Release builds use a clean build environment without restoring
the development Cargo cache.

The isolated CI job is the required acceptance gate.

### CI jobs and acceptance

| Job | Documentation-only plan | Full plan |
| --- | --- | --- |
| `verify` | Publication and static checks | Complete verification |
| `artifact-transfer` | Skipped | Download and verify packages |
| `isolated` | Required acceptance gate | Required acceptance gate |

Pull requests use the merge base and head commit; main pushes use the
previous-to-current commit range. Unresolved, empty or unsupported ranges
select full verification. Successful full main builds populate the Cargo
cache; pull requests may restore it but do not update it.

The required gate accepts a successful documentation plan with artifact
transfer skipped, or a successful full plan with successful artifact
transfer. Other combinations fail. Full CI checks packages before upload
and after independent download. CI artifacts do not publish releases.

### Historical CI performance

| Verified execution | Duration |
| --- | --- |
| Original full CI | 450 seconds |
| Optimized cold-cache main | 81 seconds |
| Optimized warm-cache main | 90 seconds |
| Documentation-only PR | 20 seconds |
| Final main CI before documentation correction | 60 seconds |

Combined verification and compilation decreased from 40 to 24 seconds
after cache restoration. These measurements precede separate artifact
transfer and acceptance jobs; their overhead is not included.

### Artifact-aware CI performance

Recorded during maintenance acceptance on December 2, 2026:

| Component | Full PR | Full main |
| --- | --- | --- |
| Environment setup | 477 seconds | 58 seconds |
| Application verification | 17 seconds | 6 seconds |
| Architecture builds | 33 seconds | 16 seconds |
| Artifact upload | 2 seconds | 3 seconds |
| Complete verification job | 545 seconds | 104 seconds |
| Artifact transfer job | 7 seconds | 7 seconds |
| Required acceptance gate | 4 seconds | 10 seconds |
| Combined job duration | 556 seconds | 121 seconds |

The PR had a cache miss and prolonged prerequisite installation. Main
restored the Cargo cache. Both runs verified packages before upload and
after download; artifact digest and package checksums matched. These are
observed durations, not controlled benchmarks, and combined job duration
excludes scheduling delays.

Verification references:

- [Full PR CI](https://github.com/pmelendez2/sacntr_mgr/actions/runs/46964631761)
- [Full main CI](https://github.com/pmelendez2/sacntr_mgr/actions/runs/46978434911)
- [Maintenance PR](https://github.com/pmelendez2/sacntr_mgr/pull/28)

## Repository governance

- Develop changes on feature or fix branches.
- Use signed commits.
- Perform security and privacy checks before pushing.
- Submit pull requests targeting protected main.
- Require successful CI checks before merging.
- Do not push source changes directly to main.

See [AI usage](../AIUSAGE.md) for contribution requirements.

## Version management

The authoritative release version is stored in release/VERSION.

Cargo package metadata, lockfile metadata, documentation
version references and release notes must remain consistent.

Create the matching release notes before synchronizing marked versions.
Update Cargo package and lock metadata together with `release/VERSION`.
Then run:

```bash
python3 scripts/manage_doc_versions.py --sync
python3 scripts/manage_doc_versions.py --check
python3 scripts/check-release-notes.py
```

Review release links. Historical notes and dated verification records are
not rewritten by synchronization.

## Third-party notices

Regenerate notices when Cargo.lock changes, then review and verify them:

```bash
python3 scripts/generate-third-party-notices.py
python3 scripts/generate-third-party-notices.py --check
```

Automated checks do not replace legal review.

## Release process

Build and verify packages from the repository root. Keep older artifacts
outside `dist/` before packaging a new version. The artifact verifier
requires exactly two archives and their corresponding checksum files.

```bash
bash scripts/verify.sh &&
bash scripts/build.sh all &&
bash scripts/package-release.sh &&
bash scripts/check-release-artifacts.sh &&
bash tests/test_install_lifecycle.sh
```

Use a signed version tag matching `release/VERSION` only after the target
commit passes CI and publication checks. The publication check requires a
clean worktree; use the individual development checks before committing.
Release automation creates a draft. Independently verify assets and
checksums before publishing.

Cross-compilation does not establish native runtime acceptance.
Report native AMD64 and ARM64 runtime verification separately.
