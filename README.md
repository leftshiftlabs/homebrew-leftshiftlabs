# Left Shift Labs Homebrew tap

```sh
brew install leftshiftlabs/leftshiftlabs/anastro
```

Installs `anastroctl`, the command-line client for [Anastro](https://anastro.dev), on macOS
(Apple silicon and Intel) and Linux (x86_64 and aarch64).

`Formula/anastro.rb` is generated. Every hour, [`update`](.github/workflows/update.yml) runs
[`scripts/update-anastro.sh`](scripts/update-anastro.sh), which finds the newest
[leftshiftlabs/anastro release](https://github.com/leftshiftlabs/anastro/releases), checks each
`anastroctl` archive's build provenance attestation against that repo's release workflow and tag,
and points the formula at the archives. Run the workflow by hand to pick up a release right away.
