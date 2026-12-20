---
title: journalcheck
section: 1
footer: journalcheck
---

# NAME

journalcheck - audit the systemd journal and report noteworthy entries

# SYNOPSIS

**journalcheck** [**-c** *file*] [**-p** *priority*] [**-o** *format*] [**-t**] [**--show-config**]

# DESCRIPTION

**journalcheck** reads the systemd journal and prints the entries that are
worth reporting.  It is inspired by **logcheck**(8), but works on the journal
instead of on log files and adds priority filtering.

Every journal entry is attributed to an *identifier*, taken from the
`SYSLOG_IDENTIFIER` field and falling back to `_COMM`.  Each identifier is
matched against the configuration, which decides which entries are printed:

1. Entries matching a **violations** pattern are always printed and marked
   with `[VIOLATION]`.
2. Otherwise the entry is printed only if its priority is at least as severe
   as the priority configured for the identifier.
3. **ignore** patterns suppress matching entries.

Position tracking is cursor based.  The cursor of the last processed entry is
stored in a file so that the next run only reports entries added since.  If no
cursor file exists yet, journalcheck starts at the entries of the last 24
hours.  The cursor is only written when something was reported.

In the `short` output format journalcheck also inserts markers for reboots:

```
=== BOOT ===
=== REBOOT ===
=== SHUTDOWN ===
```

A `=== BOOT ===` marker is emitted when the journal boot ID changes between two
entries, a `=== REBOOT ===` or `=== SHUTDOWN ===` marker when systemd-logind
announces a reboot or a poweroff.  Markers are only inserted when entries are
reported at all, and they are not available in the `json` format.

# OPTIONS

**-c** *file*, **--config** *file*

:   Use *file* as the main configuration file instead of
    `/etc/journalcheck.yaml`.  When this option is given the configuration
    directory `/etc/journalcheck.d` is not read.

**-p** *priority*, **--priority** *priority*

:   Override the global priority threshold.  Accepts a name (`emerg`, `alert`,
    `crit`, `err`, `warning`, `notice`, `info`, `debug`) or a number from 0 to
    7.

**-o** *format*, **--output** *format*

:   Override the output format.  Accepts `short` and `json`.

**-t**, **--test**

:   Test mode.  Report entries, but do not update the cursor file, so the next
    run reports the same entries again.

**--no-default-violations**

:   Do not load the embedded default violations.  Without them the `kernel`,
    `sshd`, `sudo`, `su` and `smartd` identifiers only exist if the
    configuration declares them, and they carry no violation patterns of their
    own.

**--show-config**

:   Print the merged configuration as YAML and exit.  Useful to check how the
    main configuration file, the configuration directory and the command line
    options combine.  The output is a valid configuration file, so it can be
    captured, edited and passed back with **-c**.

**-h**, **--help**

:   Print a usage summary and exit.

# OUTPUT

**short** (default)

:   One line per entry:

    ```
    Mar 29 14:00:01 hostname sshd[1234] [VIOLATION]: Failed password for invalid user
    ```

**json**

:   One JSON object per entry, containing the journal fields plus a `SEVERITY`
    field for violation matches.

When the environment variable `JOURNALCHECK_SERVICE` is set, journalcheck does
not write to standard output.  The systemd unit that is shipped with the
package sets it, so that output is only delivered through the configured
`output_command` or `email_to` channels.

# EXIT STATUS

**0**

:   Success, regardless of whether entries were reported.

**1**

:   An error occurred.  Invalid configuration, a configuration file that does
    not exist, or a failure while reading the journal or writing the cursor
    file.

# FILES

`/etc/journalcheck.yaml`

:   Main configuration file.  `/etc/journalcheck.yml` is used as a fallback if
    it exists.

`/etc/journalcheck.d/*.yaml`

:   Additional configuration files, merged in sorted order after the main
    file.

`/var/lib/journalcheck/cursor`

:   Default cursor file.

# EXAMPLES

Report everything the configuration considers noteworthy:

```
journalcheck
```

Check the merged configuration after editing the configuration files:

```
journalcheck --show-config
```

Report on a different configuration file without consuming entries, then send
the result by mail:

```
journalcheck -c ./test.yaml -t | mail -s "Journal Alerts" admin@example.com
```

# SEE ALSO

**journalcheck.yaml**(5), **journalcheck.service**(8), **systemctl**(1),
**journalctl**(1)

# AUTHOR

Guenter Sandner

# COPYRIGHT

MIT License.

