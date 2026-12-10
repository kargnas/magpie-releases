cask "magpie-app" do
  arch arm: "arm64", intel: "amd64"

  version "0.1.6059-ko.1"
  sha256 arm:   "2fef03096fdf010b32e433b88b6cce01cb25ed72842c6e008e94d62206897ecd",
         intel: "85378830a7da8ad764e23eb3b9c905a2fd821c7278a658e033c071467cba6afb"

  url "https://github.com/kargnas/magpie-releases/releases/download/v#{version}/magpie-darwin-#{arch}.zip"
  name "magpie"
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"

  auto_updates true
  depends_on :macos

  app "magpie.app"
end
