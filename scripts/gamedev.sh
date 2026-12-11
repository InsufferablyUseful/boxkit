#!/bin/sh
set -eu

: "${RIDER_VERSION:?Set RIDER_VERSION to a stable Rider release}"
: "${GODOT_VERSION:?Set GODOT_VERSION to a stable Godot release}"

architecture=$(dpkg --print-architecture)
case "$architecture" in
  amd64) rider_suffix=""; godot_arch=x86_64 ;;
  arm64) rider_suffix=-aarch64; godot_arch=arm64 ;;
  *) echo "gamedev supports amd64 and arm64 only" >&2; exit 1 ;;
esac

export DEBIAN_FRONTEND=noninteractive
apt-get update
# Needed to download Microsoft's repository package before installing the package list.
apt-get install -y --no-install-recommends ca-certificates curl

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT HUP INT TERM
cd "$workdir"

# Install official Debian 13 packages.
curl -fL --retry 3 https://packages.microsoft.com/config/debian/13/packages-microsoft-prod.deb \
  -o packages-microsoft-prod.deb
dpkg -i packages-microsoft-prod.deb
apt-get update
grep -v '^#' /tmp/gamedev/gamedev.packages | \
  xargs -r apt-get install -y --no-install-recommends

# Install official chatgpt desktop app.
chatgpt_package="chatgpt_${architecture}.deb"
curl -fL --retry 3 "https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/${chatgpt_package}" \
  -o "$chatgpt_package"
apt-get install -y --no-install-recommends "./${chatgpt_package}"

sh /tmp/gamedev/distrobox-shims.sh

rider_archive="JetBrains.Rider-${RIDER_VERSION}${rider_suffix}.tar.gz"
rider_url="https://download.jetbrains.com/rider/${rider_archive}"
curl -fL --retry 3 "$rider_url" -o "$rider_archive"
curl -fL --retry 3 "${rider_url}.sha256" -o rider.sha256
sha256sum --check rider.sha256
mkdir -p /opt/Rider
tar -xzf "$rider_archive" -C /opt/Rider --strip-components=1
test -x /opt/Rider/bin/rider.sh
ln -s /opt/Rider/bin/rider.sh /usr/local/bin/rider

# Keep GodotSharp next to the executable: it is required for C# support.
godot_directory="Godot_v${GODOT_VERSION}-stable_mono_linux_${godot_arch}"
godot_archive="${godot_directory}.zip"
godot_url="https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-stable"
curl -fL --retry 3 "${godot_url}/${godot_archive}" -o "$godot_archive"
curl -fL --retry 3 "${godot_url}/SHA512-SUMS.txt" -o godot-checksums.txt
awk -v archive="$godot_archive" '$2 == archive { print }' godot-checksums.txt > godot.sha512
test -s godot.sha512
sha512sum --check godot.sha512
unzip -q "$godot_archive" -d godot
mv "godot/${godot_directory}" /opt/Godot
godot_binary="/opt/Godot/Godot_v${GODOT_VERSION}-stable_mono_linux.${godot_arch}"
test -x "$godot_binary"
test -d /opt/Godot/GodotSharp
ln -s "$godot_binary" /usr/local/bin/godot

# Install named icons so distrobox-export can copy them to the host.
mkdir -p /usr/share/icons/hicolor/scalable/apps /usr/share/applications
cp /opt/Rider/bin/rider.svg /usr/share/icons/hicolor/scalable/apps/jetbrains-rider.svg
# curl -fL --retry 3 "https://raw.githubusercontent.com/godotengine/godot/${GODOT_VERSION}-stable/icon.svg" \
#  -o /usr/share/icons/hicolor/scalable/apps/godot.svg

cat > /usr/share/applications/jetbrains-rider.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=JetBrains Rider
Comment=Cross-platform .NET IDE
Exec=/usr/local/bin/rider %F
Icon=jetbrains-rider
Terminal=false
Categories=Development;IDE;
StartupWMClass=jetbrains-rider
EOF

cat > /usr/share/applications/godot.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Godot (.NET)
Comment=Game engine with C# support
Exec=/usr/local/bin/godot --project-manager %F
Icon=godot
Terminal=false
Categories=Development;IDE;
StartupWMClass=Godot
EOF

apt-get clean
rm -rf /var/lib/apt/lists/*
