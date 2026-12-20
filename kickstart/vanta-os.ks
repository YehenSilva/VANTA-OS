# VANTA OS 45 — live image kickstart
# Built with livemedia-creator (see ../build.sh). The package list in
# packages.txt is appended to the %packages section by build.sh.

lang en_US.UTF-8
keyboard us
timezone UTC --utc
selinux --enforcing
firewall --enabled --service=mdns
network --bootproto=dhcp --device=link --activate --hostname=vanta
rootpw --lock
services --enabled=NetworkManager,ModemManager,tailscaled --disabled=sshd
bootloader --location=none
zerombr
clearpart --all
part / --size 24576 --fstype ext4
shutdown

# ---- Repositories ----------------------------------------------------------
url --metalink=https://mirrors.fedoraproject.org/metalink?repo=fedora-$releasever&arch=$basearch
repo --name=updates --metalink=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f$releasever&arch=$basearch
repo --name=fedora-cisco-openh264 --metalink=https://mirrors.fedoraproject.org/metalink?repo=fedora-cisco-openh264-$releasever&arch=$basearch
repo --name=rpmfusion-free --metalink=https://mirrors.rpmfusion.org/metalink?repo=free-fedora-$releasever&arch=$basearch
repo --name=rpmfusion-free-updates --metalink=https://mirrors.rpmfusion.org/metalink?repo=free-fedora-updates-released-$releasever&arch=$basearch
repo --name=rpmfusion-nonfree --metalink=https://mirrors.rpmfusion.org/metalink?repo=nonfree-fedora-$releasever&arch=$basearch
repo --name=rpmfusion-nonfree-updates --metalink=https://mirrors.rpmfusion.org/metalink?repo=nonfree-fedora-updates-released-$releasever&arch=$basearch
repo --name=terra --metalink=https://tetsudou.fyralabs.com/metalink?repo=terra$releasever&arch=$basearch
repo --name=copr-hyprland --baseurl=https://download.copr.fedorainfracloud.org/results/lionheartp/Hyprland/fedora-$releasever-$basearch/
repo --name=tailscale-stable --baseurl=https://pkgs.tailscale.com/stable/fedora/$basearch

%packages --ignoremissing
# ---- Base: Fedora Workstation live --------------------------------------
@^workstation-product-environment
@base-x
@core
@standard
@fonts
@hardware-support
@multimedia
@printing
@anaconda-tools
kernel
kernel-modules
kernel-modules-extra
anaconda
anaconda-install-env-deps
anaconda-live
dracut-live
glibc-all-langpacks
livesys-scripts
aajohan-comfortaa-fonts
memtest86+
-fcoe-utils
-device-mapper-multipath
-sdubby
-gnome-tour
# Fedora trademark rules: remixes swap the Fedora logos for generic ones
-fedora-logos
-fedora-logos-httpd
generic-logos
generic-logos-httpd

# ---- VANTA extras ----------------------------------------------------------
firefox
rpmfusion-free-release
rpmfusion-nonfree-release
terra-release
terra-gpg-keys
rsms-inter-fonts
papirus-icon-theme
gnome-shell-extension-appindicator
gum
zenity

# ---- Packages carried over from the original machine (packages.txt) ------
%end

# ---- Copy VANTA overlay, themes and branding into the image ---------------
%post --nochroot --erroronfail
set -e
SRC=/vanta
DEST="${ANA_INSTALL_PATH:-/mnt/sysroot}"
cp -a "$SRC/overlay/." "$DEST/"
mkdir -p "$DEST/usr/share/themes" "$DEST/usr/share/icons"
tar -C "$DEST/usr/share/themes" -xJf "$SRC/assets/themes/gtk-themes.tar.xz"
tar -C "$DEST/usr/share/icons"  -xJf "$SRC/assets/icons/MacOS-Like-Dark.tar.xz"
tar -C "$DEST/usr/share/icons"  -xJf "$SRC/assets/icons/MacTahoe-dark.tar.xz"
install -Dm644 "$SRC/docs/vanta-logo.png" "$DEST/usr/share/icons/hicolor/256x256/apps/vanta-logo.png"
install -Dm644 "$SRC/docs/vanta-logo.png" "$DEST/usr/share/pixmaps/vanta-logo.png"
%end

%post --erroronfail
set -x

# ---- Branding -------------------------------------------------------------
/usr/libexec/vanta/vanta-branding
systemctl enable vanta-branding.service
sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="VANTA OS"/' /etc/default/grub 2>/dev/null || true
grep -q '^GRUB_DISTRIBUTOR' /etc/default/grub 2>/dev/null || echo 'GRUB_DISTRIBUTOR="VANTA OS"' >> /etc/default/grub
echo vanta > /etc/hostname

# ---- Look & feel ----------------------------------------------------------
gtk-update-icon-cache -f /usr/share/icons/MacOS-Like-Dark || true
gtk-update-icon-cache -f /usr/share/icons/MacTahoe-dark || true
gtk-update-icon-cache -f /usr/share/icons/hicolor || true
glib-compile-schemas /usr/share/glib-2.0/schemas
fc-cache -f
dconf update
chmod -R a+rX /usr/share/gnome-shell/extensions /usr/share/themes /usr/share/icons /usr/share/backgrounds/vanta

# GTK4 / libadwaita apps follow the GTK theme too (same as on the original machine)
mkdir -p /etc/skel/.config/gtk-4.0
for f in gtk.css gtk-dark.css; do
  [ -f "/usr/share/themes/MacTahoe-Dark-alt/gtk-4.0/$f" ] && ln -sf "/usr/share/themes/MacTahoe-Dark-alt/gtk-4.0/$f" "/etc/skel/.config/gtk-4.0/$f"
done
[ -d /usr/share/themes/MacTahoe-Dark-alt/gtk-4.0/assets ] && ln -sfn /usr/share/themes/MacTahoe-Dark-alt/gtk-4.0/assets /etc/skel/.config/gtk-4.0/assets

# ---- First-boot setup (installed system only, not the live session) -------
systemctl enable vanta-firstboot.service
chmod 755 /usr/bin/vanta-setup /usr/libexec/vanta/*

# ---- Flathub --------------------------------------------------------------
flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true

# ---- Live session (same as the official Fedora Workstation live) ----------
systemctl enable livesys.service livesys-late.service
echo 'livesys_session="gnome"' > /etc/sysconfig/livesys
systemctl enable tmp.mount
cat >> /etc/fstab << EOF
vartmp   /var/tmp    tmpfs   defaults   0  0
EOF
echo 'File created by kickstart. See systemd-update-done.service(8).' | tee /etc/.updated >/var/.updated
rm -f /boot/*-rescue*
systemctl disable network 2>/dev/null || true
rm -f /etc/machine-id
touch /etc/machine-id
rm -f /var/lib/rpm/__db*
%end
