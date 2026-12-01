# Left Shift Labs Homebrew tap

```sh
brew install leftshiftlabs/leftshiftlabs/anastroctl               # the CLI, macOS and Linux
brew install --cask leftshiftlabs/leftshiftlabs/anastro-desktop   # the desktop app, macOS
```

`anastroctl` is the command-line client for [Anastro](https://anastro.dev). It runs on
macOS (Apple silicon and Intel) and Linux (x86_64 and aarch64). `anastro-desktop` installs the
signed and notarized Anastro desktop app.

`Formula/anastroctl.rb` and `Casks/anastro-desktop.rb` are generated. Every hour, [`update`](.github/workflows/update.yml) runs
[`scripts/update.sh`](scripts/update.sh), which finds the newest
[leftshiftlabs/anastro release](https://github.com/leftshiftlabs/anastro/releases), checks each
release file's build provenance attestation against that repo's release workflow and tag,
and points the formula and cask at them. Run the workflow by hand to pick up a release right away.
