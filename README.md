# NVIDIA driver setup for Vitruvian

Installs an NVIDIA driver with the open kernel modules on Vitruvian, or removes it again. Without it, Vitruvian uses
nouveau, which works but is slow in 3D.

Which driver depends on the kernel. On Debian's own 6.12 kernel it is Debian 13's 550. Debian's 550 cannot be built on
kernel 7 (the kernel's interfaces changed), so there it is NVIDIA's **620.85.02**: the tool downloads NVIDIA's installer
file (550 MB, from nvidia.com), checks it against a checksum made into the tool, **builds the kernel modules first**, and
only when that worked installs the libraries and firmware and switches nouveau off. If any step fails, nothing about your
graphics has been changed. Every file it adds is recorded, so Remove takes exactly those away.

## Before you start

- **Only tried on one computer:** an RTX 2060 SUPER. A problem can leave you without a desktop. Know how to reach a text
  console or log in over ssh.
- **Known problem on Debian's 550 driver: Firefox can freeze the whole computer**, needing a hard reset. With NVIDIA's
  620.85.02 on kernel 7 it did not in testing (one computer).
- **Do not choose "NVIDIA proprietary" in the Hardware preferences on kernel 7**: that installs Debian's 550 over this
  driver. Use this tool.
- Cards: GTX 16 and RTX 20 up to RTX 40. Older cards have no open modules; RTX 50 needs a newer driver than Debian 13 has.
- Secure Boot must be off.
- apt must have Debian's `contrib`, `non-free` and `non-free-firmware`.

## Use

Install the package (Ablyss Package Manager, or `sudo apt install ./vos-nvidia_2.0-3_amd64.deb`), then open **NVIDIA
Driver Setup** (the package manager's Open button, or the Deskbar's Preferences menu). It shows what it found, asks you
to type `install`, and asks for your password. Restart when it says so.

In a terminal: `vos-nvidia check` changes nothing; `sudo vos-nvidia install`; `sudo vos-nvidia remove`.

**Without a desktop** after restarting, log in on a text console (Ctrl+Alt+F3) or over ssh, then:

    sudo vos-nvidia remove
    sudo reboot

Remove the driver **before** uninstalling this package: uninstalling the package leaves the driver in place.

## What it changes

- Debian kernel: installs `nvidia-open-kernel-dkms`, `nvidia-driver`, `firmware-nvidia-gsp` and kernel headers from Debian.
  (Debian's 550.163.01 does not build with its 6.12.121 kernel; one line of the module's source is corrected.)
- Kernel 7 and newer: installs build tools (DKMS, compiler, headers), builds NVIDIA's 620.85.02 open modules, and puts
  NVIDIA's 64-bit libraries (OpenGL/EGL/Vulkan vendor parts, CUDA, video), the GSP firmware and `nvidia-smi` in the usual
  places. NVIDIA's copies of libGL, libEGL and the like are left out: Debian's are used. No X driver, no 32-bit set.
  Tried on one computer (RTX 2060 SUPER, kernel 7.3.9): the modules, firmware, `nvidia-smi`, Vulkan, OpenGL and EGL,
  Firefox, Wine programs and games, and video decoding work.
- Turns on kernel mode setting and loads the modules early (`/etc/modprobe.d/vos-nvidia.conf`, initramfs).
- Remembers in `/var/lib/vos-nvidia` which packages it added, and removes exactly those.
