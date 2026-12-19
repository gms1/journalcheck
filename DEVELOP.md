# Development

## Setup

### Prerequisites

pyenv is not absolutely necessary, but it is recommended
### Install System and Python and dependencies

```bash
./scripts/install.sh
```

Or manually:
```bash
sudo apt-get install libsystemd-dev libsqlite3-dev  # Debian/Ubuntu
sudo dnf install systemd-devel sqlite-devel         # Fedora/RHEL
pyenv install -s # when using pyenv
pyenv local # when using pyenv
pip install -e . --group dev
```

## Upgrade

```bash
./scripts/upgrade.sh
```

This upgrades the pyenv-managed Python to the latest patch release of the version
pinned in `.python-version` (updating `.python-version`), upgrades pip, and upgrades
the dependencies.

To also update pyenv itself, pass `--pyenv` (requires the
[pyenv-update](https://github.com/pyenv/pyenv-update) plugin):

```bash
./scripts/upgrade.sh --pyenv
```

## Linting

```bash
./scripts/lint.sh
```

This runs `ruff format --check`, `ruff check` and `mypy`. To apply the automatic
fixes and formatting, run `./scripts/format.sh`.

## Testing

```bash
./scripts/test.sh
```

View HTML coverage report: `htmlcov/index.html`

## Building Python Package

```bash
./scripts/build.sh
```

## Building Debian Package

```bash
./scripts/debian.sh
```

## Releasing

Add the release notes under `## [Unreleased]` in [`CHANGELOG.md`](CHANGELOG.md) and
commit them, then run:

```bash
./scripts/release.sh v1.0.6
```

This bumps `__version__` in [`src/journalcheck/__init__.py`](src/journalcheck/__init__.py),
moves `[Unreleased]` to the new version, updates the link references, regenerates
`CHANGELOG-latest.md`, and creates the release commit and the annotated tag. The
script refuses to run on a dirty working tree, on an empty `[Unreleased]` section,
and on a version that is not greater than the current one.

Pushing stays manual:

```bash
git push origin main --tags
```

The tag triggers the release workflow (PyPI, Debian package, APT repository and
GitHub release).
