<!-- SPDX-License-Identifier: MIT -->

# sacntr_mgr — Standalone Docker Container Manager

**Purpose:** Introduce the application and its installation and operating procedures.

**Intended audience:** Linux users and administrators.


`sacntr_mgr` is a Rust-based command-line application with a focused set of
commands for managing standalone Docker containers and Docker Compose projects
on Linux. It centralizes deployment configuration so operators can start,
stop, inspect and review logs without navigating each Compose directory or
retyping project-specific commands and environment settings.

It is intended for home labs, self-hosted applications, development systems
and standalone container hosts. It invokes the existing Docker Compose CLI;
it does not replace Docker Engine or create Compose definitions.

## Installation

Download the version-matched Linux AMD64 or ARM64 archive and checksum from
[official releases](https://github.com/pmelendez2/sacntr_mgr/releases).
A Rust compiler is not required for archive installation. Follow the
[installation guide](docs/INSTALLATION.md), then configure your deployments
using the [TOML configuration reference](examples/CONFIG_TOML.md).

## Features

| Capability | Description |
| --- | --- |
| Service discovery | List configured Compose projects alphabetically. |
| Start and stop | Operate on a named project or explicitly select all. |
| Status and logs | Display Compose status and recent logs. |
| Central configuration | Store project names, paths and runtime settings in TOML. |
| Environment variables | Supply project-specific non-secret variables. |
| Encrypted credentials | Resolve host-specific AGE identities and decrypt required variables. |
| Dry run | Preview Compose commands without invoking Docker or AGE. |
| Configuration validation | Check TOML schema before use. |
| Bulk results | Continue after individual failures and report aggregate status. |
| Distribution | Native Linux binaries for AMD64 and ARM64, with checksums. |

## Get started

After installation and configuration, use the following read-only and preview
commands. Replace `web` with an actual configured service name.

```bash
sacntr_mgr --help
sacntr_mgr --version
sacntr_mgr --validate-config
sacntr_mgr -l
sacntr_mgr -l web --dry-run
sacntr_mgr -u web --dry-run
sacntr_mgr -s all --dry-run
```

See the [command reference](docs/USAGE.md) for complete usage and exit status.

## Project scope and limitations

| Application | Responsibility |
| --- | --- |
| `sacntr_mgr` | Standalone Docker Compose projects on a Linux host. |
| `swarm_mgr` | Separate application for Docker Swarm stacks. |

A configured service represents an entire Compose project, not an individual
service inside its YAML file. The manager does not model dependencies between
projects, schedule operations, or manage Swarm stacks. Bulk execution is
sequential, not transactional. Configuration validation and dry runs do not
prove that a deployment is operational. Native ARM64 runtime acceptance is
separate from successful cross-compilation and package checks.

## Software versions

Development target: <!-- current-version:sacntr_mgr -->0.1.0<!-- /current-version:sacntr_mgr -->

See [project version](VERSION.md) for version management and the
[release notes](docs/releases/0.1.0.md) for the initial release scope.
The source target is not a guarantee that a release has been published.

## Privacy and security

Use a trusted Docker context and account. Docker access is privileged.
Keep credentials, private deployment files, AGE identities and decrypted
values out of source control and support output. Container logs may contain
sensitive information; review them before sharing.

## Development and contributions

See [development and verification](docs/DEVELOPMENT.md) for Cargo builds,
automated tests, change-aware CI and signed pull requests. Contributions
should include tests and documentation for behavior changes and comply with
[Code of Conduct](CODE_OF_CONDUCT.md) and [AI usage](AIUSAGE.md).

## License

MIT. See [LICENSE](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.txt).
