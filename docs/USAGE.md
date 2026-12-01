# Usage

## Purpose
Describe the command-line contract.

## Intended Audience
Standalone container operators.

`-h` displays help and configured names; `-l` lists names without Docker
or AGE. `-l NAME` displays status and logs; `-l all` inspects all configured
projects. `-u NAME` starts and `-s NAME` stops a project; `all` selects all
configured projects. Use `--list`, `--up`, or `--stop` as long forms.
Use `--dry-run` to preview without invoking external commands, `-c PATH`
for a different configuration and `--version` for the package version.
Use `--validate-config` for schema validation. Discovery and preview do
not validate live prerequisites. Bulk operations run alphabetically,
continue after failures and return nonzero if any service fails. Cross-
project dependencies are not modeled: manage dependent projects
individually in the required order.
