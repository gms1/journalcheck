---
title: journalcheck.service
section: 8
footer: journalcheck
---

# NAME

journalcheck.service, journalcheck.timer - systemd units shipped with
**journalcheck**(1)

# DESCRIPTION

The Debian and RPM packages install two units:

`journalcheck.service`

:   A `Type=oneshot` service that runs `/usr/bin/journalcheck`.  It runs as the
    system user `journalcheck`, which is a member of the `systemd-journal`
    group and therefore allowed to read the journal.  The unit sets
    `JOURNALCHECK_SERVICE=1`, which suppresses the output on standard output;
    the report is only delivered through `output_command` or `email_to` in the
    configuration.  See **journalcheck.yaml**(5).

`journalcheck.timer`

:   A timer that starts the service hourly:

    ```
    [Timer]
    OnCalendar=hourly
    Persistent=true
    ```

    `Persistent=true` makes systemd catch up on a missed run, for example
    after the machine was powered off.  A run that fails is not retried.

The timer is installed but neither enabled nor started, so nothing is
scheduled until it is enabled on purpose.

# FILES

`/lib/systemd/system/journalcheck.service`

`/lib/systemd/system/journalcheck.timer`

`/var/lib/journalcheck`

:   State directory, owned by the `journalcheck` user.  It holds the cursor
    file, so that consecutive runs only report new entries.

`/etc/journalcheck.d`

:   Drop-in configuration directory.  Files placed here are merged after
    `/etc/journalcheck.yaml`.

# EXAMPLES

Enable and start the timer at boot:

```
sudo systemctl enable --now journalcheck.timer
```

Inspect the schedule and the last run:

```
systemctl list-timers journalcheck.timer
systemctl status journalcheck.timer
journalctl -u journalcheck.service
```

Run the check immediately, without waiting for the timer:

```
sudo systemctl start journalcheck.service
```

Override the schedule without editing the shipped unit.  The override is
stored in `/etc/systemd/system/journalcheck.timer.d/`:

```
sudo systemctl edit journalcheck.timer
```

```
[Timer]
OnCalendar=
OnCalendar=*-*-* 06:00:00
```

The empty `OnCalendar=` resets the inherited value; see **systemd.timer**(5)
and **systemd.time**(7).

# NOTES

Because the service is `oneshot` and started by a timer, every run is a fresh
process.  Upgrading the package therefore never leaves a long running process
with old code behind; at most a run that is in flight finishes with the
version it started with.

The report is discarded when neither `output_command` nor `email_to` is
configured, since standard output of the service is not visible.  Configure at
least one of them before enabling the timer.

# SEE ALSO

**journalcheck**(1), **journalcheck.yaml**(5), **systemctl**(1),
**systemd.unit**(5), **systemd.timer**(5), **systemd.time**(7),
**journalctl**(1)
