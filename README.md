# NVIDIA driver setup for Vitruvian

Installs Debian 13's NVIDIA driver (550, open kernel modules) on Vitruvian, or removes it again. Without it, Vitruvian
uses nouveau, which works but is slow in 3D.

## Before you start

- **Only tried on one computer:** an RTX 2060 SUPER. A problem can leave you without a desktop. Know how to reach a text
  console or log in over ssh.
- **Known problem: with this driver Firefox can freeze the whole computer**, needing a hard reset.
- Cards: GTX 16 and RTX 20 up to RTX 40. Older cards have no open modules; RTX 50 needs a newer driver than Debian 13 has.
- Secure Boot must be off.
- apt must have Debian's `contrib`, `non-free` and `non-free-firmware`.

## Use

Install the package (Ablyss Package Manager, or `sudo apt install ./vos-nvidia_1.0-2_amd64.deb`), then open **NVIDIA
Driver Setup** (the package manager's Open button, or the Deskbar's Preferences menu). It shows what it found, asks you
to type `install`, and asks for your password. Restart when it says so.

In a terminal: `vos-nvidia check` changes nothing; `sudo vos-nvidia install`; `sudo vos-nvidia remove`.

**Without a desktop** after restarting, log in on a text console (Ctrl+Alt+F3) or over ssh, then:

    sudo vos-nvidia remove
    sudo reboot

Remove the driver **before** uninstalling this package: uninstalling the package leaves the driver in place.

## What it changes

- Installs `nvidia-open-kernel-dkms`, `nvidia-driver`, `firmware-nvidia-gsp` and kernel headers from Debian.
- Debian's 550.163.01 does not build with its 6.12.121 kernel; one line of the module's source is corrected.
- Turns on kernel mode setting and loads the modules early (`/etc/modprobe.d/vos-nvidia.conf`, initramfs).
- Remembers in `/var/lib/vos-nvidia` which packages it added, and removes exactly those.
