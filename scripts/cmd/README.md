# Repository workflow helpers

These scripts provide guarded repository lifecycle commands. Run them from any
directory inside the Git worktree.

## Safety contract

- `CLARIFICATIONS.md` is verified against its approved immutable root commit.
- Commit helpers only use already staged files or paths named with `--add`.
- Delivery helpers refuse `main`, `master`, and the configured base branch.
- Pushes are never forced, pull requests are never merged, and branches are
  never deleted.
- No helper provisions, changes, or destroys cloud resources.

## Commands

| Command | Purpose |
| --- | --- |
| `project_status.sh` | Show Git state and verify assignment governance artifacts. |
| `check.sh [--all\|--staged]` | Run immutable-file, whitespace, Bash, ShellCheck, and pre-commit checks. |
| `precommit.sh [--all\|--staged]` | Compatibility wrapper for `check.sh`. |
| `commit.sh "subject" [body]` | Validate and commit files that are already staged. |
| `push.sh [remote]` | Safely push the current feature branch without force. |
| `pr.sh [--base branch]` | Push and open a pull request; never merge it. |
| `ship.sh "subject" --add path` | Stage named paths, validate, commit, push, and open a PR. |
| `ci.sh [branch\|PR]` | Summarize the latest GitHub Actions runs. |
| `ci_watch.sh [branch]` | Wait for the current commit's Actions runs and report failures. |
| `sync.sh [--update]` | Fetch remote state; explicitly fast-forward the checked-out base branch. |
| `readme_check.sh` | Report README headings and likely broken repository paths. |
| `keep_awake.sh <duration\|status\|stop>` | Manage a bounded macOS `caffeinate` session. |

Examples:

```bash
scripts/cmd/project_status.sh
scripts/cmd/ship.sh --check "docs: update requirements" --add docs/requirements
```

The helpers intentionally exclude external service integrations and cloud
resource changes.
