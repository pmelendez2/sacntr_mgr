<!-- SPDX-License-Identifier: MIT -->

# TOML configuration reference

**Purpose:** Explain every section of the distributed example and how to configure projects.

**Intended audience:** Standalone container operators.


## Configuration file

The installer creates `~/.config/sacntr_mgr/sacntr_mgr.toml` if absent. Edit this file
for your host. For manual configuration, use the distributed
[sacntr_mgr.example.toml](sacntr_mgr.example.toml) as a template; do not
replace an existing configuration. All example paths and names are fictional.

## Complete example

```toml
# Copy to ~/.config/sacntr_mgr/sacntr_mgr.toml and edit before use.
[runtime]
since_time = "10m"
log_tail = 100

[secrets]
age_file = "/opt/example/config/environment.age"
identity_dir = "/opt/example/identities"
identity_suffix = ".agekey"

[secrets.identity_names]
example = "example-host"

[services.web]
compose = "/opt/example/web/compose.yml"
project_name = "example-web"

[services.web.env]
TZ = "UTC"

[services.worker]
compose = "/opt/example/worker/compose.yml"
project_name = "example-worker"
secrets = ["WORKER_PASSWORD"]

[services.worker.env]
SERVER_HOST = "worker.example.com"
TZ = "UTC"
```

## Runtime settings — `[runtime]`

| Field | Required | Description |
| --- | --- | --- |
| `since_time` | Yes | Compose log time range, e.g. `10m`. |
| `log_tail` | Yes | Nonnegative integer number of recent log lines. |

## Encrypted credentials — `[secrets]`

| Field | Required | Description |
| --- | --- | --- |
| `age_file` | Yes | Path to the AGE-encrypted environment file. |
| `identity_dir` | Yes | Directory containing AGE identity files. |
| `identity_suffix` | Yes | Filename suffix, such as `.agekey`. |

The section and all three nonempty string fields are required even when no
service uses secrets. AGE is invoked only for services declaring secret names.
Use literal absolute paths; the application does not expand shell variables.

## Host identity mapping — `[secrets.identity_names]`

Optional mapping from the hostname read from `/etc/hostname` to an identity
basename. With the example mapping, host `example` uses `example-host.agekey`
in `identity_dir`. Without a mapping, the hostname itself is the basename.

## Service definitions — `[services.NAME]`

Each name identifies a complete Compose project. The `[services]` table is
required. Names must not be empty or equal to the reserved selector `all`.

| Field | Required | Description |
| --- | --- | --- |
| `compose` | Yes | Path to the existing Compose YAML file. |
| `project_name` | Yes | Compose project name passed with `-p`. |
| `secrets` | No | Array of required encrypted environment variable names. |

`web` and `worker` are two independent projects in the example. The worker
requires the named `WORKER_PASSWORD` variable; its value is not in TOML.

## Environment variables — `[services.NAME.env]`

Optional table of non-secret environment variables. Each value is a nonempty
string. Variables are supplied to the Compose child process. The example
sets `TZ` for both projects and `SERVER_HOST` for the worker.

## Encrypted file format

The application reads decrypted lines in `KEY=VALUE` form. Blank lines and
comment lines are ignored; an optional `export ` prefix and matching outer
quotes are supported. This is not a shell interpreter. Keep actual values
and identities outside the repository. A required missing secret causes
that project's operation to fail. A declared encrypted variable overrides
a non-secret variable of the same name.

## Validate configuration

```bash
sacntr_mgr --validate-config
sacntr_mgr -c examples/sacntr_mgr.example.toml --validate-config
```

The second command is for a checkout or extracted release root. Validation
checks schema and supported constraints, not live files or credentials.
See [installation](../docs/INSTALLATION.md) and [usage](../docs/USAGE.md).
