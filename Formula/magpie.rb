class Magpie < Formula
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"
  version "0.1.6250-ko.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6250-ko.1/magpie-cli-darwin-arm64"
      sha256 "57886d369fbf8e3063015125d530451adcc6b44db132508afedfdf30e7d29401"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6250-ko.1/magpie-cli-darwin-amd64"
      sha256 "9d96ef8953cf0d554a9b9a14601e539824cfe3c55ee995beeeb323d6477b3bcd"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6250-ko.1/magpie-cli-linux-arm64"
      sha256 "355420635c37b1de4eae3b5b05c953455a4ba0aeb87b6835c6fa8b24adb11670"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6250-ko.1/magpie-cli-linux-amd64"
      sha256 "77adb0823241fc8b80ed17ef8e1da1ed1d12d2f23fe563d09e73710cf192364d"
    end
  end

  def install
    bin.install Dir["magpie-cli-*"].first => "magpie"
  end

  test do
    assert_match "magpie #{version}", shell_output("#{bin}/magpie --version")
  end
end
