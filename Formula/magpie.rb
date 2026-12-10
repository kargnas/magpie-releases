class Magpie < Formula
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"
  version "0.1.6059-ko.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6059-ko.1/magpie-cli-darwin-arm64"
      sha256 "941866fd74a4cb5a35289463ad3625129d4cb44cbc1604aa6c704e4f39969a84"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6059-ko.1/magpie-cli-darwin-amd64"
      sha256 "c6433f16b71eb6de376521dc3b5eb8c99858ca3a35ee62c71f934d73a9e473ef"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6059-ko.1/magpie-cli-linux-arm64"
      sha256 "a5d232bf3fc180cf10dc17bce8eeec62ab57fa8d0fbd786043d126af6c9fc1d7"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6059-ko.1/magpie-cli-linux-amd64"
      sha256 "a1841c0cbf1c9d14b0d7e70c5e4b9b6d656c5c619fed83c4b04c00a0e1a89930"
    end
  end

  def install
    bin.install Dir["magpie-cli-*"].first => "magpie"
  end

  test do
    assert_match "magpie #{version}", shell_output("#{bin}/magpie --version")
  end
end
