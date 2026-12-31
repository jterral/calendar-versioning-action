# 📅 Git CalVer Generator

[![GitHub release](https://img.shields.io/github/release/jterral/calendar-versioning-action.svg)](https://github.com/jterral/calendar-versioning-action/releases)
[![GitHub marketplace](https://img.shields.io/badge/marketplace-git--calver--generator-blue?logo=github)](https://github.com/marketplace/actions/git-calver-generator)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**Effortlessly implement Calendar Versioning (CalVer) in your GitHub workflows!** 🚀

This GitHub Action automatically generates time-based version tags following the CalVer format.

## ✨ Features

- **🔄 Automatic Version Generation**: Creates CalVer tags based on year and week number
- **📈 Incremental Releases**: Handles multiple releases in the same week with automatic incrementing
- **🎯 Zero Configuration**: Works out of the box with sensible defaults
- **🔧 Flexible Options**: Customize commit behavior and user information
- **⚡ Lightweight**: Composite action with minimal overhead
- **📊 Dual Output**: Provides both clean tags and build-numbered versions

## 🏷️ Version Format

This action generates versions in the format: `YY.WW.PATCH`

- **YY**: Last two digits of the ISO 8601 week-based year
- **WW**: ISO 8601 week number (1-53, no leading zero)
- **PATCH**: Highest existing patch of the week plus one, starting at 0

**Examples:**

- First release of week 42 in 2025: `25.42.0`
- Second release of the same week: `25.42.1`
- First release of week 5 in 2026: `26.5.0`
- With build number: `25.42.1+1234`

> [!NOTE]
> ISO weeks start on Monday, and a week belongs to the year that contains its Thursday. The days around January 1st can therefore count for the previous or the next year: December 29, 2025 produces `26.1.x`, not `25.52.x`.
> Before v2, the action used `%y.%U` (weeks starting on Sunday, 00-53, zero-padded). See "Upgrading from v1" below.

### Upgrading from v1

v2 changes the generated tags: the week follows ISO 8601 and has no leading zero. On the week you switch, the week number can differ from the one v1 would have produced, so check that the first v2 tag is higher than your latest v1 tag.

## 🚀 Quick Start

### Step 1: Setup Your Workflow

```yaml
name: Release
on:
  push:
    branches: [main]

permissions:
  contents: write

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - name: Generate CalVer tag
        id: calver
        uses: jterral/calendar-versioning-action@v2

      - name: Create GitHub Release
        uses: softprops/action-gh-release@v3
        with:
          tag_name: ${{ steps.calver.outputs.tag }}
          name: Release ${{ steps.calver.outputs.version }}
```

### Step 2: Customize (Optional)

```yaml
- name: Generate CalVer tag with prefix
  uses: jterral/calendar-versioning-action@v2
  with:
    tag-prefix: 'api-'
    tag-push: 'true'
    commit-email: 'bot@mycompany.com'
    commit-name: 'Release Bot'
```

## 📋 Inputs

| Input | Description | Required | Default |
|-------|-------------|----------|---------|
| `tag-prefix` | Optional prefix for the tag (e.g., 'api-') | No | `""` (empty) |
| `tag-push` | Whether to push the tag to the remote repository | No | `false` |
| `commit-email` | Git user email of the tagger | No | `github-actions[bot]@users.noreply.github.com` |
| `commit-name` | Git user name of the tagger | No | `github-actions[bot]` |

The action always creates the tag locally, as an annotated tag whose message is the `version` output. `tag-push` only decides whether it is pushed to `origin`: with `false`, the tag exists in the runner's clone only, until you push it yourself or a later step creates it on GitHub (for example a release).

## 📤 Outputs

| Output | Description | Example |
|--------|-------------|---------|
| `tag` | The generated CalVer tag (with prefix if specified) | `25.42.1` or `api-25.42.1` |
| `version` | Tag with the workflow run number as build metadata | `25.42.1+1234` |

## 💡 Use Cases

- **🏢 Enterprise Applications**: Predictable versioning for business applications
- **📱 Mobile Apps**: Clear release cycles tied to calendar weeks
- **🌐 Web Services**: API versioning that correlates with deployment schedules
- **📦 Library Releases**: Time-based versioning for regular maintenance releases
- **🔄 Continuous Deployment**: Automated versioning for CD pipelines

## 🛠️ Advanced Usage

### Conditional Tagging

```yaml
- name: Generate version (no push)
  id: calver
  uses: jterral/calendar-versioning-action@v2
  with:
    tag-push: 'false'

- name: Manual tag push
  if: github.ref == 'refs/heads/main'
  run: |
    git push origin ${{ steps.calver.outputs.tag }}
```

### API Versioning with Prefix

```yaml
- name: Generate API version
  id: calver
  uses: jterral/calendar-versioning-action@v2
  with:
    tag-prefix: 'api-'
    tag-push: 'true'

- name: Use the versioned API tag
  run: |
    echo "API version: ${{ steps.calver.outputs.tag }}"
    echo "Full version: ${{ steps.calver.outputs.version }}"
```

### Docker Image Tagging

```yaml
- name: Generate CalVer
  id: calver
  uses: jterral/calendar-versioning-action@v2

- name: Build and push Docker image
  env:
    TAG: ${{ steps.calver.outputs.tag }}
    VERSION: ${{ steps.calver.outputs.version }}
  run: |
    # Docker tags do not allow "+": use "-" for the build number
    docker build -t "myapp:${TAG}" -t "myapp:${VERSION/+/-}" .
    docker push --all-tags myapp
```

## ⚠️ Requirements

- **Git Repository**: The action automatically checks out the repository with full history (`fetch-depth: 0`)
- **Write Permissions**: If using `tag-push: true`, make sure your [workflow has `contents: write` permission](https://docs.github.com/en/actions/using-jobs/assigning-permissions-to-jobs).

## 🤝 Contributing

We welcome contributions! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

### Development

Tooling is managed with [mise](https://mise.jdx.dev/) (see `mise.toml`).

```bash
mise install                    # install prek, yq and gitversion
mise run pre-commit:install     # install git hooks (pre-commit + commit-msg)
mise run pre-commit:run-all     # run all hooks
mise run action:test            # test the tag generation (requires GNU date)
```

Commits and PR titles follow [Conventional Commits](https://www.conventionalcommits.org/) (scope required).
The action itself is released with SemVer: merging to `main` publishes a release and moves the major tag.

## 📄 License

This project is licensed under the [MIT License](LICENSE) - see the LICENSE file for details.

## ⭐ Support

If this action helped you, please consider giving it a star! ⭐

Found a bug or have a feature request? [Open an issue](https://github.com/jterral/calendar-versioning-action/issues) - we're here to help!
