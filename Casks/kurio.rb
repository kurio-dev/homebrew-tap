cask "kurio" do
  version "0.1.0"
  sha256 "2376e325cff24d1529a1174b151f0d6db0bcbba98430a6fc648800bb7a1240b2"

  url "https://github.com/kurio-dev/releases/releases/download/v#{version}/Kurio.dmg",
      verified: "github.com/kurio-dev/releases/"
  name "Kurio"
  desc "Fast, quiet HTTP client"
  homepage "https://usekurio.app/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "Kurio.app"

  uninstall quit: "dev.kurio.app"

  zap trash: [
    "~/Library/Application Support/dev.kurio.app",
    "~/Library/Caches/dev.kurio.app",
    "~/Library/HTTPStorages/dev.kurio.app",
    "~/Library/Preferences/dev.kurio.app.plist",
    "~/Library/Saved Application State/dev.kurio.app.savedState",
    "~/Library/WebKit/dev.kurio.app",
  ]
end
