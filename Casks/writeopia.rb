cask "writeopia" do
  version "1.0.1"
  sha256 "7fa60dba2cb4a7814472d1775a1f56b941cdfbe60b62b5a686b562983c4b8553"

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
