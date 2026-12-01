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
