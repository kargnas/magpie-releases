class Magpie < Formula
  desc "Korean build of magpie: pick the model each AI coding agent uses"
  homepage "https://github.com/kargnas/magpie"
  version "0.1.6465-ko.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6465-ko.1/magpie-cli-darwin-arm64"
      sha256 "3cb0029158d4a8c9b1ad9a499e275a22d3ece781ce63054b98c179e681d7f8ad"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6465-ko.1/magpie-cli-darwin-amd64"
      sha256 "6e7ebd4c47819aae01505df7dd494c0334d76a5eb8668d551db84700c3e7519c"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6465-ko.1/magpie-cli-linux-arm64"
      sha256 "815d9df37b8b03d48db0397bc0d7e5f84722c3b69e8536948dba7d3d536d840b"
    end
    on_intel do
      url "https://github.com/kargnas/magpie-releases/releases/download/v0.1.6465-ko.1/magpie-cli-linux-amd64"
      sha256 "c01b3a7c7f2dbdd317e4e5fc5e5df8a4ff7cbdef07b3d909ec2b7db163789c33"
    end
  end

  def install
    bin.install Dir["magpie-cli-*"].first => "magpie"
  end

  test do
    assert_match "magpie #{version}", shell_output("#{bin}/magpie --version")
  end
end
