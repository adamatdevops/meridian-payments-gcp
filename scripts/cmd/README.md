# Codex CLI workflow helpers

These scripts adapt the reusable parts of the imported Grid/Claude Code toolkit
to this repository and Codex CLI. Run them from any directory inside the Git
worktree.

## Safety contract

- `CLARIFICATIONS.md` is verified against its approved immutable root commit.
- `AI-LOG.md` is excluded only from whitespace normalization so its verbatim
  transcript is not rewritten; all other checks remain active.
- Commit helpers only use already staged files or paths named with `--add`.
- Delivery helpers refuse `main`, `master`, and the configured base branch.
- Pushes are never forced, pull requests are never merged, and branches are
  never deleted.
- No helper provisions, changes, or destroys cloud resources.
- Codex runs with `workspace-write`, `on-request`, and the repository's
  project-scoped `.codex/config.toml`.

## Commands

| Command | Purpose |
| --- | --- |
| `codex.sh [args]` | Start Codex CLI in the repository with the approved safety profile. |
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
scripts/cmd/codex.sh
scripts/cmd/codex.sh exec "Review the current requirements documents"
scripts/cmd/project_status.sh
scripts/cmd/ship.sh --check "docs: update requirements" --add docs/requirements
```

The original files remain locally under the misspelled `scipts/cmd/` import and
are ignored by Git. Grid-specific Rust/Cargo, Slack, remote-approval, queue,
Notion, research-backup, desktop-nudge, and Claude telemetry scripts were not
ported because their assumptions do not apply to this project. Codex approvals
and lifecycle hooks should use Codex configuration rather than Claude hook
protocols.
