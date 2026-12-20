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

To install the built package into several distributions and verify that it
installs, runs and ships its man pages:

```bash
./scripts/debian-dist-test.sh
```

The script needs `docker` and builds the package first when `dist/` is empty.
Distributions whose `python3` is below the requirement declared in
[`debian/control`](debian/control) must refuse the package; the script fails
when a distribution behaves differently.

## Man Pages

The man pages are written in Markdown in [`man/`](man) and converted to roff by
`./scripts/man.sh`:

| Source                                                           | Page                      |
|------------------------------------------------------------------|---------------------------|
| [`man/journalcheck.1.md`](man/journalcheck.1.md)                 | `journalcheck(1)`         |
| [`man/journalcheck.yaml.5.md`](man/journalcheck.yaml.5.md)       | `journalcheck.yaml(5)`    |
| [`man/journalcheck.service.8.md`](man/journalcheck.service.8.md) | `journalcheck.service(8)` |

The generated `.1`, `.5` and `.8` files are committed, so neither the wheel nor
the Debian package needs `pandoc`. After editing a source, regenerate them:

```bash
./scripts/man.sh
```

Preview a page with `man -l man/journalcheck.1`. CI runs
`./scripts/man.sh --check` and fails if a committed page differs from the
generated one.

## Releasing

Add the release notes under `## [Unreleased]` in [`CHANGELOG.md`](CHANGELOG.md) and
commit them, then run:

```bash
./scripts/release.sh v1.0.6
```

This bumps `__version__` in [`src/journalcheck/__init__.py`](src/journalcheck/__init__.py),
moves `[Unreleased]` to the new version, updates the link references, and creates the
release commit and the annotated tag. The script refuses to run on a dirty working
tree, on an empty `[Unreleased]` section, and on a version that is not greater than
the current one.

The release notes are generated from [`CHANGELOG.md`](CHANGELOG.md) on demand by
[`scripts/release-notes.sh`](scripts/release-notes.sh):

```bash
./scripts/release-notes.sh v1.0.6        # notes for a released version
./scripts/release-notes.sh unreleased    # notes for the [Unreleased] section
```

The script prints the matching section to standard output and fails when the section
is missing or has no entries. `scripts/release.sh` calls it to validate both the
`[Unreleased]` section before rewriting and the new section afterwards, and the
release workflow calls it to build the body of the GitHub release.

Pushing stays manual:

```bash
git push origin main --tags
```

The tag triggers the release workflow (PyPI, Debian package, APT repository and
GitHub release).
