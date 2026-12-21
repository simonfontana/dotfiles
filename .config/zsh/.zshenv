# Read by every zsh, including the login shell greetd starts the desktop
# session with (/etc/greetd/environments), so GUI apps get this environment too

typeset -U path # no duplicates
path=(~/.local/bin $path /usr/local/go/bin ~/go/bin ~/.cargo/bin ~/.lmstudio/bin)

export EDITOR=nvim

# Qt apps follow the dark mode setting through the portal (item 42). Plasma
# sets its own in ~/.config/plasma-workspace/env/qt-platform-theme.sh.
export QT_QPA_PLATFORMTHEME=xdgdesktopportal
