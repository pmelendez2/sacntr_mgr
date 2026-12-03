<!-- SPDX-License-Identifier: MIT -->

# Command-line usage

**Purpose:** Describe supported commands, selectors and operation results.

**Intended audience:** Standalone container operators.

## Commands

| Command | Behavior |
| --- | --- |
| `sacntr_mgr` | Show help and configured names when configuration is valid. |
| `sacntr_mgr -h` | Show help and configured names when available. |
| `sacntr_mgr -V` | Show application version. |
| `sacntr_mgr -l` | List configured names, without Docker or AGE. |
| `sacntr_mgr -l NAME` | Display Compose status and recent logs. |
| `sacntr_mgr -l all` | Display status and logs for all configured projects. |
| `sacntr_mgr -u NAME` | Start a project with Compose up in detached mode. |
| `sacntr_mgr -u all` | Start every configured project. |
| `sacntr_mgr -s NAME` | Stop a project without removing containers. |
| `sacntr_mgr -s all` | Stop every configured project. |
| `sacntr_mgr --validate-config` | Validate configuration syntax, schema and supported constraints. |

## Options

| Short option | Long option | Meaning |
| --- | --- | --- |
| `-h` | `--help` | Show help. |
| `-V` | `--version` | Show version. |
| `-c PATH` | `--config PATH` | Select alternate TOML file. |
| `-l` | `--list` | Discover names or inspect selected projects. |
| `-u` | `--up` | Start selected projects. |
| `-s` | `--stop` | Stop selected projects. |
| — | `--dry-run` | Preview operation without Docker or AGE. |
| — | `--validate-config` | Validate configuration without external commands. |

Select only one operation. Start and stop require an explicit name or `all`.
Validation cannot be combined with an operation, selector or dry run.
Default configuration: `~/.config/sacntr_mgr/sacntr_mgr.toml`.

Use `--validate-config` after installation or configuration changes and
before managing services. Invalid TOML or schema errors return a nonzero
status; parsing diagnostics include a line and column when available,
without printing configuration values. Help and version remain available
when configuration is missing or invalid.

## Examples

The following examples are safe previews using the distributed fictional
configuration. Execute from the repository or extracted release root.

```bash
sacntr_mgr -c examples/sacntr_mgr.example.toml --validate-config
sacntr_mgr -c examples/sacntr_mgr.example.toml -l
sacntr_mgr -c examples/sacntr_mgr.example.toml -l all --dry-run
sacntr_mgr -c examples/sacntr_mgr.example.toml -u web --dry-run
sacntr_mgr -c examples/sacntr_mgr.example.toml -s all --dry-run
```

## Operation results

| Condition | Result |
| --- | --- |
| All selected operations succeed | Exit status zero. |
| Invalid configuration | Return nonzero before service operations. |
| Unknown service | List configured names and return nonzero. |
| Missing selector for start or stop | Return nonzero. |
| One or more project failures | Continue with remaining projects; return nonzero. |

Bulk operations run alphabetically and report per-project and aggregate
results. They do not implement cross-project dependency ordering or rollback.
Manage dependent projects individually in the necessary order. Dry runs and
configuration validation do not check live prerequisites. Status and logs use the
configured Compose project and may require encrypted variables.

See [configuration](../examples/CONFIG_TOML.md) and
[installation](INSTALLATION.md).
