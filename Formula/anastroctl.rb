class Anastroctl < Formula
  desc "Command-line client for Anastro clusters"
  homepage "https://anastro.dev"
  version "0.0.2"
  license "AGPL-3.0-or-later"

  on_macos do
    on_arm do
      url "https://github.com/leftshiftlabs/anastro/releases/download/v0.0.2/anastroctl-0.0.2-aarch64-apple-darwin.tar.gz"
      sha256 "1cec3e0554dac6e8729961c4c2f77f681fe0068cbb75ffb9bdef4503098fdaef"
    end
    on_intel do
      url "https://github.com/leftshiftlabs/anastro/releases/download/v0.0.2/anastroctl-0.0.2-x86_64-apple-darwin.tar.gz"
      sha256 "a0bd9136515a8a6d63765d1fb85f7f79f4fe344d37fb4424a55354d10acd7e88"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/leftshiftlabs/anastro/releases/download/v0.0.2/anastroctl-0.0.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "42f6f9460b4c5b2b9b12cbd36559fb6dd931abde16fdeee3e5d2a2e3061504a4"
    end
    on_intel do
      url "https://github.com/leftshiftlabs/anastro/releases/download/v0.0.2/anastroctl-0.0.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "6e5eb47cc43fa9330224d576d1fe92e056ec5783adbb6ccc396bbce3784c88b2"
    end
  end

  def install
    bin.install "anastroctl"
  end

  test do
    assert_equal "anastroctl #{version}", shell_output("#{bin}/anastroctl --version").strip
  end
end
