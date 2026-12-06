@AGENTS.md

## Claude Code notes

- Follow the workflow in AGENTS.md §3 exactly: issue → branch → commit → PR. Never enable auto-merge, never merge a PR, never push to `main`.
- Before starting a feature, read the matching screen in `docs/wireframes/index.html` (screen IDs such as `s-home`) and `docs/architecture.md`.
- Use the `gh` CLI for issues and PRs. In the sandboxed desktop app it needs to run outside the sandbox (it reads the keychain and system certificates).
- Keep PRs to one issue. Open a new issue for anything you notice that is out of scope.
- Commit messages and PR descriptions carry no AI attribution lines.
