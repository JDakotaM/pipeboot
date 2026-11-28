# pipeboot

Reboot straight into an ISO file. No USB stick needed.

pipeboot uses GRUB's loopback support to boot a Linux ISO that's sitting on your
disk. It's a one-time boot: the boot after that goes back to your normal system.

## Install

```sh
git clone https://github.com/JDakotaM/pipeboot.git
cd pipeboot
sudo ./install.sh
```

This puts `pipeboot` in `/usr/local/bin` and installs its dependencies
(`bsdtar` and `blkid`) if they're missing. To remove it: `sudo ./install.sh --uninstall`.

## Usage

```sh
sudo pipeboot <file.iso>        # reboot into the ISO in 60 seconds
sudo pipeboot <file.iso> now    # reboot into the ISO right away
sudo pipeboot --cancel          # cancel a pending pipeboot
sudo pipeboot --help            # show usage
```

## Requirements

- GRUB as your bootloader
- The ISO must be on a partition GRUB can read (not encrypted)
- `/boot` must not be on btrfs, ZFS, LVM or RAID (GRUB can't clear the one-time boot there)
- A Linux live ISO pipeboot knows how to boot: Arch-based, Ubuntu/Debian-based,
  Fedora and other dracut-based distros, NixOS, and Slax/Porteus

If an ISO isn't supported, pipeboot tells you and changes nothing. Write it to
a USB stick instead.

## License

MIT. See [LICENSE](LICENSE).
