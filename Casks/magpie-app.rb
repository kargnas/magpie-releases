cask "magpie-app" do
  arch arm: "arm64", intel: "amd64"

  version "0.1.6465-ko.1"
  sha256 arm:   "7967efa140bde5523bce466c026dc40ed86e6f5326ec7d89d27fc69cfe2f78cf",
         intel: "293eec8006cc46209e8967ac14af63ed672fae3cb988df1088d5299be061b723"

  url "https://github.com/kargnas/magpie-releases/releases/download/v#{version}/magpie-darwin-#{arch}.zip"
  name "magpie"
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"

  auto_updates true
  depends_on :macos

  app "magpie.app"
end
