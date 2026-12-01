#!/usr/bin/env bash
# Points Formula/anastro.rb at the newest leftshiftlabs/anastro release that
# ships anastroctl archives. Every archive must carry a build provenance
# attestation from that repo's release workflow at the release's tag, so the
# formula only ever installs binaries the release workflow built.
set -euo pipefail
upstream=leftshiftlabs/anastro
targets=(aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-musl x86_64-unknown-linux-musl)
formula=Formula/anastro.rb

tag=$(gh release view --repo "$upstream" --json tagName --jq .tagName)
version=${tag#v}
if ! [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "latest release $tag is not vMAJOR.MINOR.PATCH" >&2
  exit 1
fi
if [ -f "$formula" ] && grep -qx "  version \"$version\"" "$formula"; then
  echo "$formula is already at $version"
  exit 0
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
declare -A sha
for target in "${targets[@]}"; do
  name=anastroctl-$version-$target.tar.gz
  if ! gh release download "$tag" --repo "$upstream" --pattern "$name" --dir "$work"; then
    echo "$tag has no $name; leaving $formula alone" >&2
    exit 0
  fi
  gh attestation verify "$work/$name" --repo "$upstream" \
    --signer-workflow "$upstream/.github/workflows/release.yml" \
    --source-ref "refs/tags/$tag" >/dev/null
  sha[$target]=$(sha256sum "$work/$name" | cut -d' ' -f1)
done

url="https://github.com/$upstream/releases/download/$tag/anastroctl-$version"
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
