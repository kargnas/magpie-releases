class Magpie < Formula
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"
  version "0.1.6133-ko.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6133-ko.1/magpie-cli-darwin-arm64"
      sha256 "1145f507fcdaa0976e19248d202206e7b05c6e20ef2c0221b6b05fbe872fe833"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6133-ko.1/magpie-cli-darwin-amd64"
      sha256 "2d7e168918074edbabeb814a57fa41c7db51a00bf32a05c89a096267cc227731"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6133-ko.1/magpie-cli-linux-arm64"
      sha256 "02d589ea7a64df608833483ba8691ef670048d66cc125a75b8ad3916bfe284d5"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6133-ko.1/magpie-cli-linux-amd64"
      sha256 "20387708e9a09af0f6bc3450aaf3ee9933aab6bc86abca430c68f8a179ca03f1"
    end
  end

  def install
    bin.install Dir["magpie-cli-*"].first => "magpie"
  end

  test do
    assert_match "magpie #{version}", shell_output("#{bin}/magpie --version")
  end
end
