#!/usr/bin/env bash
# Points Formula/anastro.rb (anastroctl) and Casks/anastro-desktop.rb (the
# desktop app) at the newest leftshiftlabs/anastro release that ships their
# files. Every file must carry a build provenance attestation from that repo's
# release workflow at the release's tag, so the tap only ever installs what
# the release workflow built.
set -euo pipefail
shopt -s inherit_errexit
upstream=leftshiftlabs/anastro
formula=Formula/anastro.rb
cask=Casks/anastro-desktop.rb

tag=$(gh release view --repo "$upstream" --json tagName --jq .tagName)
version=${tag#v}
if ! [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "latest release $tag is not vMAJOR.MINOR.PATCH" >&2
  exit 1
fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Prints the SHA-256 of release asset $1 after checking its attestation, or
# nothing if the release doesn't have it.
verified_sha256() {
  if ! gh release download "$tag" --repo "$upstream" --pattern "$1" --dir "$work"; then
    return 0
  fi
  gh attestation verify "$work/$1" --repo "$upstream" \
    --signer-workflow "$upstream/.github/workflows/release.yml" \
    --source-ref "refs/tags/$tag" >/dev/null
  sha256sum "$work/$1" | cut -d' ' -f1
}

current() {
  [ -f "$1" ] && grep -qx "  version \"$version\"" "$1"
}

update_formula() {
  local target
  local -A sha
  for target in aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-musl x86_64-unknown-linux-musl; do
    sha[$target]=$(verified_sha256 "anastroctl-$version-$target.tar.gz")
    if [ -z "${sha[$target]}" ]; then
      echo "$tag has no anastroctl-$version-$target.tar.gz; leaving $formula alone" >&2
      return 0
    fi
  done
  local url="https://github.com/$upstream/releases/download/$tag/anastroctl-$version"
  cat >"$formula" <<RUBY
class Anastro < Formula
  desc "Command-line client for Anastro clusters"
  homepage "https://anastro.dev"
  version "$version"
  license "AGPL-3.0-or-later"

  on_macos do
    on_arm do
      url "$url-aarch64-apple-darwin.tar.gz"
      sha256 "${sha[aarch64-apple-darwin]}"
    end
    on_intel do
      url "$url-x86_64-apple-darwin.tar.gz"
      sha256 "${sha[x86_64-apple-darwin]}"
    end
  end

  on_linux do
    on_arm do
      url "$url-aarch64-unknown-linux-musl.tar.gz"
      sha256 "${sha[aarch64-unknown-linux-musl]}"
    end
    on_intel do
      url "$url-x86_64-unknown-linux-musl.tar.gz"
      sha256 "${sha[x86_64-unknown-linux-musl]}"
    end
  end

  def install
    bin.install "anastroctl"
  end

  test do
    assert_equal "anastroctl #{version}", shell_output("#{bin}/anastroctl --version").strip
  end
end
RUBY
  echo "updated $formula to $version"
}

update_cask() {
  local name=anastro-desktop-$version-universal-apple-darwin.dmg sha
  sha=$(verified_sha256 "$name")
  if [ -z "$sha" ]; then
    echo "$tag has no $name; leaving $cask alone" >&2
    return 0
  fi
  cat >"$cask" <<RUBY
cask "anastro-desktop" do
  version "$version"
  sha256 "$sha"

  url "https://github.com/$upstream/releases/download/v#{version}/anastro-desktop-#{version}-universal-apple-darwin.dmg"
  name "Anastro"
  desc "Desktop app for Anastro clusters"
  homepage "https://anastro.dev"

  depends_on macos: ">= :ventura"

  app "Anastro.app"

  zap trash: [
    "~/Library/Caches/com.leftshift.anastro",
    "~/Library/Saved Application State/com.leftshift.anastro.savedState",
    "~/Library/WebKit/com.leftshift.anastro",
  ]
end
RUBY
  echo "updated $cask to $version"
}

if current "$formula"; then echo "$formula is already at $version"; else update_formula; fi
if current "$cask"; then echo "$cask is already at $version"; else update_cask; fi
