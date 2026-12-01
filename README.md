# sacntr_mgr

Standalone Container Manager for Docker Compose applications outside Docker
Swarm. It reads a TOML configuration and manages explicitly named Compose
projects with optional AGE-encrypted environment variables.

## Functionality

- Discover configured services through help and list commands.
- Start, stop, or inspect a single service or all configured services.
- Preview commands without invoking Docker or AGE.
- Select an alternate configuration with `-c`.
- Resolve host-specific AGE identities and merge environment variables.

## Installation and usage

Linux AMD64 and ARM64 are the intended targets. See
[installation](docs/INSTALLATION.md), [configuration](examples/README.md),
[usage](docs/USAGE.md), and [releases](https://github.com/pmelendez2/sacntr_mgr/releases).

## Development

Run `bash scripts/build.sh native` to build and `bash scripts/verify.sh`
for verification. See [development](docs/DEVELOPMENT.md).

MIT license; see [LICENSE](LICENSE).
