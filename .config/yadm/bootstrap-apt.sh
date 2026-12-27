# shellcheck shell=bash
# Sourced by the scripts in bootstrap.d that install Ubuntu packages

# apt_install <package or .deb file>...: installs them without asking anything.
# Ubuntu updates itself in the background, so wait for that to finish.
apt_install() {
    sudo apt-get update
    sudo env DEBIAN_FRONTEND=noninteractive \
        apt-get -o DPkg::Lock::Timeout=600 install -y "$@"
}

# apt_installed <package>...: whether all of them are. A removed package that
# left its settings behind is still known to dpkg, hence the status.
apt_installed() {
    local status
    status=$(dpkg-query -W -f '${db:Status-Status}\n' "$@" 2>/dev/null) &&
        ! grep -qvx installed <<<"$status"
}
