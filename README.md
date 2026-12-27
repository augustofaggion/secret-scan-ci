# Secret Scanning CI

![secret-scan](https://github.com/augustofaggion/secret-scanning-ci/actions/workflows/secret-scan.yml/badge.svg)

Layered protection against committing passwords, keys and `.env` files, built with Gitleaks, Git hooks and GitHub Actions.

## Why
Git keeps history. A secret that is committed once stays there, even after the file is deleted. In a public repo, assume it is compromised.

## Layers

| Layer | Stops | Limit |
|---|---|---|
| `.gitignore` | Adding secret files by accident | `git add -f` skips it |
| Pre-commit hook | Forbidden file names and secrets, before commit | `--no-verify` skips it |
| GitHub push protection | Supported secret types, at push | Misses unknown formats and can be bypassed |
| GitHub Actions | Secrets anywhere in the checked-out history | Runs after the push |
| Branch ruleset | Merging into `main` when the scan fails | Doesn't cover other branches |

## What the pipeline does
On every push and once a week:
1. Checks out the full history
2. Installs a pinned Gitleaks version and verifies its checksum
3. Blocks forbidden file names
4. Tests the scanner rules
5. Scans the Git history

## Setup
Install [Gitleaks](https://github.com/gitleaks/gitleaks), then run once per clone:

```bash
git config core.hooksPath .githooks
```

## Tests

```bash
bash tests/test-rules.sh
```

Fake secrets are generated at run time, so none is stored in the repo. The tests check that secrets are caught and that harmless lines pass.

## Design decisions
- **Gitleaks CLI instead of a ready-made action:** the install and verification steps stay visible
- **Pinned versions:** the action uses a commit ID and the download uses a checksum
- **Read-only token:** the workflow can't change the repo
- **Redacted output:** found secrets are not printed in public logs

## If a secret leaks
1. Revoke it immediately
2. Create a new one
3. Check logs for misuse
4. Then clean the Git history

## Known limits
- The custom password rule ignores values under 8 characters
- It can flag harmless code that assigns one variable to a password field
- A passing scan does not prove that no secrets exist

## Roadmap
- [ ] More custom rules with tests
- [ ] Scheduled update check for pinned versions
- [ ] Reuse in other infrastructure repositories