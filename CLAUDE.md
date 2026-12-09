# Dev container features and templates

The owner's reusable dev container setup, published publicly to GHCR. `README.md` covers usage, the security model and releasing; read it first.

## Layout
- `features/src/claude-sandbox/`: the core feature (Claude Code, firewall, isolated config volume). `init-firewall.sh` is adapted from Anthropic's reference container; keep it diffable against upstream (https://github.com/anthropics/claude-code/tree/main/.devcontainer).
- `features/test/claude-sandbox/`: `test.sh` for default options; `scenarios.json` plus `<scenario>.sh` for option combinations.
- `templates/src/<id>/`: `devcontainer-template.json` plus `.devcontainer/devcontainer.json`. Templates reference the published feature at `:1`.
- `templates/test/run.sh <id>`: smoke test. It swaps in the local feature, so feature and template changes are tested together.
- `.github/workflows/`: `test.yaml` on PR and push; `release.yaml` publishes after a green Test on `main`.

## Rules
- **Allowlist:** never let the firewall read anything from the workspace. The allowlist is fixed at build time on purpose (see the README security model).
- **Versioning:** any change to a feature or template needs a semver bump in its JSON, or it won't publish.
- **Testing:** run the relevant local tests before saying something works. Docker is needed.
- **Commits:** use the owner's git identity, with no Claude co-author or attribution trailer. Commit or push only when asked.

## Owner preferences
Concise and direct. Clean, idiomatic code with no boilerplate. YAGNI, no defensive code for impossible cases, comments only for non-obvious "why", no emoji.
