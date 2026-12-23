cask "magpie-app" do
  arch arm: "arm64", intel: "amd64"

  version "0.1.7212-ko.1"
  sha256 arm:   "ee21f400d04dc34e4cef31ad8f244c6ccee84251cc0eaeba389d074fb800062d",
         intel: "c18ce89842624b79f032e5ca81ee119a446a24a62a7e98e70d6e77f8ce01f021"

  url "https://github.com/kargnas/magpie-releases/releases/download/v#{version}/magpie-darwin-#{arch}.zip"
  name "magpie"
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"

  auto_updates true
  depends_on :macos

  app "magpie.app"
end
