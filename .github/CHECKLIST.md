Checklist
=========

The makeover from Ubuntu and i3 to Fedora and Sway, one item at a time.
For each item: how it worked before, how it works with today's defaults, how others do it, then a decision and one commit.
Delete this file when the list is done.

## Phase 0: foundation

- [x] 1. Repo and bootstrap
  - This checklist and the README live in `.github/`.
  - Bootstrap uses `bootstrap.d/` so other distros can be added later; Fedora only for now. Added with the first item that installs something.
  - yadm is a pinned release download into `~/.local/bin`.
  - `main` is pushed after every item; it becomes the default branch when it can set up a machine.
- [x] 2. Git config
  - Lives in `~/.config/git/`; per-machine settings go in the untracked `config.local`.
  - delta is the pager; `git d` shows it side by side. ydiff is gone.
  - Editor comes from `$EDITOR` (item 11); diff and merge use git's built-in nvimdiff (item 44).
  - Trying the settings from GitButler's "How Core Git Developers Configure Git".
- [x] 3. Fonts
  - Symbols Nerd Font, pinned and downloaded by the bootstrap, is a fontconfig fallback, so any font shows the icons.
  - Fedora's packaged Cascadia NF was rejected: it lacks about 13% of the icons, among them nvim's yaml icon.
  - The text font is chosen at item 13.
- [x] 56. Snapshots: snapper
  - Hourly snapshots of `/` and `/home`, both kept 24 hourly, 7 daily, 4 weekly, 6 monthly. The steps are in the README, not the bootstrap: they're done once per machine, all as root.
  - Only the timeline timer had been enabled, so no snapshot was ever deleted; about 1,500 of them filled the disk in December 2026.
  - No snapshot before each dnf transaction: `python3-dnf-plugin-snapper` only works with dnf4, and dnf5 needs a hand-written actions file. The hourly snapshots of `/` cover updates.
  - Game files and caches are subvolumes, so snapshots skip them. Snapper's filters only affect comparing and restoring, and the `EXCLUDE=` line the old config had did nothing.
  - No backup to another disk; not needed.

## Phase 1: shell and terminal

- [x] 4. Login shell: zsh via `chsh`
  - The bootstrap runs `chsh` when the login shell isn't zsh.
  - Only the packages script has a number prefix, so it runs before the scripts that need what it installs. The others run in alphabetical order; give a script a number only if it depends on another one.
  - With zsh as the login shell, SDDM no longer reads `~/.bash_profile`; the session environment is item 11.
- [x] 5. zsh behaviour: vi mode, cursor shapes, word movement, history, Ctrl keys
  - Config lives in `~/.config/zsh/`; `~/.zshenv` only points zsh there. History is in `~/.local/state/zsh/`.
  - Built-in vi mode, plus zsh's bundled vim text objects and surround.
  - History is shared between terminals right away; HISTSIZE and SAVEHIST now match, so it really keeps 100,000 lines.
  - New from current practice: fzf on Ctrl+R/Ctrl+T/Alt+C, ↑/↓ search by what's typed, `autocd`.
  - Editing the line in `$EDITOR` moved to Ctrl+X Ctrl+E; it was shadowed by Ctrl+E before.
  - Bracketed paste is back on, so a pasted line waits for Enter.
- [x] 6. Completion: compinit, menu select, docker-compose, go-task
  - Built-in completion with the old menu keys: hjkl and Shift+Tab. New: lowercase also matches uppercase, ls colours, group headings.
  - The cache lives in `~/.cache/zsh/`.
  - The old docker-compose completion was never on `fpath`, and docker-compose v1 is gone; dropped. Docker versus podman is item 46.
  - go-task's own RPM ships its completion. fzf-tab was rejected: not packaged, and fzf's `**<Tab>` covers most of it.
- [x] 7. Plugins: autosuggestions and syntax highlighting (from Fedora packages)
  - Fedora's packages replace the submodules; both run with their default settings.
  - → and Ctrl+E accept a suggestion and Ctrl+→ takes a word; the old Ctrl+L accept and Ctrl+J accept-and-run stay for now.
  - Suggestions come from history only; the completion source would run slow completions such as kubectl's on every key.
  - fast-syntax-highlighting (not packaged) and zsh-autocomplete (replaces item 6's menu) were rejected.
- [x] 8. Prompt: spaceship with a slimmer config, Ctrl+G toggles git info
  - Spaceship stays: its git section is drawn in the background, so huge monorepos don't hold up the prompt. Starship waits for git, and Pure lacks exit code and jobs.
  - A pinned release download by the bootstrap; not packaged in Fedora.
  - The order is listed in `.zshrc` instead of 50 removals: dir, git, venv, exec time, jobs, exit code, char. Battery is dropped on the desktop.
  - Git is always shown; Ctrl+G is gone. It had done nothing since 2022, when the upgrade removed the git section.
- [x] 9. Moving around: autojump, lf on Ctrl+P
  - zoxide replaces autojump, which has had no release since 2019. It keeps its default commands, `z` and `zi`, rather than `j`.
  - No terminal file manager for now; fzf's Alt+C and `zi` cover hopping between folders. Ctrl+P is free.
- [x] 10. Aliases and functions: `..`, `ex`, `wttr`, docker/k8s, the Satisfactory network hack
  - Kept: the `ls` family, `vi`/`vim` as nvim, `history` showing everything, `wttr`.
  - `x` runs `bsdtar -xf`, which replaces the `ex` function and also shadowed vim's `ex`.
  - Dropped: the `..` family (`autocd` does it), grep colours (Fedora sets them), history and time shortcuts, `bc`, `less -R`, `truevim`, `e`, `wttr_repeat`, the Satisfactory network hack.
  - docker aliases move to item 46; `k`, `h`, `gg` and colordiff to item 12.
- [x] 11. Environment and PATH: Go, cargo, Homebrew, Android SDK, nvim, LM Studio, the secrets file, EDITOR
  - Set in `~/.config/zsh/.zshenv`, which every zsh reads, including the login shell the login screen starts the session with (item 54), so GUI apps get it too.
  - PATH: `~/.local/bin` first; Go, cargo and LM Studio last.
  - `EDITOR` is nvim from Fedora's package; its config is item 44. cargo is Fedora's package, only for `cargo install`.
  - Homebrew is dropped: Fedora packages nearly every tool it was used for; the rest are item 12.
  - Dropped as defaults: `GO111MODULE`, `GOPATH`, `GOMODCACHE`, `KUBECONFIG`, `XDG_CONFIG_HOME`. Dropped as not installed: Android SDK, `/opt/nvim`, the secrets file.
  - `NOTES_CLI_*` moves to item 12, `GOTESTS_TEMPLATE` to item 44, how Go is installed to item 46.
- [x] 12. CLI tools: thefuck, lazygit, ydiff, colordiff, glow, notes-cli, k9s/kubectl/helm
  - tig replaces lazygit; its simpler interface is preferred.
  - New: ripgrep, fd, bat, jq and tldr. Fedora 45 retired tealdeer, so tldr is Fedora's `tldr` package, the official client. fzf's Ctrl+T and Alt+C list paths with fd, so `.gitignore`d files drop out.
  - `diff` colours its own output, so colordiff is gone.
  - Dropped: thefuck (unmaintained, broke on Python 3.12), glow, notes-cli, k9s, kubectl, helm and their aliases. eza was considered and skipped.
- [x] 13. Terminal: alacritty with doom_one, or foot
  - foot replaces alacritty: Sway's default terminal, Wayland-native, minimal. Its server mode is set up with Sway (item 14 onwards).
  - Colours: foot's bundled onedark, the closest to doom_one, with a lighter bright black so autosuggestions are readable.
  - Font: Commit Mono 9.5, a pinned download by the bootstrap; fontconfig makes it the default monospace for every program. Picked after comparing Droid Sans Mono, JetBrains Mono, Cascadia Mono, Adwaita Mono, Geist Mono, IBM Plex Mono, Intel One Mono and Hack.
  - zsh reports the folder and prompt positions, so Ctrl+Shift+N opens a terminal in the same folder and Ctrl+Shift+Z/X jump between prompts.
- [x] 51. bash: set up `.bashrc` or keep Fedora's default
  - Fedora's default `.bashrc` and `.bash_profile`, untracked. bash is never the starting shell here, so it inherits PATH and `EDITOR` from zsh.
  - Lines that installers had appended (LM Studio, Go, go-task completion) were removed; they doubled PATH entries.
  - A shared POSIX `~/.profile` waits until a machine starts in bash (item 49).

## Phase 2: Sway core

- [x] 14. Base config: upstream or Fedora stock config, included or copied; start from vanilla
  - `~/.config/sway/config` starts as a copy of Fedora's `/etc/sway/config`, which is Sway's upstream default; later items change it one at a time. Including the stock file was rejected: its bar cannot be removed and every change would be an override.
  - It keeps the stock `include /etc/sway/config.d/*`, which loads Fedora's sway-systemd session setup.
  - foot runs as a server: foot's own socket unit is wanted by `sway-session.target`, so it starts in Sway but not in Plasma, and `$term` is `footclient`.
  - The Fedora Sway Spin's `sway-config-fedora` was skipped: a finished desktop rather than vanilla.
- [x] 15. Keyboard: repeat rate, altgr-intl
  - One `input type:keyboard` block sets every keyboard to `us` with `altgr-intl`; Sway ignores the system layout from `localectl`.
  - Repeat is back to i3's 200 ms delay and 55 per second, instead of Sway's 600/25.
  - Plasma is left alone: it already takes the layout from the system.
- [x] 16. Mouse and focus: `mouse_warping`, floating modifier
  - Mice use the `flat` acceleration profile instead of libinput's `adaptive`. Games get raw motion on Wayland either way.
  - The stock config's `floating_modifier $mod normal` matches i3's; focus follows the mouse, as before.
  - `mouse_warping none` is dropped: Sway's default only moves the cursor when focus changes output, and there is one output. Add it back if a second screen arrives (item 49).
- [x] 17. Monitor: 240 Hz, VRR, `DP-2` disabled
  - The monitor's EDID prefers 60 Hz, so Sway picked that; the config now sets 5120x1440 at 240 Hz. The output is matched by make and model, not by port.
  - Adaptive sync is off: Sway can't limit it to fullscreen games, and on the desktop the OLED flickers. At 240 Hz a missed frame waits at most 4.2 ms, so games lose little; item 47 can revisit it.
  - `DP-2` is left out: Sway only sees `DP-3`.
- [x] 18. Wallpaper
  - wpaperd shows a random image from `~/Pictures/Wallpapers` every 15 minutes, with a short fade. The folder is not tracked: the repo is public and the images are other people's work.
  - Images are shown whole on black (`fit`): 32:9 fills the screen, 16:9 sits in the middle. Black backgrounds blend into the OLED's black.
  - swaybg was rejected for rotation: Sway kills the old swaybg before the new one draws, so every change would flash.
  - wpaperd 1.3.0 is built by the bootstrap from its git tag: Fedora doesn't package it and crates.io stops at 1.0.1. A user unit wanted by `sway-session.target` starts it, so it runs in Sway but not in Plasma.
  - Fading image edges into the black was tried and dropped: a fixed fade smudges, and a good one is hand work per image.
  - HDR wallpapers have to wait: neither swaybg nor wpaperd uses Wayland's colour management (item 47).
- [x] 19. Window keys: hjkl, splits, layouts, parent/child
  - Sway's stock keys stay as they are. They match i3's old ones, except that `$mod+b` splits horizontally (was `$mod+g`) and focus child has no key (was `$mod+p`).
  - Autotiling helpers (autotiling, persway) and the swayr window switcher were skipped: none is packaged in Fedora, and the autotilers replace manual splits rather than add to them.
- [x] 20. Workspaces: 1–10 plus z/x/c, output assignment, moving workspaces between outputs
  - Sway's stock workspaces 1–10 stay as they are.
  - Dropped: z/x/c, pinning workspaces to outputs, and `$mod+Shift+n/m` to move a workspace to another output. They served the old three-screen setup; with one output they do nothing. Item 49 can bring them back.
  - `workspace_auto_back_and_forth` was considered and skipped.
- [x] 21. Resize mode
  - Sway's stock resize mode on `$mod+r` stays, and `$mod+r` leaves it again, as in i3.
  - Steps are 5 with no unit: tiled windows change by 5 percent, floating ones by 5 px, like i3's old `5 px or 5 ppt`. Sway's stock 10 px is 0.2% of the 5120 px screen.
  - New: `$mod+Ctrl+hjkl` resizes without the mode. Multi-monitor setups often put moving workspaces between outputs there; item 49 can move resizing if a second screen arrives.
  - Preset widths for the ultrawide (a third, a half) were considered and skipped.
- [x] 22. Session keys: reload, exit, lock, power menu
  - `$mod+Shift+Escape` locks with `loginctl lock-session`, so swayidle runs the same swaylock as when idle.
  - `$mod+Shift+e` opens a session mode, replacing the exit prompt: `l` lock, `e` exit, `s` suspend, `r` reboot, `p` power off. The hidden bar shows the mode's name, so the menu needs no extra program.
  - A selectable list in wmenu was the main alternative; it needs a script. wlogout was rejected: no commits since May 2024.
  - Reload stays on Sway's `$mod+Shift+c`. Hibernate is dropped: there is no disk swap to hibernate to.
  - The power button still powers off at once. It's the only way to shut down from the login screen, which has no button for it.
  - A power button in the bar is for item 36.
- [x] 23. Window rules: floating Yad/origin.exe, PanGPUI at the mouse
  - No rules. Yad (the i3 bar's calendar popup), Origin and PanGPUI aren't installed; a calendar is for item 36, and PanGPUI for item 49 if another machine needs it.
  - Sway already floats windows that belong to another window or have a fixed size, so most dialogs need no rule. Steam's friends list is fine as it is.
  - Rules are added when a window misbehaves. Others float pavucontrol and picture-in-picture video.
- [x] 24. Window look: title bars, inactive-window dimming and fading
  - No title bars: `default_border pixel 2`, so each window has a 2 px border that shows focus. A title bar is a static strip, a burn-in risk on the OLED, like the bar at item 35. Tabbed and stacked layouts still show titles.
  - `hide_edge_borders smart` removes the border from a window that is alone on its workspace.
  - No dimming or fading. picom did both under i3, but it can't run on Wayland, and Sway has no effects. SwayFX, a Sway fork in the official `swayfx/swayfx` COPR, has dimming and animations; it was skipped to stay on upstream Sway. Sway's contrib script only makes inactive windows transparent and isn't packaged.

## Phase 3: session plumbing

- [x] 54. Login screen: SDDM, or greetd with gtkgreet
  - greetd with gtkgreet replaces SDDM. SDDM starts the session before its login screen lets go of the GPU, so Sway ran on the iGPU with no monitor: a black screen after a fresh boot. greetd waits for the login screen to exit.
  - The login screen is Fedora's gtkgreet setup in Sway, plus the keyboard layout and `DP-2` off. ReGreet was rejected: only personal COPRs package it. cage was rejected: no control over outputs or keyboard.
  - Config is kept in `~/.config/yadm/system/` and installed by the bootstrap; SDDM stays installed as the way back.
  - Sessions start through `zsh -lc`, as SDDM did; greetd's own `sh` would skip `.zshenv`.
  - greetd marks the session as a tty, so the KDE wallet's login unlock needs `force_run`, in a copy of Fedora's PAM file.
- [x] 25. Lock and idle: screen off, lock, apps keeping the screen awake
  - The screen goes off after 10 minutes idle and locks 10 seconds later; touching the mouse or a key in between brings it back without a password, as GNOME and Plasma do. It also locks before suspend and on `loginctl lock-session`. The i3 setup locked after X's 10-minute screensaver too.
  - swayidle and swaylock, both stock. swaylock is black (`-c 000000`); its default light grey is the worst colour for the OLED. swayidle runs as a user unit wanted by `sway-session.target`, with its events in `~/.config/swayidle/config`.
  - A gamepad doesn't count as activity: games read it directly, so Sway never sees it. Games keep the screen on by asking instead, over D-Bus on `org.freedesktop.ScreenSaver`, which Plasma answers and Sway doesn't. Victoria 3 and Steam's overlay (SDL) call `SimulateUserActivity` every 30 seconds while the game runs; Chromium and VLC call `Inhibit`.
  - `~/.local/bin/screensaver-bridge` answers both with logind idle inhibitors, which swayidle obeys: an Inhibit holds one until UnInhibit, pings hold one until they stop for 65 seconds, and either ends when the caller leaves the bus. It's our own Python (Gio), since the existing bridges are archived (wscreensaver-bridge) or unmaintained and unpackaged (inhibit-bridge), and hypridle, which has it built in, isn't in Fedora. Python over Go: no build step or downloaded modules.
  - A running game keeps the screen on and unlocked, even when it's paused and nobody is there, as in Plasma.
  - swayidle drops its timers while a logind inhibitor exists without running their resume commands, so an inhibitor arriving while the screen is off would leave it off; the bridge turns the screen on first.
  - `inhibit_idle fullscreen` for all windows was dropped: it also kept a fullscreen terminal on forever, unlocked. Firefox and mpv inhibit over Wayland on their own. Flatpaks that ask through the portal still get nothing: Fedora's GTK portal backend only claims to inhibit.
  - A dim before the screen goes off was looked at: chayang is barely maintained and can flash the desktop when it ends, DDC brightness is slow and can fail while the monitor wakes, and swaylock-effects isn't in Fedora. A warning notification is for item 26.
- [x] 26. Notifications daemon
  - SwayNotificationCenter (swaync) shows them: pop-ups, plus a panel with the ones you missed, do-not-disturb and grouping by app. mako was the minimal choice; swaync was picked for the panel.
  - Until now notifications in Sway were lost: D-Bus started Plasma's notifier, which waited a minute for Plasma and gave up.
  - Fedora's unit is wanted by `sway-session.target`, not `graphical-session.target`, so it doesn't fight Plasma's notifications.
  - Pop-ups are on the `top` layer instead of swaync's `overlay`, so they don't cover fullscreen games; the panel keeps them. They close after 10 s (5 s for low urgency), so nothing sits on the OLED; critical ones stay.
  - No key opens the panel yet: item 36 can put a button in the bar, which shows while Alt is held.
  - Item 25's warning: 10 seconds before the screen goes off, swayidle sends "Screen off in 10 s", and activity closes it.
  - Stock widgets and look; the media widget is for item 39, colours for items 42 and 55.
- [x] 27. Polkit agent
  - KDE's agent, polkit-kde, asks for the password when an app needs root rights, such as GParted or a system-wide flatpak. Before, Sway had none, so those apps failed silently; i3 had none either.
  - Fedora's unit, `plasma-polkit-agent.service`, is wanted by `sway-session.target`; Plasma starts it on its own. It's already installed, and its dialog floats in the middle of the screen with no window rule.
  - lxqt-policykit, which the Fedora Sway Spin uses, was the alternative. If item 48 removes plasma-workspace, which pulls in polkit-kde, switch to it. polkit-gnome isn't packaged in Fedora any more.
- [x] 28. Screen sharing: portals, the Teams cursor hack
  - Works with no config of our own. Fedora's `sway-portals.conf` sends screen sharing to xdg-desktop-portal-wlr, and its default picker, slurp, asks you to click the screen to share. Tested with a WebRTC page in Firefox.
  - Settled later: slurp can only pick a whole monitor, so wlr-chooser replaced it at item 37 to share single windows too.
  - The Teams cursor hack is dropped: it isn't needed any more, and `find-cursor` is X11 only.
- [x] 29. Network applet
  - None on this machine: one wired connection, no Wi-Fi and no VPN, and NetworkManager connects it on its own. `nmcli` handles the rare change; `nmtui` can be installed when a menu is wanted.
  - Network status in the bar is for item 36. A machine with Wi-Fi or a VPN gets `nm-applet --indicator` in the bar's tray (item 49).
- [x] 30. Bluetooth
  - blueman, from Fedora: a window to pair and connect devices, and an applet in the bar's tray that answers pairing requests and switches audio profiles. Overskride looks nicer (GTK4) but isn't packaged, has one maintainer and has no background part. blueman's last release is from July 2025, but its maintainers still merge fixes.
  - Fedora's `blueman-applet.service` is wanted by `sway-session.target`. Its autostart file had no rule to keep it out of Plasma, which has bluedevil, so `~/.config/autostart/blueman.desktop` hides it; Sway doesn't run autostart files (item 34).
  - Opening Dolphin in Sway starts Plasma's kded6, which loads bluedevil, so two pairing agents can run. Pairing still works; whichever dialog shows up. kded6 in Sway is for items 43 and 48.
- [x] 31. Night light
  - wlsunset, from Fedora, replaces redshift-gtk. Fixed times rather than the sun's: warming starts at 22:00 and reaches 4000 K at 22:30, and the screen is neutral again at 07:00. In Swedish winter the sun sets around 15–16.
  - sunsetr was compared: more GitHub stars, presets and smooth fades, but no Fedora package and a Rust build to keep. wlsunset is packaged in about 80 repositories.
  - `$mod+n` starts or stops its user unit, and the unit sends a notification either way. Stopped, wlsunset lets go of the screen's colours, which HDR will need (item 47). Running at 6500 K it still holds them, so off means stopped.
  - `~/.local/bin/nightlight-gamewatch` stops it while a fullscreen window that Steam started has focus, and starts it again afterwards if it had stopped it. Steam starts every game, native or Proton, under its `reaper SteamLaunch` process.
  - The night light's state in the bar is for item 36; a tray icon of our own was rejected.
  - Settled later: a panel from the bar (item 36) can also warm the screen now, outside the schedule. wlsunset has no tray icon or menu, and gammastep's tray icon only turns its schedule on and off, so neither would have done it.
- [x] 32. Clipboard
  - cliphist, from Fedora, keeps a history of what was copied, text and images; `$mod+c` lists it in fuzzel (item 37), and the pick is copied again. i3 had no clipboard manager; Plasma has Klipper.
  - Its user unit runs `wl-paste --watch cliphist store`, wanted by `sway-session.target`, and empties the history at each login.
  - Settled later: one watcher for text and one for images. A single watcher stored a browser's image copy as the HTML it also offers, an `<img>` tag, and never the image.
  - Copies marked as secret aren't stored: Firefox (so Zen) marks its saved passwords and everything copied in private windows. Password managers in a web extension can't mark theirs, hence the wipe.
  - A copy still disappears from Ctrl+V when its app closes; pick it from the history instead. wl-clip-persist, the usual fix, was skipped: not packaged, and its README warns about Inkscape and GTK text selection.
  - clipman (text only, its persistence breaks images and rich text) and CopyQ (full GUI, no global keys on Wayland) were the alternatives.
  - Middle-click paste is Sway's own and isn't recorded. nvim's clipboard and the leftover xclip/xsel are for item 44.
- [x] 33. Keyring: gnome-keyring or kwallet; VS Code and Signal logins
  - kwallet stays, with ksecretd answering the Secret Service. Logging in through greetd unlocks it without Plasma (item 54), but only once the session takes over: PAM starts ksecretd with the login password, and it waits until `pam_kwallet_init` connects. Plasma runs that; Sway didn't, so VS Code got a password prompt, and nothing answered the Secret Service until an app asked for KWallet by name.
  - `~/.local/bin/sway-autostart` runs `pam_kwallet_init` once the graphical session is up, since ksecretd asks the portal for the dark theme as it starts. It then waits for the Secret Service before starting the autostart entries (item 34): kDrive reads its login as it starts, and nothing starts the Secret Service on demand, so kDrive said it was logged out.
  - A D-Bus activation file for `org.freedesktop.secrets` was rejected: an app could then start a ksecretd without the login password, which asks for it.
  - VS Code's `argv.json` sets `password-store` to `kwallet6`. In Sway it can't detect KWallet, so it would use another store and lose its logins.
  - Signal keeps its database key unencrypted, the Flathub default. Its encrypted stores have an open bug where it can't decrypt its database (#7439), and on a one-person desktop with the wallet open at login, encryption adds little.
  - oo7 was tried and rolled back. Fedora 45 made it the default for GNOME only; KDE still uses kwallet. Its migration worked, but KDE's own apps (kwalletd6) then created a second wallet that shared the migrated one's file. Revisit at item 48.
  - gnome-keyring was skipped: no reason to move the wallet.
- [x] 34. Autostart
  - Sway runs the XDG autostart entries, as Plasma does: once the bar's tray is up, `~/.local/bin/sway-autostart` starts `sway-xdg-autostart.target`, which pulls in the units systemd generates from the entries. That's what sway-systemd's own snippet does (Fedora ships it but leaves it out); the script also waits for KWallet first (item 33).
  - One list for both sessions, and apps' own "start at login" settings work in Sway. A package that adds an entry starts in Sway too; `systemctl --user list-units 'app-*@autostart.service'` shows what runs.
  - kDrive and qBittorrent are tracked. abrt-applet (crashes), seapplet (SELinux denials) and geoclue's agent (location access for apps, Fedora's default outside GNOME) run as in Plasma.
  - This PC has no Wi-Fi, so GeoClue could only guess from the IP address (25 km). `/etc/geolocation` gives it the PC's fixed position for its static source: owned by the `geoclue` user, mode 600, and not tracked, since it says where the PC is. Browsers still ask each site before sharing it.
  - Hidden in both sessions by `Hidden=true` files in `~/.config/autostart`: KDE Connect (no phone paired), xwaylandvideobridge (no X11 app shares the screen), kclockd and Plasma Mobile's spacebar (left over from the Plasma install). Removing their packages is for item 48.
  - The usual alternatives were `exec` lines in the Sway config (a second list, ignores the apps' settings, races the tray) and dex (no wait for the tray, not installed). uwsm does the same as sway-systemd but would replace it.

## Phase 4: bar, launcher, keys

- [x] 35. Bar behaviour: hidden until Alt; burn-in risk on the OLED
  - The bar is hidden and shows while Alt is held, as in i3, so nothing static sits on the OLED.
  - Decided early: wpaperd's first buffer is a 10x10 placeholder in the top-left corner, and it waits for a frame callback before drawing the wallpaper. A bar at the top covers the placeholder, so Sway sends no callbacks and the wallpaper stays black after login. A hidden bar avoids it; a wpaperd bug, to be reported there.
- [x] 36. Bar contents
  - Waybar, from Fedora, replaces swaybar; Sway still starts it and hides it until Alt. swaybar would have needed our own scripts for every click and popup, the i3blocks problem again.
  - Contents come from a survey of 17 current Waybar configs, not from the old i3blocks list. Left: workspaces, mode, scratchpad. Right: media, privacy (screen or microphone in use), failed systemd units, pending updates, network speed, volume, CPU, weather, night light, notifications, clock with seconds, tray. The new modules show only when there is something to see; the night light shows always, so it can be turned on again.
  - Clicks: CPU opens a hardware panel (graphs of the last 5 minutes, every thread, GPU power and temperatures, memory, disks); weather opens a MET Norway forecast; the clock opens a month calendar; the night light opens a panel to turn it off, follow the schedule or warm the screen now; notifications open swaync's panel; updates run `dnf upgrade` and `flatpak update` in a terminal.
  - The four panels are our own Python (GTK4 and gtk4-layer-shell, both already installed for swaync), sharing `~/.local/lib/waybar/popup.py`. They close on Escape, a click outside or another click on the bar.
  - The calendar starts weeks on Monday with ISO week numbers. Red days and the eves come from python3-holidays, checked against the Svenska dagar API for 2026–2028; clock changes from the system's time zone data. Name days and flag days were rejected. Computing the holidays in our own code was rejected: nobody maintains or checks it.
  - Settled later: red for red days and Sundays; orange for Midsommarafton, Julafton and Nyårsafton ("day off in practice"); yellow for the other eves and Klämdag ("depends on workplace"), since no law gives anyone those days off and agreements differ. The library names four of those days with the banks' "(från kl. 14.00)"; the calendar sets the library's own name template so they carry plain names. Clock changes are only named, in the tooltip and "Coming up". Google's, KDE's, Nager.Date's and Thunderbird's holiday data were compared: none separates the three eves from the others.
  - Settled later: the night light's "Night now" is wlsunset's own forced low temperature, reached with SIGUSR1. wlsunset can't be asked for its mode, so the panel and the icon (grey off, orange at night now) read it from the journal of the running wlsunset. Restarting wlsunset, by `$mod+n` or the game watcher, goes back to the schedule. Its first icon showed only while wlsunset ran, so a click to turn it off left nothing to turn it on again.
  - Weather comes from MET Norway (yr.no's forecast) rather than wttr.in, cached until its Expires header.
  - Waybar's stock stylesheet gives every module its own background colour; ours copies swaybar's look instead. Colours are for items 42 and 55.
  - Left out: window title, power menu (`$mod+Shift+e` does it), GameMode (no game uses it), an idle-inhibit button (apps already keep the screen awake, item 25), bluetooth (blueman's tray icon), keyboard layout.
- [x] 37. Launcher
  - fuzzel, from Fedora, replaces wmenu: `$mod+d` lists the installed apps with their icons, and the most used rise to the top. i3 ran `rofi -show run`, the commands on the PATH, which misses Flatpak apps.
  - rofi now supports Wayland itself (2.0, in Fedora) and has the most features, but was the old setup's tool rather than a choice; Walker, anyrun and tofi aren't packaged, and wofi is barely maintained. fuzzel is from foot's author and draws text the same way.
  - Stock layout: the middle of the screen, 30 characters wide, fuzzel's font size; 10 lines instead of 15, Breeze icons instead of Adwaita, and apps limited to other desktops (`OnlyShowIn`, `NotShowIn`) hidden, as Plasma's menu does. Without that, Plasma's System Settings shows next to "KDE System Settings", its twin for other desktops.
  - Its stock colours are light Solarized, a big bright box on the OLED; Sway's own dark colours stand in until items 42 and 55.
  - The clipboard menu (`$mod+c`, item 32) uses fuzzel too, 100 characters wide, where cliphist cuts its previews; the HTML a browser's image copy also offers is left out of the list. Thumbnails of copied images were tried and rejected: fuzzel draws them one text line tall.
  - Screen sharing picks its source in wlr-chooser instead of slurp (item 28): live previews of the monitor and of every window, on any workspace. A fuzzel list worked, but every terminal was just "foot". Not packaged, so the bootstrap builds it with cargo from crates.io, version pinned; one maintainer, first released in June 2026.
  - wlr-chooser draws no text unless a font is set: it relies on egui's built-in fonts, which egui 0.38 no longer includes by default, or on a CJK font, which isn't installed. `~/.config/wlr-utils/config.toml` sets `sans-serif`.
  - A shared window shows no mouse pointer; a shared monitor does. The portal asks for it, but wlroots 0.20 draws it only into monitor captures. Share the monitor when the pointer matters.
- [x] 38. Volume keys
  - The volume keys run our own `~/.local/bin/volume`. It changes the volume with `wpctl` (PipeWire's own tool) in 5% steps, stops at 100% as Plasma and the bar's volume do, and unmutes on any change, as Plasma does. It acts on whatever speaker and microphone are the default when the key is pressed.
  - Each press shows a swaync pop-up for a second, since the bar is hidden: the volume with a bar, or "Muted", and the device's name. Each pop-up replaces the last one and stays out of the notification history. Mic mute shows one too.
  - Sway's stock bindings ran `pactl`, which has no cap, doesn't unmute, and shows nothing while the bar is hidden.
  - Rejected: SwayOSD (not in Fedora; its COPRs list builds only up to Fedora 43), avizo (not in Fedora), wob (no icon or "muted" label, and it needs a pipe and a service of its own).
  - No click on each change: event sounds stay muted, as they were in Plasma (WirePlumber's saved "Notification" volume).
- [x] 39. Media keys
  - The keys control players with `playerctl`, as in i3 and Sway's stock config, and work on the lock screen too. They act on the player used last: the bar's media module starts `playerctld`, which keeps track of it.
  - They run our own `~/.local/bin/media`, which then shows a swaync pop-up for two seconds, since the bar is hidden: playing, paused or stopped, the title, and the artist and player. Like the volume pop-up (item 38), each replaces the last and stays out of the history. Album art was skipped: Spotify gives it as a web address, and the pop-up takes only a local file.
  - mpv, the default player for audio and video, needs `mpv-mpris` before the keys and the bar can reach it. Next and Previous move through mpv's playlist, so a single file has nowhere to go; making the folder a playlist (`autocreate-playlist`) was turned down.
  - swaync's panel shows the media widget (item 26): album art, title and buttons for each player. `playerctld` is hidden from it, since it stands in for the player used last and showed that player twice.
  - SwayOSD, the usual on-screen display, isn't packaged in Fedora. A key to switch between players (`playerctld shift`) wasn't needed.
- [x] 41. Screenshots
  - grimshot, from Fedora (sway-contrib, released with Sway), runs grim and slurp. i3 used maim; Sway's stock key ran grim alone, which saved the whole screen into `~/Pictures`.
  - Keys as in Plasma: `$mod+Print` the active window, `$mod+Shift+Print` an area you drag, `Shift+Print` the whole screen. Plain `Print` stands in for Spectacle's window: click a window or drag an area.
  - Each shot is saved to `~/Pictures/Screenshots`, which Spectacle uses too, and copied to the clipboard. The name is grimshot's date and time without nanoseconds or colons, `2026-12-21_00-53-42.png`, so Windows can take it. No pointer and no sound.
  - grimshot's notification shows a thumbnail with buttons to open the file or the folder. It closes after 3 s, fixed in grimshot; a script of our own for 10 s was dropped, since it stays in swaync's panel.
  - Spectacle doesn't work in Sway: both capturing and its editor fail. No annotation editor for now; Satty, today's favourite on wlroots, isn't packaged (a cargo build), and Fedora's swappy is 1.5.1 from 2022, though upstream reached 1.8.0 in August 2025.
  - HDR screenshots are for item 47.

## Phase 5: apps and look

- [x] 42. GTK/Qt theme, dark mode, cursor
  - Every app is dark, with one setting for each toolkit and nothing tied to Plasma, so Plasma and Dolphin can go later without redoing this. i3 used a GTK theme picked in lxappearance and never tracked; Qt and the cursor had none.
  - GTK4 follows `color-scheme` (prefer dark). GTK3 uses adw-gtk3, from Fedora, which copies GTK4's look; most current Wayland setups use it. Before, GTK3 apps were white: GNOME's settings named Flat-Remix, a theme only installed as a flatpak.
  - Qt follows dark mode through the portal (`QT_QPA_PLATFORMTHEME=xdgdesktopportal` in `.zshenv`); Dolphin looks almost as in Plasma, plain Qt apps such as qBittorrent get Qt's own style. Before, Qt apps were white in Sway. Plasma sets its own theme back in `~/.config/plasma-workspace/env`. KDE's theme (`kde`) needs Plasma's integration package; qt6ct, the common choice in other setups, is the fallback if a Qt app looks too plain.
  - The Sway config sets these GNOME settings at each start and reload, since dconf is no file to track. Icons are Breeze for dark backgrounds (`breeze-dark`): plain Breeze draws some icons dark grey. The cursor is Adwaita at 24, Sway's own default, now set for GTK and XWayland too; before, GTK showed Breeze's.
  - Opening Dolphin starts Plasma's kded6, whose GTK module writes Plasma's cursor and icons back; it is off in `~/.config/kded5rc` (kded6 still reads that name). GTK apps in Plasma now look as in Sway.
  - Colours for the bar, launcher and window borders are left to item 55.
- [x] 43. File manager
  - Dolphin stays, on `$mod+Shift+f`. It has split view, a terminal panel and the `media` network share, and it stays when plasma-workspace is removed (dnf dry run). i3 used Thunar, without a key.
  - Thunar, the Fedora Sway Spin's choice, was the alternative: lighter, but it needs extra packages for shares and archives. Nautilus pulls in GNOME libraries; yazi, the popular terminal one, isn't in Fedora.
  - Dolphin still starts Plasma's kded6 at times; its other modules are left to item 48, since turning them off would affect Plasma too.
  - KDE apps use foot as their terminal, set in `kdeglobals` by the bootstrap because Plasma keeps its own state in that file. GTK apps get foot through xdg-terminal-exec. Before, both would pick Konsole.
  - "Open Terminal Here" is in Dolphin's first right-click menu, from our own service menu. Dolphin's own entry stays under Actions: with four entries or fewer there, KDE drops the submenu and lists them all in the main menu.
  - `~/.config/mimeapps.list` is tracked: folders open in Dolphin, plain text in Neovim (LibreOffice Writer before). Apps write to it too, so it can show up as changed.
- [x] 44. Neovim
  - Neovim is the main editor for coding; VS Code is only for AI agents, out of habit. Rebuilt from the work laptop's config (February 2026), the newest one; the old one here failed to start on Neovim 0.13.
  - Plugins come from `vim.pack`, built in, pinned in `nvim-pack-lock.json`; it replaces lazy.nvim. Mason installs gopls, golangci-lint, rust-analyzer, basedpyright, ruff, lua_ls, delve and debugpy, so the work laptop can get the same versions.
  - Kept: Telescope, neo-tree, aerial, lualine, gitsigns, which-key, ultimate-autopair, nvim-dap with dap-ui, dap-go and dap-python, neotest with neotest-golang and neotest-python, catppuccin-mocha, markview for Markdown.
  - blink.cmp replaces nvim-cmp, its sources and LuaSnip; the Go snippets are VS Code JSON. Enter accepts only an item you moved to, Ctrl+E closes the menu, Tab jumps between snippet fields.
  - nvim-treesitter moves to its rewrite, which brings back the text objects and `]m` motions; growing a selection is Neovim's own `an`/`in`.
  - Replaced by Neovim or gopls: Comment.nvim (`gcc`), vim-illuminate (the language server highlights the word under the cursor), gotests (gopls's "Add test"), neodev (lazydev). `GOTESTS_TEMPLATE` from item 11 goes with gotests.
  - Options as before, except: no `smartindent`, `updatetime` 250, the default undo folder, wrap on for Markdown, diagnostic text at line ends turned back on. Go files get tabs from Neovim's own ftplugin.
  - Keys as before, minus the AI keys; the LSP keys stay (item 57). AI is left out for now (item 58). The debugger covers Go and Python; Rust later.
- [x] 45. VS Code settings and keybindings
  - VS Code is only for AI agents; code is written by hand in Neovim (item 44). The settings left are about Claude, autosave, windows and a little looks. Old Python linting, a virtual environment that no longer exists, LM Studio's chat models and values equal to the defaults are gone.
  - `git.autorefresh` is on again, so Source Control follows the files agents change.
  - The keybindings let Ctrl+K, Ctrl+U and Ctrl+E reach zsh in the terminal; Shift+Enter adds a new line.
  - Go and the C++ pack are uninstalled. Python and Rust stay, since Claude can read the errors they report. The bootstrap installs only Claude and Codex, with VS Code from Microsoft's repo.
  - `chatLanguageModels.json` is not tracked: it has a field for an API key.
- [ ] 59. Default applications: which app opens which kind of file or link
  - Item 43 set only folders (Dolphin) and plain text (Neovim) in `~/.config/mimeapps.list`; the rest of that file is what apps and Plasma left there.
  - To decide: PDF, images, video, Markdown (Okular today), JSON and XML (Kate today), archives, office files, web links.
- [x] 46. Dev runtimes: Python, docker/podman, AppImages
  - Go and uv come from Fedora instead of hand-made installs, which had missed months of updates, for Go also security fixes. Fedora's defaults stay: Go doesn't download newer toolchains by itself (`GOTOOLCHAIN=auto go build` does it once), and uv prefers the system Python (`uv python install 3.13` gets another).
  - uv covers what pyenv, pipx, Poetry and the old shared `~/venv` did.
  - Node and the Rust tools stay Fedora's packages. mise, which many use for versions per project, isn't needed: uv does it for Python, and no project here needs several Go or Node versions.
  - Docker, from Fedora (`moby-engine`), out of habit; Podman and toolbox are removed. It works without sudo through the `docker` group, which amounts to root access, and starts with the first `docker` command, not at boot.
  - `/var/lib/docker` and `/var/lib/containerd` are subvolumes, so snapshots skip them.
  - Unlike on Ubuntu, SELinux blocks mounted folders unless the mount ends in `:z`, as in `-v ./data:/data:z`. It relabels the folder, so only for project folders.
  - The `d` alias for docker is dropped.
  - AppImages: no manager. Gear Lever only announces updates, and can't follow kDrive's download links, which contain the version. The bootstrap downloads kDrive; run `bootstrap.d/kdrive` again when kDrive asks for an update. Version 4, in beta, updates itself.
  - kDrive's tray window opens under the pointer, set in the Sway config: it closes when it loses focus, which happened on the way to the middle of the screen.
- [x] 52. The `nvim` branch compared with `master`'s config
  - An older version of the same config (last change February 2024); nothing in it is missing from item 44.
- [x] 53. Things the old repo never tracked: go-task, LM Studio, Claude Code settings, flatpaks, a survey of `~/.config`
  - Claude Code settings: `~/.claude/settings.json` is tracked whole. It holds no secrets, and Claude Code rewrites it only when a setting changes. Its hooks mark the VS Code window urgent when Claude waits for an answer or a permission. `~/.claude.json` (session state, rewritten every few minutes) and `~/.claude/.credentials.json` stay out.
  - Agent skills and rules: the links are tracked, so the repo records which ones are on; the bootstrap clones the two repos they point into. The rules for Claude and Copilot had never loaded, since their links pointed to a folder that doesn't exist. OpenSpec's skills stay out; its own installer manages them.
  - go-task: Fedora's package instead of Cloudsmith's repo, which broke in the upgrade to Fedora 45. Fedora calls the program `go-task` and ships no completion, so `~/.local/bin/task` links to it and `.zshrc` loads the completion.
  - LM Studio is removed: no models were downloaded and it was last used in June.
  - Flatpaks: the bootstrap installs Spotify and Signal. Spotify's access to `/media/stuff/spotify` is tracked. Jellyfin and ProtonUp-Qt stay on this PC only; Zen, Flatseal and two unused GTK themes are uninstalled.
  - snapd is removed; it had no apps.
  - Firefox, mpv, gh, GIMP and LibreOffice were installed by hand; now the bootstrap installs them.
  - `~/.config`: of about 125 entries, mostly written by apps, only mpv's keys were worth adding (← 10 seconds back, → 30 forward).

## Phase 6: gaming (after Fedora 45)

- [ ] 47. HDR, VRR, Steam and gamescope in Sway
- [ ] 48. Retiring Plasma

## Phase 7: later

- [ ] 58. AI in Neovim or another terminal UI, to replace VS Code for agent work
  - Left out of item 44. The work laptop's config had copilot.vim, CopilotChat and CodeCompanion (OpenAI), with mini.diff for their diffs.
- [ ] 57. Neovim's LSP keys: the old ones or Neovim's defaults
  - Item 44 keeps the old keys: `gd`, `gD`, `gi`, `go`, `gr`, `gs`, `gl` and `<leader>l…`.
  - The defaults: `grn` rename, `grr` references, `gri` implementation, `grt` type definition, `gra` code action, `gO` symbols, Ctrl+S in insert mode for the signature.
  - To weigh: `gi`, `go` and `gs` hide Vim commands, and `gr` is the start of most of the defaults.
- [ ] 55. Colours from the wallpaper: wallust or matugen; decided last, after the rest of the list
- [ ] 49. Other machines: yadm alternates, the old laptop and workstation branches
- [ ] 40. Brightness keys (laptop only): to finish on the laptop, with item 49
  - Decided: own `~/.local/bin/brightness`, like `volume`: brightnessctl, 5% steps on its exponential curve (`-e4`), floor at raw 1 (`-n1`), the dimmest level above off, as Plasma's powerdevil does (some panels turn off at 0). A swaync pop-up shows brightnessctl's own percentage, which follows the curve.
  - Keyboard backlight keys too; the step depends on how many levels the keyboard has (`brightnessctl -l`).
  - Fedora's brightnessctl uses logind, so it needs no `video` group or udev rules. Not installed here; this PC has no backlight.
  - The snippet goes in through a yadm alternate (`##class.laptop`), so this PC never gets it.
  - Left out: DDC/CI brightness for external monitors, which Plasma's powerdevil does through ddcutil.
- [ ] 50. Cleanup: delete the old clone, the old GitHub branches and `draft-2026-10`; move "To try" somewhere that outlives this file

## To try

Programs to test some day; none is installed yet.

- btop: a nicer top
- dust: a nicer du, as a tree
- duf: a nicer df
- atuin: shell history in a database, with optional sync between machines
