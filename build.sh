#!/bin/bash
# Build the VANTA OS live ISO.
#
#   sudo ./build.sh [WORKDIR]
#
# WORKDIR needs ~60 GB free. If it is on NTFS/exFAT, a Linux filesystem image
# is created inside it automatically. Default: /var/tmp/vanta-build
set -euo pipefail

VERSION=45
ISO_NAME="VANTA-OS-${VERSION}-x86_64.iso"
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
WORKDIR="${1:-/var/tmp/vanta-build}"
IMAGE_GB=70

[ "$(id -u)" -eq 0 ] || { echo "Run with sudo: sudo $0 $*"; exit 1; }
command -v podman >/dev/null || dnf install -y podman

mkdir -p "$WORKDIR"
FSTYPE=$(stat -f -c %T "$WORKDIR")
MNT="$WORKDIR"
if [[ "$FSTYPE" =~ ^(ntfs|ntfs3|fuse|fuseblk|msdos|vfat|exfat)$ ]]; then
  echo ">> $WORKDIR is $FSTYPE — creating an ext4 build image inside it"
  IMG="$WORKDIR/vanta-build.ext4"
  [ -f "$IMG" ] || { truncate -s ${IMAGE_GB}G "$IMG"; mkfs.ext4 -q -F "$IMG"; }
  MNT=/mnt/vanta-build
  mkdir -p "$MNT"
  mountpoint -q "$MNT" || mount -o loop "$IMG" "$MNT"
fi

# livemedia-creator needs SELinux permissive while it runs; restore afterwards.
OLD_SE=$(getenforce 2>/dev/null || echo Disabled)
cleanup() {
  [ "$OLD_SE" = Enforcing ] && setenforce 1 || true
  if [ -d "$MNT/anaconda" ]; then
    chmod -R a+rX "$MNT/anaconda" "$MNT/lmc.log" 2>/dev/null || true
    if [ ! -f "$WORKDIR/out/$ISO_NAME" ]; then
      echo ">> Build failed. Installer errors:"; grep -hiE 'error|traceback|exception|failed' "$MNT/anaconda/anaconda.log" "$MNT/anaconda/packaging.log" 2>/dev/null | tail -40
    fi
  fi
}
trap cleanup EXIT
[ "$OLD_SE" = Enforcing ] && setenforce 0

# Flatten kickstart + package list into one file.
mkdir -p "$MNT/ks"
awk -v pk="$REPO_DIR/kickstart/packages.txt" '
  /^# ---- Packages carried over/ { print; while ((getline l < pk) > 0) print l; next } { print }
' "$REPO_DIR/kickstart/vanta-os.ks" | sed -e "s/\$releasever/${VERSION}/g" -e 's/\$basearch/x86_64/g' > "$MNT/ks/vanta-os-flat.ks"

rm -rf "$MNT/result" "$MNT/tmp" "$MNT/anaconda"; mkdir -p "$MNT/tmp" "$MNT/cache"

podman run --rm --privileged --net=host --security-opt label=disable \
  -v /dev:/dev -v "$REPO_DIR":/vanta:ro -v "$MNT":/work \
  -v "$MNT/cache":/var/cache/libdnf5 \
  registry.fedoraproject.org/fedora:${VERSION} bash -euxc "
    dnf install -y --setopt=install_weak_deps=False lorax anaconda-tui anaconda-install-env-deps \
       anaconda-live livesys-scripts dracut-live squashfs-tools xorriso grub2-tools-extra \
       policycoreutils selinux-policy-targeted
    livemedia-creator --no-virt --make-iso --iso-only \
      --ks /work/ks/vanta-os-flat.ks \
      --project 'VANTA OS' --releasever ${VERSION} --volid VANTA-OS-${VERSION} \
      --iso-name ${ISO_NAME} --nomacboot \
      --resultdir /work/result --tmp /work/tmp --logfile /work/lmc.log
  "

OUT="$WORKDIR/out"; mkdir -p "$OUT"
mv "$MNT/result/$ISO_NAME" "$OUT/"
( cd "$OUT" && sha256sum "$ISO_NAME" > "$ISO_NAME.sha256" )
chown -R "${SUDO_UID:-0}:${SUDO_GID:-0}" "$OUT" 2>/dev/null || true
echo ">> Done: $OUT/$ISO_NAME"
