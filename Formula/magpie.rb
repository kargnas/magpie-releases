class Magpie < Formula
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"
  version "0.1.6366-ko.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6366-ko.1/magpie-cli-darwin-arm64"
      sha256 "0d18a1f68b586d2e7b104f5ecfc314abcad4816172fa8e932a8544b1e8c701e8"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6366-ko.1/magpie-cli-darwin-amd64"
      sha256 "dc51668eea1320f087766adb358f79a48c6b975eeb3e78c8fb314fb51e5a4292"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6366-ko.1/magpie-cli-linux-arm64"
      sha256 "1f5f89d0970d857a4c27308a4311316cfd01e5c372c5c8bd4bcc9b4ec0d77c8c"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6366-ko.1/magpie-cli-linux-amd64"
      sha256 "c1471e9ab61644ce3de073d194ada5db906aa03e5d68a5467746203da218d0c1"
    end
  end

  def install
    bin.install Dir["magpie-cli-*"].first => "magpie"
  end

  test do
    assert_match "magpie #{version}", shell_output("#{bin}/magpie --version")
  end
end
