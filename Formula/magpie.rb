class Magpie < Formula
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"
  version "0.1.7212-ko.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.7212-ko.1/magpie-cli-darwin-arm64"
      sha256 "690f2fa498f0387a1a483596731f138d31c1e81020b04e7b8382a10a54bd9bfe"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.7212-ko.1/magpie-cli-darwin-amd64"
      sha256 "f7f751d39f64db2a162694680554635c14c3ed6ef5da137b16e512c6ffdb4fcf"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.7212-ko.1/magpie-cli-linux-arm64"
      sha256 "1dadcd68c075073131112b74750c5ae1023d500b78c4bd5e72ff7c5c4d1a80b5"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.7212-ko.1/magpie-cli-linux-amd64"
      sha256 "6bcab19af79b522ad8fc0012f0d307cfdb8d5cec1e9df2b11f360fdb68485250"
    end
  end

  def install
    bin.install Dir["magpie-cli-*"].first => "magpie"
  end

  test do
    assert_match "magpie #{version}", shell_output("#{bin}/magpie --version")
  end
end
