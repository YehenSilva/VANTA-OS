<div align="center">

<img src="docs/vanta-logo.png" width="120" alt="VANTA OS logo" />

# VANTA OS

**A Fedora 45 based desktop with a macOS Tahoe–style GNOME, liquid-glass effects, a dev-ready toolbox and gaming/ROG extras — as a bootable live ISO.**

[![Fedora](https://img.shields.io/badge/Based_on-Fedora_45-51A2DA?style=for-the-badge&logo=fedora&logoColor=white)](https://fedoraproject.org)
[![GNOME](https://img.shields.io/badge/GNOME-Wayland-4A86CF?style=for-the-badge&logo=gnome&logoColor=white)](#-the-desktop)
[![Download](https://img.shields.io/github/v/release/YehenSilva/VANTA-OS?style=for-the-badge&label=Download&color=a078ff)](https://github.com/YehenSilva/VANTA-OS/releases/latest)

[Download](#-download) • [The desktop](#-the-desktop) • [What's inside](#-whats-inside) • [VANTA Setup](#-vanta-setup) • [Build it yourself](#-build-it-yourself)

<img src="docs/wallpaper-preview.jpg" width="90%" alt="VANTA OS wallpaper" />

</div>

---

## 📥 Download

Grab the latest ISO from the **[Releases page](https://github.com/YehenSilva/VANTA-OS/releases/latest)**.

GitHub only allows 2 GB per file, so the ISO comes in parts. Download every `.part` file and join them:

```bash
cat VANTA-OS-45-x86_64.iso.part* > VANTA-OS-45-x86_64.iso
sha256sum -c VANTA-OS-45-x86_64.iso.sha256
```

On Windows: `cmd /c copy /b VANTA-OS-45-x86_64.iso.part00+VANTA-OS-45-x86_64.iso.part01+... VANTA-OS-45-x86_64.iso`

Write it to a USB stick (8 GB+) with **Fedora Media Writer**, **balenaEtcher** or **Ventoy**, boot from it, and you're in the live desktop. Click **Install to Hard Drive** to install.

> **Requirements:** x86_64 PC, UEFI or legacy BIOS, 4 GB RAM (8 GB recommended), 40 GB disk. Secure Boot works (signed Fedora shim and kernel).

## 🎨 The desktop

| | |
| :--- | :--- |
| **GTK theme** | `MacTahoe-Dark-alt` (GTK 3 + GTK 4/libadwaita), `WhiteSur-Dark` shell theme |
| **Icons** | `MacOS-Like-Dark` (falls back to Papirus-Dark) |
| **Cursors** | `MacTahoe-dark` |
| **Fonts** | Inter / Inter Display |
| **Window buttons** | minimise · maximise · close on the right |
| **Wallpaper** | Original VANTA aurora (`/usr/share/backgrounds/vanta`) |

### GNOME extensions (enabled out of the box)

| Extension | What it does |
| :--- | :--- |
| Dash2Dock Lite | macOS-style magnifying, auto-hiding dock |
| Blur My Shell | Liquid-glass blur on panel, overview and apps |
| Compiz Windows Effect | Wobbly windows |
| Coverflow Alt-Tab | 3D carousel window switcher |
| Just Perfection | Panel / overview tweaks |
| Tiling Assistant | Window snapping and tiling layouts |
| Clipboard History | <kbd>Alt</kbd>+<kbd>V</kbd> clipboard manager |
| Caffeine | Keep the screen awake |
| Turbo Toggle | Quick-settings switch for CPU turbo boost |
| Settle Lockscreen, Disable Unredirect, User Themes, AppIndicator | Quality-of-life fixes |

## 📦 What's inside

Everything from Fedora Workstation 45, plus ~440 packages carried over from the original machine (full list: [`kickstart/packages.txt`](kickstart/packages.txt)):

- **Repos ready to go:** RPM Fusion (free + nonfree), Terra, Flathub, Tailscale, VS Code, Google Chrome, Hyprland COPR
- **Multimedia:** full `ffmpeg`, GStreamer codecs, `mpv`, OpenH264
- **Dev tools:** `git`, `gh`, `gcc-c++`, `cmake`, `ninja`, `nodejs`, `nvm`, `uv`, `pipx`, Python 3.11/3.12, Java 25 JDK, Maven, `podman`, `toolbox`, `ripgrep`, `android-tools`
- **Networking:** Tailscale, `nmap`, `tcpdump`, `mtr`, NetworkManager VPN plugins
- **Hyprland tooling:** `quickshell`, `hyprlock`, `hypridle`, `hyprsunset`, `cliphist`, `mpvpaper`
- **Gaming / hardware:** `gamemode`, Waydroid, `asusctl` + ROG Control Center, `lm_sensors`
- **Fun:** `fastfetch`, `cmatrix`, `lolcat`, `cowsay`, `figlet`, `sl`

On the **first boot of an installed system** these Flatpaks install automatically from Flathub: Extension Manager, Discord, Teams for Linux, IntelliJ IDEA CE, ZapZap, RustDesk, OpenRGB, Prism Launcher, Telegram ([`flatpaks.txt`](overlay/usr/share/vanta/flatpaks.txt)).

## 🛠 VANTA Setup

Some software can't legally be redistributed inside a public ISO, or depends on your hardware. Open **VANTA Setup** from the dock after installing to add, one question at a time:

- **NVIDIA driver** (only offered when an NVIDIA GPU is detected)
- **Google Chrome**, **Visual Studio Code**
- **Spotify** and **Figma** (Snap)
- **ASUS ROG** tools, **Steam**

## 🏗 Build it yourself

You need a Fedora machine, `podman`, sudo, and ~60 GB free disk.

```bash
git clone https://github.com/YehenSilva/VANTA-OS.git
cd VANTA-OS
sudo ./build.sh /path/with/60GB/free
```

The build runs `livemedia-creator` inside a Fedora 45 container, so nothing extra gets installed on your system. The ISO lands in `<workdir>/out/`. If the work folder is on an NTFS/exFAT drive, the script creates an ext4 image inside it automatically.

Publish a build to GitHub Releases (splits it into < 2 GB parts):

```bash
scripts/release.sh /path/with/60GB/free/out/VANTA-OS-45-x86_64.iso
```

### Repository layout

| Path | Contents |
| :--- | :--- |
| [`kickstart/vanta-os.ks`](kickstart/vanta-os.ks) | The image recipe: repos, package groups, branding, live-session setup |
| [`kickstart/packages.txt`](kickstart/packages.txt) | Extra packages, one per line |
| [`overlay/`](overlay) | Files copied as-is into the image: GNOME extensions, dconf defaults, wallpaper, VANTA Setup, systemd units, repo files |
| [`assets/`](assets) | GTK, icon and cursor themes (compressed) |
| [`build.sh`](build.sh) | Builds the ISO |
| [`scripts/release.sh`](scripts/release.sh) | Uploads an ISO to GitHub Releases |

### Customising

- **Add/remove packages:** edit `kickstart/packages.txt`
- **Change default look:** edit `overlay/etc/dconf/db/local.d/10-vanta`
- **Add an extension:** drop its folder into `overlay/usr/share/gnome-shell/extensions/` and add its UUID to `enabled-extensions` in `10-vanta`
- **Change first-boot Flatpaks:** edit `overlay/usr/share/vanta/flatpaks.txt`

## 🙏 Credits

- [Fedora Project](https://fedoraproject.org) — the base system. VANTA OS is an unofficial remix and is not endorsed by Fedora.
- [vinceliuice](https://github.com/vinceliuice) — MacTahoe & WhiteSur themes (GPL-3.0)
- GNOME extension authors listed in each extension's `metadata.json`
- Desktop configuration from [Fedora_Config](https://github.com/YehenSilva/Fedora_Config)

## License

The VANTA OS build scripts, kickstart and wallpaper are MIT licensed ([LICENSE](LICENSE)). Bundled themes, extensions and packages keep their own licenses.
