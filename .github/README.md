README
======

These are my dotfiles, managed with [yadm](https://yadm.io).
Instructions below are mostly for myself, but the project is public so that anyone can use it as a reference. Do so at your own risk.

> Work in progress: the setup is being rebuilt for Sway, one item at a time, see [CHECKLIST.md](CHECKLIST.md).
> It runs on Fedora. Support for Ubuntu 26.04 is new: the bootstrap works on a real laptop, but the brightness controls don't yet.
> The old Ubuntu and i3 setup lives on the `master` branch.

## Install

### Fedora

Start from Fedora KDE Plasma Desktop. The setup uses parts of Plasma (KWallet, the polkit agent, Dolphin, Breeze icons), and Plasma stays as a fallback session; the bootstrap adds Sway.

yadm is not packaged for Fedora, so download a pinned release into `~/.local/bin`:

```
mkdir -p ~/.local/bin
curl -fLo ~/.local/bin/yadm https://github.com/yadm-dev/yadm/raw/3.5.0/yadm
chmod +x ~/.local/bin/yadm
```

To upgrade, run the same commands with a newer version number.

### Ubuntu 26.04

Start from the standard Ubuntu Desktop. Its login screen and GNOME stay, GNOME as a fallback session; the bootstrap adds Sway next to it. Install yadm:

```
sudo apt install yadm
```

### On both

Clone into the home directory. yadm will not overwrite existing files, it reports the conflicts instead.

```
yadm clone --no-bootstrap -b main https://github.com/simonfontana/dotfiles.git
```

Tell yadm what kind of machine this is, `desktop` or `laptop`, and let it link the files for that kind (see below):

```
yadm config local.class laptop
yadm alt
```

On a personal computer, as opposed to one for work, also add the class `personal`, which brings Steam, kDrive, qBittorrent, Signal, the AI extensions for VS Code, and the personal email for git. Steam and qBittorrent are only set up on Fedora. A machine can have several classes:

```
yadm config --add local.class personal
yadm alt
```

Then run the bootstrap. It installs the packages the dotfiles need, and can be run again at any time:

```
yadm bootstrap
```

What needs you comes early, marked with a yellow `YADM BOOTSTRAP NEEDS YOU`: the email for git commits unless the computer is personal, the mail accounts, on a Fedora laptop with a fingerprint reader a finger, and the sudo password when a step first needs it. Steps that are already done are skipped. When it says that the rest runs by itself, you can leave the computer after typing the sudo password if it asks for it; keep a laptop's lid open and its charger in.

Then log out and start Sway:

- Fedora: pick Sway on the login screen.
- Ubuntu: choose your user, then pick "Sway (dotfiles)" with the cogwheel. The plain "Sway" entry is Ubuntu's own and lacks the environment that the dotfiles set up.

A Fedora laptop logs in by itself from the next boot, so only do this with an encrypted disk. Without a login password nothing unlocks KWallet, so give `kdewallet` an empty password in KWalletManager. To unlock the screen with a finger, press Enter on the lock screen and then touch the reader.

Each script in `~/.config/yadm/bootstrap.d/` runs in name order, so a number prefix sets the order. Scripts that need you start with `0`, so that they run first; they use `prompt_banner` from `~/.config/yadm/bootstrap-prompt.sh`. Scripts that only apply to one distro have a `##distro.<name>` suffix, and yadm links the matching one into place.

On Ubuntu, `12-upstream-releases` installs what Ubuntu lacks or has too old a version of, such as Neovim. `apt upgrade` doesn't update those: change the version in the script and run the bootstrap again.

## Machine specific settings

Everything is shared unless it would be wrong on another machine. Those files carry a yadm condition in their name, and `yadm alt` links the matching one into place, or none:

- `##class.desktop` or `##class.laptop`: only on machines of that class. The Sway config reads `~/.config/sway/config.d/*.conf`, so settings for one class go there, in a file such as `laptop.conf##class.laptop`.
- `##class.personal`: only on personal computers, desktop or laptop. A machine has this class in addition to `desktop` or `laptop`.
- In a folder where programs load every file whatever its name, such as `~/.config/autostart`, the `##` file itself would be loaded on every machine. Keep it in the same path under `~/.config/yadm/alt/` instead, and yadm links it from there.
- `##template`: a file that yadm fills in, with `{% if yadm.class == "desktop" %}` around the lines for one class, or `{% if yadm.distro == "ubuntu" %}` for one distro. Edit the template, not the file made from it.
- `##distro.fedora` or `##distro.ubuntu`: only on that distro.

`~/.config/git/config.local` is read if it exists but is not tracked. Use it for anything that differs per machine. The email for commits comes from `config.email##class.personal` on a personal computer. Elsewhere the bootstrap asks for one and saves it in `config.local`; git refuses to commit without it. To change it later:

```
git config --file ~/.config/git/config.local user.email <email>
```

`~/.config/mail-pick/accounts` holds the mail accounts in the menu that opens for mail links. The bootstrap asks for them if the file is missing.

## Location

A desktop without Wi-Fi can only be placed from its IP address, often tens of kilometres off. GeoClue, which answers apps that ask for the location (browsers ask before sharing it with a site), can read a fixed position from `/etc/geolocation` instead. The file says where the machine is, so it is not tracked and is set up by hand. Skip it on a laptop, which moves around. Replace the coordinates; the last value is how close, in metres, the position is:

```
sudo sh -c 'umask 077; cat > /etc/geolocation && chown geoclue:geoclue /etc/geolocation' <<'EOF'
0.000000   # latitude
0.000000   # longitude
0          # altitude, metres
10         # accuracy radius, metres
EOF
sudo systemctl restart geoclue
```

The restart is needed if GeoClue was running: it tries to read the file before it belongs to `geoclue`, and doesn't try again until the file's contents change. Check with Firefox's console on any https page:

```
navigator.geolocation.getCurrentPosition(p => console.log(p.coords.accuracy, "m"))
```

## Snapshots

This needs btrfs, which Fedora uses by default and Ubuntu doesn't.

Snapper takes a snapshot of `/` and `/home` every hour, and keeps the newest 24, plus the first of each of the last 7 days, 4 weeks and 6 months. When less than 10% of the disk is free, it deletes monthly snapshots, oldest first, until enough is free or 2 are left. This is set up by hand, not by the bootstrap:

```
sudo dnf install snapper
sudo snapper -c root create-config /
sudo snapper -c home create-config /home
for config in root home; do
    sudo snapper -c $config set-config FREE_LIMIT=0.1 NUMBER_LIMIT=10 TIMELINE_LIMIT_HOURLY=24 \
        TIMELINE_LIMIT_DAILY=7 TIMELINE_LIMIT_WEEKLY=4 TIMELINE_LIMIT_MONTHLY=2-6 TIMELINE_LIMIT_YEARLY=0
done
sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer
```

Both timers are needed: the first takes snapshots, the second deletes old ones. Fedora enables neither, and with only the first, the disk fills up. `FREE_LIMIT` only applies to limits given as a range, such as `2-6`.

A snapshot leaves out any folder that is a separate btrfs subvolume; snapper has no exclude list. Game files and caches change all the time and can be downloaded again, so these folders are subvolumes:

- `~/.cache`
- `common`, `shadercache`, `downloading` and `temp` in `~/.local/share/Steam/steamapps/`, created by the bootstrap if they don't exist yet
- `~/.var/app/com.spotify.Client/cache`, created by the bootstrap if it doesn't exist yet
- `/var/lib/docker` and `/var/lib/containerd`, created by the bootstrap

Proton saves are in `steamapps/compatdata`, which stays in the snapshots.

To turn a folder into a subvolume, close the app that uses it, then:

```
mv dir dir.old
btrfs subvolume create dir
cp -a --reflink=always dir.old/. dir/
rm -rf dir.old
```

The copy shares the data with the original, so it is quick and takes no extra space.

Restoring all of `/home` from a snapshot (in Btrfs Assistant, for example) leaves these subvolumes behind, inside the old home that it renames to `home_backup_<date>`. Move them back with `mv`.
