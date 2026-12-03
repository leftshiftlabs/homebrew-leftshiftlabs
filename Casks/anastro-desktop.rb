cask "anastro-desktop" do
  version "0.0.3"
  sha256 "c0aa42a19f5bb0ba2400f08e0713cd148898c44238220b36271bc4ac08b5c71c"

  url "https://github.com/leftshiftlabs/anastro/releases/download/v#{version}/anastro-desktop-#{version}-universal-apple-darwin.dmg"
  name "Anastro"
  desc "Desktop app for Anastro clusters"
  homepage "https://anastro.dev"

  depends_on macos: :ventura

  app "Anastro.app"

  zap trash: [
    "~/Library/Caches/com.leftshift.anastro",
    "~/Library/Saved Application State/com.leftshift.anastro.savedState",
    "~/Library/WebKit/com.leftshift.anastro",
  ]
end
