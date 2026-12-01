# sacntr_mgr

Standalone Container Manager for Docker Compose applications outside
Docker Swarm.

`sacntr_mgr` provides a consistent command-line interface for managing
independent Docker Compose projects through a TOML configuration file,
without requiring application-specific management scripts.

## Functionality

- Dynamic discovery of configured services.
- Start, stop and inspect individual or all configured services.
- Display container status and recent logs.
- Preview operations without executing Docker or AGE.
- Optional AGE-encrypted environment variables.
- Host-specific AGE identity resolution.
- Configuration validation and alternate configuration selection.
- Deterministic bulk execution with individual and aggregate results.
- Linux AMD64 and ARM64 release packages with SHA-256 checksums.

## Quick start

```bash
sacntr_mgr --help
sacntr_mgr --validate-config
sacntr_mgr -l
sacntr_mgr -l web
sacntr_mgr -u web --dry-run
sacntr_mgr -s all --dry-run
```

Service names are defined by the user's configuration. The examples
above assume a configured service named `web`.

## Installation and documentation

- [Download releases](https://github.com/pmelendez2/sacntr_mgr/releases)
- [Installation and migration](docs/INSTALLATION.md)
- [Example configuration](examples/README.md)
- [Command-line usage](docs/USAGE.md)
- [Development and verification](docs/DEVELOPMENT.md)

## License

Distributed under the [MIT License](LICENSE).

Dependency license information is included in
[THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt).
