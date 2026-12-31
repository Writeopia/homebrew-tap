#!/usr/bin/env bash
# Brings Casks/writeopia.rb up to the newest release of the native Mac app: reads its Sparkle
# appcast (written by WriteopiaIos' release workflow), and when it offers a newer version,
# downloads that DMG, checks it and writes the cask with its version and sha256.
#
#   scripts/update-writeopia-cask.sh      prints "updated <version>" or "up to date <version>"
#
# Run by .github/workflows/update-cask.yml; it works the same on a Mac or Linux.
set -euo pipefail

FEED="${WRITEOPIA_FEED:-https://writeopia.io/apps-download/mac/appcast.xml}"
BASE="${WRITEOPIA_BASE:-https://writeopia.io/apps-download/mac}"
CASK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/Casks/writeopia.rb"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

if ! curl -fsSL "$FEED" -o "$WORK/appcast.xml"; then
  echo "no appcast at $FEED yet: nothing to do"
  exit 0
fi

# The item with the highest build (sparkle:version): its version and its DMG.
read -r VERSION URL < <(python3 -I - "$WORK/appcast.xml" <<'PY'
import sys, xml.etree.ElementTree as ET
ns = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"
best = None
for item in ET.parse(sys.argv[1]).iter("item"):
    enclosure = item.find("enclosure")
    if enclosure is None:
        continue
    def read(name):
        element = item.find(ns + name)
        return (element.text if element is not None else None) or enclosure.get(ns + name)
    build, version = read("version"), read("shortVersionString")
    if not (build and build.strip().isdigit() and version):
        continue
    if best is None or int(build) > best[0]:
        best = (int(build), version.strip(), enclosure.get("url"))
if best is None:
    sys.exit("the appcast has no release")
print(best[1], best[2])
PY
)

[[ "$VERSION" =~ ^[0-9]+(\.[0-9]+){0,2}$ ]] || { echo "unexpected version '$VERSION'" >&2; exit 1; }
# The cask builds the address from the version: the appcast must use the same one.
[ "$URL" = "$BASE/Writeopia-$VERSION.dmg" ] || { echo "unexpected DMG address $URL" >&2; exit 1; }

# The cask is the native app's once it downloads from apps-download/mac; until then it is the
# Compose desktop app's, which the native app replaces.
CURRENT=""
if grep -q "apps-download/mac/" "$CASK" 2>/dev/null; then
  CURRENT="$(sed -n -E 's/^ *version "([^"]*)".*/\1/p' "$CASK" | head -1)"
fi
if [ "$CURRENT" = "$VERSION" ]; then
  echo "up to date $VERSION"
  exit 0
fi

curl -fsSL "$URL" -o "$WORK/Writeopia.dmg"
# A DMG starts with no magic number; its "koly" trailer is in the last 512 bytes.
TRAILER="$(tail -c 512 "$WORK/Writeopia.dmg" | head -c 4 || true)"
[ "$TRAILER" = "koly" ] || { echo "$URL is not a disk image" >&2; exit 1; }
SHA256="$( (command -v sha256sum >/dev/null && sha256sum "$WORK/Writeopia.dmg" || shasum -a 256 "$WORK/Writeopia.dmg") | cut -d' ' -f1)"

cat > "$CASK" <<CASK
cask "writeopia" do
  version "$VERSION"
  sha256 "$SHA256"

  url "https://writeopia.io/apps-download/mac/Writeopia-#{version}.dmg"
  name "Writeopia"
  desc "Offline-first text editor with AI, documents synced across devices"
  homepage "https://writeopia.io/"

  livecheck do
    url "https://writeopia.io/apps-download/mac/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on macos: :tahoe

  app "Writeopia.app"

  zap trash: [
    "~/Library/Application Scripts/io.writeopia.WriteopiaNative",
    "~/Library/Containers/io.writeopia.WriteopiaNative",
    "~/Library/Preferences/io.writeopia.notesApp.plist",
  ]
end
CASK

echo "updated $VERSION"
