cask "magpie-app" do
  arch arm: "arm64", intel: "amd64"

  version "0.1.6366-ko.1"
  sha256 arm:   "a300473c231aeac43bc5a38d79698229b065e6aa8143dd9c84edd9df8f1767ec",
         intel: "8ab01fcf977eb241673967fa7d398b9e8580b7904e44699b2716a113c101ea4d"

  url "https://github.com/kargnas/magpie-releases/releases/download/v#{version}/magpie-darwin-#{arch}.zip"
  name "magpie"
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"

  auto_updates true
  depends_on :macos

  app "magpie.app"
end
