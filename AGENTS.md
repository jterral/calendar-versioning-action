# AGENTS.md

GitHub composite action that generates CalVer git tags (`YY.WW.PATCH`). See `README.md` for usage.

## Layout

| Path | Role |
| --- | --- |
| `action.yml` | The action itself: tag generation and optional push |
| `.mise-tasks/action/` | Tests that run the `generate-tag` script of `action.yml` with simulated dates |
| `.github/workflows/ci.yml` | Hooks (shared workflow), tests and an end-to-end run of the action |
| `.github/workflows/pr-lint.yml` | Calls the shared PR title check |
| `.github/workflows/release.yml` | Calls the shared release workflow |

## Tooling

- Tools are managed with mise (`mise.toml`); shared tasks are imported from [mise-tasks](https://github.com/jterral/mise-tasks) (`v5`).
- Hooks are defined in `.pre-commit-config.yaml` and run with prek: `mise run pre-commit:run-all`.
- Run the tests with `mise run action:test` (requires GNU `date`).
- Reusable workflows come from [github-workflows](https://github.com/jterral/github-workflows) (`@v1`).

## Contributing

- Write all repository content in English.
- Commits and PR titles follow Conventional Commits with a mandatory scope.
- Allowed types: `feat`, `fix`, `chore`, `docs`, `refactor`.
- Releases are SemVer, computed by GitVersion (`GitVersion.yml`): merging to `main` publishes a release and moves the major tag. The CalVer format is what the action produces, not how it is versioned.
- Keep the inputs and outputs of `action.yml` in sync with `README.md`.
