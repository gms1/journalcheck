---
title: journalcheck.yaml
section: 5
footer: journalcheck
---

# NAME

journalcheck.yaml - configuration file for **journalcheck**(1)

# DESCRIPTION

The configuration is YAML.  It is read from `/etc/journalcheck.yaml`
(`/etc/journalcheck.yml` is used as a fallback) and from every `*.yaml` and
`*.yml` file in `/etc/journalcheck.d`, in sorted file name order.  When
**journalcheck -c** *file* is used, only that file is read and the
configuration directory is ignored.

Before any file is read, the embedded defaults of the **DEFAULT VIOLATIONS**
section below are loaded as the first layer, so those identifiers and their
violation patterns always exist.

Files are merged in the order they are read.  Scalar keys are overwritten by
later files.  Inside `identifiers`, the `ignore` and `violations` lists are
concatenated and `priority` is overwritten.  Duplicate patterns are removed,
keeping the position of the first occurrence.  Unknown keys are rejected with
an error instead of being ignored, so that typos do not silently disable
filtering.

Command line options are applied last: **-p** overrides `priority` and **-o**
overrides `format`.

# KEYS

| Key              | Default      |
|------------------|--------------|
| `priority`       | `info`       |
| `format`         | `short`      |
| `cursor_file`    | see below    |
| `output_command` | unset        |
| `email_to`       | unset        |
| `email_subject`  | `Journal Alerts` |
| `identifiers`    | empty        |

`priority` (name or number from 0 to 7)

:   Global priority threshold.  An entry is reported if its journal priority
    is numerically less than or equal to this value, i.e. if it is at least as
    severe.

    | Value | Name    | Value | Name   |
    |-------|---------|-------|--------|
    | 0     | emerg   | 4     | warning |
    | 1     | alert   | 5     | notice  |
    | 2     | crit    | 6     | info    |
    | 3     | err     | 7     | debug   |

`format` (`short` or `json`)

:   `short` prints one readable line per entry, `json` prints one JSON object
    per entry.  Reboot and shutdown markers are only produced in the `short`
    format.

`cursor_file` (path, default `/var/lib/journalcheck/cursor`)

:   File that stores the cursor of the last processed entry.  If the file does
    not exist, journalcheck starts at the entries of the last 24 hours.  Set
    this to an empty value to disable position tracking, in which case the
    whole journal is read on every run.

    Note that no default is applied when the configuration is read with
    **-c** *file*: in that case position tracking is off unless the key is
    set explicitly.

`output_command` (command)

:   Shell command that the report is piped to, for example
    `notify-send 'Journal Alert'`.  The command is run with `sh -c`.

`email_to` (address)

:   Address the report is mailed to with **mail**(1).

`email_subject` (string)

:   Subject used for `email_to`.

`identifiers` (mapping)

:   Mapping from journal identifier to its own filter settings.  The key is
    either an exact identifier name or a regular expression enclosed in
    slashes.  Exact names take precedence over regular expressions, and the
    first matching regular expression wins.

# IDENTIFIER SETTINGS

`priority`

:   Priority threshold for this identifier, overriding the global `priority`.
    Accepts a name or a number from 0 to 7.

`violations`

:   List of regular expressions.  An entry whose message matches one of them
    is always reported and marked as `[VIOLATION]`, regardless of its
    priority.  Matching is a substring match, so the pattern does not have to
    cover the whole message.

`ignore`

:   List of regular expressions.  An entry whose message matches one of them
    is suppressed.  The pattern must match the whole message, so `foo` does not
    match `a foo b` but `.*foo.*` does.

Both lists are matched case-insensitively.  Identifier names are matched
case-sensitively; use an inline flag such as `/^(?i)cron$/` to match
regardless of case.

Violations are checked first, then the priority, then the ignore patterns.
An entry that matches both a violation and an ignore pattern is therefore
reported.

Without any matching identifier configuration an entry is filtered only by
the global `priority`.

# DEFAULT VIOLATIONS

The following identifiers always exist and come with violation patterns.
Configured `violations` for these identifiers are appended to the defaults.
Passing **--no-default-violations** to **journalcheck**(1) skips this section.

`kernel`

:   I/O error, Out of memory, Killed process

`sshd`

:   Invalid user, Failed password, Connection closed by authenticating user

`sudo`

:   authentication failure, incorrect password attempt, unknown user, user
    NOT in sudoers

`su`

:   FAILED SU, authentication failed

`smartd`

:   SMART Failure, reached.*limit, Currently unreadable.*sectors, Offline
    uncorrectable sectors

# EXAMPLE

```yaml
priority: warning
format: short

cursor_file: /var/lib/journalcheck/cursor
output_command: "notify-send 'Journal Alert'"
email_to: "admin@example.com"
email_subject: "Journal Alerts"

identifiers:
  sshd:
    priority: info
    ignore:
      - ".*session opened.*"
      - ".*session closed.*"

  /^(?i)cron$/:
    priority: notice
    ignore:
      - ".*session opened.*"

  /^myapp-/:
    priority: debug
    violations:
      - "database connection lost"

  /^.*$/:
    violations:
      - "(error|failed)"
```

The last entry is a catch-all regular expression, so it applies to every
identifier that did not match an earlier one.  Combined with the violation
patterns of the identifiers above, the effect is that everything containing
`error` or `failed` is reported, that `sshd` and `cron` are additionally
filtered by their own ignore lists, and that anything else below `warning` is
dropped.

# SEE ALSO

**journalcheck**(1), **journalcheck.service**(8), **journalctl**(1)
