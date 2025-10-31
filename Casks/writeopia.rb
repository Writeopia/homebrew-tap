cask "writeopia" do
    version "0.46.0"
    sha256 "1ff7dd551b1d2826e53f1c794a7dfba10e37033bf7d44f6123f7cea63b5a829e"
  
    url "https://writeopia.io/apps-download/alpha46/Writeopia.dmg"
    name "Writeopia"
    desc "Text editor that allows you to use AI locally"
    homepage "https://writeopia.io"
  
    app "Writeopia.app"
  
    zap trash: [      
      "~/Library/Preferences/io.writeopia.notesApp.plist",
    ]
  end
  