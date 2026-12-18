#!/bin/sh
# Builds vos-nvidia_<version>_amd64.deb in this folder. Needs gcc.
set -e
umask 022
ver=2.0-3
here=$(cd "$(dirname "$0")" && pwd)
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
chmod 755 "$root"
mkdir -p "$root/DEBIAN" "$root/usr/lib/vos-nvidia" "$root/usr/bin" "$root/system/apps" \
	"$root/system/data/deskbar/menu/Preferences" "$root/usr/share/doc/vos-nvidia"
install -m755 "$here/vos-nvidia" "$root/usr/lib/vos-nvidia/vos-nvidia"
ln -s ../lib/vos-nvidia/vos-nvidia "$root/usr/bin/vos-nvidia"
gcc -O2 -s -o "$root/system/apps/NVIDIADriverSetup" "$here/launcher.c"
ln -s /system/apps/NVIDIADriverSetup "$root/system/data/deskbar/menu/Preferences/NVIDIA Driver Setup"
install -m644 "$here/README.md" "$root/usr/share/doc/vos-nvidia/README.md"
cat > "$root/DEBIAN/control" <<END
Package: vos-nvidia
Version: $ver
Architecture: amd64
Maintainer: ablyssx74
Section: admin
Priority: optional
Depends: libc6, vos, sudo, apt, curl, ca-certificates
Description: NVIDIA driver setup for Vitruvian
 Installs or removes an NVIDIA driver with the open kernel modules, after checking that this computer can use it:
 Debian's own driver on Debian's 6.12 kernel, NVIDIA's 620.85.02 (downloaded and checked) on kernel 7 and newer.
 Installing this package alone changes nothing: open "NVIDIA Driver Setup".
END
cat > "$root/DEBIAN/prerm" <<'END'
#!/bin/sh
if [ "$1" = remove ] && [ -f /var/lib/vos-nvidia/before ]; then
	echo "vos-nvidia: the NVIDIA driver stays installed. Install this package again to remove the driver."
fi
exit 0
END
chmod 755 "$root/DEBIAN/prerm"
dpkg-deb --root-owner-group -Zxz --build "$root" "$here/vos-nvidia_${ver}_amd64.deb"
