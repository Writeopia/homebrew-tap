cask "writeopia" do
    version "0.44.0"
    sha256 "25757b7492229107af409799442f9148984fb61c80c3353b5778c6367128d54a"
  
    url "https://writeopia.io/apps-download/alpha44/Writeopia.dmg"
    name "Writeopia"
    desc "Text editor that allows you to use AI locally"
    homepage "https://writeopia.io"
  
    app "Writeopia.app"
  
    zap trash: [      
      "~/Library/Preferences/io.writeopia.notesApp.plist",
    ]
  end
  