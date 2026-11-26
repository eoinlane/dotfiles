# Emacs daemon clients.
# Daemon runs as a user service: `systemctl --user enable --now emacs`.
# (EDITOR is intentionally left alone — nvim stays the default editor.)

if type -q emacsclient
    # Terminal frame in this tty (tmux / Ghostty friendly).
    alias em 'emacsclient -nw'
    # New GUI frame (e.g. over RDP); -n = don't block the shell.
    alias emg 'emacsclient -c -n'
end
