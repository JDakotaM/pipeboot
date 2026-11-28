#!/usr/bin/env bash
# install.sh - install (or uninstall) pipeboot on any Linux distro.
#
#   sudo ./install.sh              install to /usr/local/bin
#   sudo ./install.sh --uninstall  remove pipeboot and its GRUB hook
#
# Set PREFIX to install somewhere else, e.g. sudo PREFIX=/usr ./install.sh

set -euo pipefail

PREFIX="${PREFIX:-/usr/local}"
BIN="$PREFIX/bin/pipeboot"
HOOK="/etc/grub.d/42_pipeboot"
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/pipeboot"

die()  { echo "install: $*" >&2; exit 1; }
info() { echo "install: $*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# GRUB tools are grub-* on most distros and grub2-* on Fedora/openSUSE/RHEL.
GRUB=grub
have grub-mkconfig || ! have grub2-mkconfig || GRUB=grub2

find_grub_dir() {
    for d in /boot/grub /boot/grub2; do
        [[ -f "$d/grub.cfg" ]] && { echo "$d"; return; }
    done
}

uninstall() {
    rm -f "$BIN"
    info "removed $BIN"
    if [[ -f $HOOK ]]; then
        rm -f "$HOOK"
        info "removed $HOOK"
        local grubdir
        grubdir=$(find_grub_dir)
        if [[ -n $grubdir ]] && have "$GRUB-mkconfig"; then
            rm -f "$grubdir/pipeboot.cfg" "$grubdir/pipeboot-menu.cfg"
            "$GRUB-mkconfig" -o "$grubdir/grub.cfg" >/dev/null 2>&1 \
                && info "regenerated $grubdir/grub.cfg" \
                || info "warning: run '$GRUB-mkconfig -o $grubdir/grub.cfg' yourself"
        fi
    fi
    info "pipeboot uninstalled"
}

# Install bsdtar and blkid with whatever package manager this system has.
install_deps() {
    local missing=()
    have bsdtar || missing+=(bsdtar)
    have blkid  || missing+=(blkid)
    [[ ${#missing[@]} -eq 0 ]] && return 0

    info "installing missing dependencies: ${missing[*]}"
    if   have pacman;  then pacman -S --needed --noconfirm libarchive util-linux
    elif have apt-get; then apt-get update -qq && apt-get install -y libarchive-tools util-linux
    elif have dnf;     then dnf install -y bsdtar util-linux
    elif have yum;     then yum install -y bsdtar util-linux
    elif have zypper;  then zypper --non-interactive install bsdtar util-linux
    elif have xbps-install; then xbps-install -Sy bsdtar util-linux
    elif have apk;     then apk add libarchive-tools blkid
    elif have emerge;  then emerge --noreplace app-arch/libarchive sys-apps/util-linux
    elif have eopkg;   then eopkg install -y libarchive util-linux
    elif have nix-env; then die "on NixOS, add libarchive and util-linux to your configuration instead"
    else die "couldn't find a package manager; install bsdtar (libarchive) and blkid (util-linux) yourself"
    fi
}

do_install() {
    [[ -f $SRC ]] || die "can't find the pipeboot script next to install.sh"

    # pipeboot only works with GRUB; warn early rather than fail later.
    if [[ -z $(find_grub_dir) ]] || ! have "$GRUB-reboot"; then
        info "warning: GRUB doesn't look like your bootloader (no grub.cfg or $GRUB-reboot)."
        info "         pipeboot needs GRUB to work; installing anyway."
    fi

    install_deps
    have shutdown || info "warning: 'shutdown' not found; pipeboot needs it to reboot"

    mkdir -p "$PREFIX/bin"
    install -m 755 "$SRC" "$BIN"
    info "installed pipeboot to $BIN"
    info "try it: sudo pipeboot /path/to/image.iso"
}

case "${1:-}" in
    -h|--help) sed -n '2,7s/^# \{0,1\}//p' "$0"; exit 0 ;;
esac
[[ $EUID -eq 0 ]] || die "must be run as root (sudo ./install.sh)"

case "${1:-}" in
    "")              do_install ;;
    -u|--uninstall)  uninstall ;;
    *)               die "unknown option: $1 (try --help)" ;;
esac
