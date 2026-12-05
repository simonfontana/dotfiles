README
======

These are my dotfiles, managed with [yadm](https://yadm.io).
Instructions below are mostly for myself, but the project is public so that anyone can use it as a reference. Do so at your own risk.

> Work in progress: the setup is being rebuilt for Fedora with Sway, one item at a time, see [CHECKLIST.md](CHECKLIST.md).
> The old Ubuntu and i3 setup lives on the `master` branch.

## Install

yadm is not packaged for Fedora, so download a pinned release into `~/.local/bin`:

```
mkdir -p ~/.local/bin
curl -fLo ~/.local/bin/yadm https://github.com/yadm-dev/yadm/raw/3.5.0/yadm
chmod +x ~/.local/bin/yadm
```

To upgrade, run the same commands with a newer version number.

Clone into the home directory. yadm will not overwrite existing files, it reports the conflicts instead.

```
yadm clone -b main https://github.com/simonfontana/dotfiles.git
```

yadm offers to run the bootstrap after cloning. It installs the packages the dotfiles need and can be run again at any time:

```
yadm bootstrap
```

Each script in `~/.config/yadm/bootstrap.d/` runs in name order, so a number prefix sets the order. Scripts that only apply to one distro have a `##distro.<name>` suffix, and yadm links the matching one into place.

## Machine specific settings

`~/.config/git/config.local` is read if it exists but is not tracked. Use it for anything that differs per machine, such as a work email.

## Snapshots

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
- `common`, `shadercache`, `downloading` and `temp` in `~/.local/share/Steam/steamapps/`
- `~/.var/app/com.spotify.Client/cache`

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
