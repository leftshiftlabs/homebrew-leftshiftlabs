cask "anastro-desktop" do
  version "0.0.2"
  sha256 "91b66cf4ee1efce5bad8d9156990db7510337d39b57749514094370db4f75077"

  url "https://github.com/leftshiftlabs/anastro/releases/download/v#{version}/anastro-desktop-#{version}-universal-apple-darwin.dmg"
  name "Anastro"
  desc "Desktop app for Anastro clusters"
  homepage "https://anastro.dev"

  depends_on macos: ">= :ventura"

  app "Anastro.app"

  zap trash: [
    "~/Library/Caches/com.leftshift.anastro",
    "~/Library/Saved Application State/com.leftshift.anastro.savedState",
    "~/Library/WebKit/com.leftshift.anastro",
  ]
end
