cask "magpie-app" do
  arch arm: "arm64", intel: "amd64"

  version "0.1.6133-ko.1"
  sha256 arm:   "5f070340c56a0079f5c5c4edbb0cca5660b7fd4cb3685ff4749af2c69cd27eb7",
         intel: "50d8ba661944ce180017341e378b2fdaba1ca3eb2b64752bad7ca5059d272d3b"

  url "https://github.com/kargnas/magpie-releases/releases/download/v#{version}/magpie-darwin-#{arch}.zip"
  name "magpie"
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"

  auto_updates true
  depends_on :macos

  app "magpie.app"
end
