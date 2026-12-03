class Anastroctl < Formula
  desc "Command-line client for Anastro clusters"
  homepage "https://anastro.dev"
  version "0.0.3"
  license "AGPL-3.0-or-later"

  on_macos do
    on_arm do
      url "https://github.com/leftshiftlabs/anastro/releases/download/v0.0.3/anastroctl-0.0.3-aarch64-apple-darwin.tar.gz"
      sha256 "396e410b1cdf27eb3fb554e1cbefc8e13a757a3bc45639a418f6b4829bb35285"
    end
    on_intel do
      url "https://github.com/leftshiftlabs/anastro/releases/download/v0.0.3/anastroctl-0.0.3-x86_64-apple-darwin.tar.gz"
      sha256 "bf61b39d85bb64ac668587b8de1c0fbe1b051e49b306d6d21ef106aeb3b3eab1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/leftshiftlabs/anastro/releases/download/v0.0.3/anastroctl-0.0.3-aarch64-unknown-linux-musl.tar.gz"
      sha256 "a91ef39c9a63893a9d67b2967631e306b28d10267f6076333b660cbd55156893"
    end
    on_intel do
      url "https://github.com/leftshiftlabs/anastro/releases/download/v0.0.3/anastroctl-0.0.3-x86_64-unknown-linux-musl.tar.gz"
      sha256 "1ea5c35505ec6f4340a7c8ad5c55f463b3a9458de91d5543dbbfb9f2e0df914d"
    end
  end

  def install
    bin.install "anastroctl"
  end

  test do
    assert_equal "anastroctl #{version}", shell_output("#{bin}/anastroctl --version").strip
  end
end
