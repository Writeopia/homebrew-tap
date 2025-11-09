cask "writeopia" do
    version "0.47.0"
    sha256 "f703074bf30ea465166380073a16eda71c4e50cc7b53c7408baee912ba7f74dc"
  
    url "https://writeopia.io/apps-download/alpha47/Writeopia.dmg"
    name "Writeopia"
    desc "Text editor that allows you to use AI locally"
    homepage "https://writeopia.io"
  
    app "Writeopia.app"
  
    zap trash: [      
      "~/Library/Preferences/io.writeopia.notesApp.plist",
    ]
  end
  