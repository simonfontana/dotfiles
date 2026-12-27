# Read by every zsh, including the login shell greetd starts the desktop
# session with (/etc/greetd/environments), so GUI apps get this environment too

typeset -U path # no duplicates
path=(~/.local/bin $path ~/go/bin ~/.cargo/bin)

export EDITOR=nvim

# Ubuntu's /etc/zsh/zshrc would set up completion before .zshrc does it
skip_global_compinit=1

# Qt apps follow the dark mode setting through the portal (item 42). Plasma
# sets its own in ~/.config/plasma-workspace/env/qt-platform-theme.sh.
export QT_QPA_PLATFORMTHEME=xdgdesktopportal

# Ubuntu's only app menu is GNOME's. Without this, Dolphin finds no apps to open
# files with in Sway.
if [[ ! -e /etc/xdg/menus/applications.menu && -e /etc/xdg/menus/gnome-applications.menu ]]; then
    export XDG_MENU_PREFIX=gnome-
fi
