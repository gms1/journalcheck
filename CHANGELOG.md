# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.8] - 2026-12-20

- added `--no-default-violations` to skip the embedded default violations
- refactoring: the embedded default violations are loaded as the first configuration layer, so
  we don't need to consult `DEFAULT_VIOLATIONS` while parsing the configuration

## [1.0.7] - 2026-12-20

- added man pages for the command, the configuration file and the systemd units
- the Debian package now requires Python 3.12 or higher, `adduser` and `systemd`
- `--show-config` outputs `format` as a plain string instead of a Python object tag
- duplicate `ignore` and `violations` patterns are dropped while keeping the order of
  the first occurrence, so the output of `--show-config` can be used as a config file

## [1.0.6] - 2026-12-19

- build the Debian package as `3.0 (quilt)` with a separate upstream tarball
- replaced `requirements.txt` with a PEP 735 dev dependency group
- improved build scripts

## [1.0.5] - 2026-10-10

- fixed default violations documentation in README
- modernized packaging metadata (PEP 639 license)
- adapted Debian build to system setuptools (< 77), which lacks PEP 639 support

## [1.0.4] - 2026-03-15

- reboot/shutdown detection
- refactoring

## [1.0.3] - 2026-03-14

- improved boot detection

## [1.0.2] - 2026-03-07

- improved configuration validation
- fixed unbound exception if no entries were processed
- improved error handling for writing to cursor file
- small refactoring

## [1.0.1] - 2026-03-01

- print to stdout even if other output options are enabled
- display the order of the identifiers in --show-config as they are handled
- fixed applying default violations
- small refactorings

## [1.0.0] - 2026-02-22

- first stable version

## [0.0.8] - 2026-02-22

### Features
- apt repository for Debian and Ubuntu

### Fixes

- fixed unexpected error: Unknown keys in config: output_command
- fixed missing properties when merging

## [0.0.5] - 2026-02-21

### Featurs
- Initial release
- Priority-based filtering with systemd journal integration
- Per-identifier priority configuration
- Regex pattern matching for identifiers (case-sensitive with (?i) support)
- Case-insensitive ignore and violation patterns
- Pre-configured violation patterns for common services (sshd, sudo, su, smartd, kernel)
- Cursor-based tracking to process only new entries
- Multiple output formats (short, json)
- Modular configuration via `/etc/journalcheck.yaml` and `/etc/journalcheck.d/*.yaml`
- Systemd timer integration for automated checking
- Output piping to commands or email
- `--test` flag to run without updating cursor
- `--show-config` flag to display merged configuration
- PyPI package distribution
- Debian package distribution
- CI/CD with GitHub Actions
- Test suite with 95% coverage

[Unreleased]: https://github.com/gms1/journalcheck/compare/v1.0.8...HEAD
[1.0.8]: https://github.com/gms1/journalcheck/releases/tag/v1.0.8
[1.0.7]: https://github.com/gms1/journalcheck/releases/tag/v1.0.7
[1.0.6]: https://github.com/gms1/journalcheck/releases/tag/v1.0.6
[1.0.5]: https://github.com/gms1/journalcheck/releases/tag/v1.0.5
[1.0.4]: https://github.com/gms1/journalcheck/releases/tag/v1.0.4
[1.0.3]: https://github.com/gms1/journalcheck/releases/tag/v1.0.3
[1.0.2]: https://github.com/gms1/journalcheck/releases/tag/v1.0.2
[1.0.1]: https://github.com/gms1/journalcheck/releases/tag/v1.0.1
[1.0.0]: https://github.com/gms1/journalcheck/releases/tag/v1.0.0
[0.0.8]: https://github.com/gms1/journalcheck/releases/tag/v0.0.8
[0.0.5]: https://github.com/gms1/journalcheck/releases/tag/v0.0.5
