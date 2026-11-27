#!/bin/sh
# Sync mail accounts and update notmuch index (olantosh).
# Gmail: direct IMAP. novalconsultancy (O365): via the local DavMail gateway
# (systemd --user davmail.service, IMAP 127.0.0.1:1143) — noval is skipped
# automatically if DavMail isn't running.

# Avoid overlapping syncs
LOCKFILE="/tmp/mail-sync.lock"
if [ -f "$LOCKFILE" ] && kill -0 "$(cat "$LOCKFILE")" 2>/dev/null; then
    exit 0
fi
echo $$ > "$LOCKFILE"
trap 'rm -f "$LOCKFILE"' EXIT

# Sync Gmail accounts (direct IMAP).
# timeout guards against a hung IMAP/DavMail connection holding the lock
# forever and starving every later cron run (happened 2026-11-26: a wedged
# `mbsync novalconsultancy` held the lock ~4h, blocking gmail too). -k sends
# KILL if mbsync ignores the initial TERM.
timeout -k 15 300 mbsync gmail 2>/dev/null

# Sync novalconsultancy (O365 via DavMail) if the gateway is listening.
# Shorter cap — DavMail is the flaky leg and the one that wedged before.
if nc -z 127.0.0.1 1143 2>/dev/null; then
    timeout -k 15 180 mbsync novalconsultancy 2>/dev/null
fi

# Update notmuch index
notmuch new 2>/dev/null
