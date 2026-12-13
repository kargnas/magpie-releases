cask "magpie-app" do
  arch arm: "arm64", intel: "amd64"

  version "0.1.6250-ko.1"
  sha256 arm:   "bedd32daaed6caea1395171b57971e1437bc8eda215926627a96603b9534fdce",
         intel: "a0dd8da5d1a2c883e664a4259529d15ca2d96bd88a8003d125fa314675995c19"

  url "https://github.com/kargnas/magpie-releases/releases/download/v#{version}/magpie-darwin-#{arch}.zip"
  name "magpie"
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"

  auto_updates true
  depends_on :macos

  app "magpie.app"
end
