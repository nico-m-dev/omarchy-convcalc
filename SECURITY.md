# Security policy

## Reporting a vulnerability

Please do not open a public issue for security problems. Use GitHub's private
vulnerability reporting for this repository:

https://github.com/nico-m-dev/omarchy-convcalc/security/advisories/new

Include:

- what the problem is and where it is
- how to reproduce it
- the affected version or commit
- the impact, and any suggested fix

I aim to respond within a few days. Please give me time to fix the issue before
publishing details.

## Supported versions

The latest release and the `main` branch are supported. Older releases may not
receive fixes.

## Clipboard

The calculator and converter inputs are read-only to Qt and are edited from
physical key events. They never read the system clipboard, and paste is
intentionally unavailable in those fields. This avoids a Qt/Wayland clipboard
read that has no total byte limit or deadline (QTBUG-149610) while the shell
and the plugin share one process.

## Scope

This policy covers The plugin QML, manifest and scripts. Problems in third-party dependencies belong upstream,
unless this repository uses them in a way that creates a new issue.

Do not include live credentials in a report. If a secret may have been exposed,
rotate it first.