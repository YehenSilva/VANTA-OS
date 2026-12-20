#!/bin/bash
# Publish a built ISO to GitHub Releases.
# GitHub limits release files to 2 GiB, so the ISO is split into parts.
#
#   scripts/release.sh /path/to/VANTA-OS-45-x86_64.iso [tag]
set -euo pipefail
ISO="$1"; TAG="${2:-v45.$(date +%Y%m%d)}"
NAME=$(basename "$ISO")
DIR=$(mktemp -d -p "$(dirname "$ISO")" release.XXXX)
split -b 1900M -d -a 2 "$ISO" "$DIR/$NAME.part"
( cd "$(dirname "$ISO")" && sha256sum "$NAME" ) > "$DIR/$NAME.sha256"
( cd "$DIR" && sha256sum "$NAME".part* > SHA256SUMS-parts )
NOTES=$(mktemp)
cat > "$NOTES" <<NOTES
## VANTA OS 45 — Live ISO

Boot it from a USB stick to try VANTA OS live, then click **Install to Hard Drive**.

### Download
GitHub only allows 2 GB per file, so the ISO is split. Download **all** \`.part\` files, then join them:

**Linux / macOS**
\`\`\`
cat $NAME.part* > $NAME
sha256sum -c $NAME.sha256
\`\`\`

**Windows (PowerShell)**
\`\`\`
cmd /c copy /b $NAME.part00+$NAME.part01+$NAME.part02 $NAME
\`\`\`
(add every part you downloaded, in order)

Then write it to a USB stick with Fedora Media Writer, balenaEtcher or Ventoy.

ISO SHA-256: \`$(cut -d' ' -f1 "$DIR/$NAME.sha256")\`
NOTES
gh release create "$TAG" --repo YehenSilva/VANTA-OS --title "VANTA OS 45 ($TAG)" --notes-file "$NOTES" \
  "$DIR"/"$NAME".part* "$DIR/$NAME.sha256" "$DIR/SHA256SUMS-parts"
rm -rf "$DIR" "$NOTES"
