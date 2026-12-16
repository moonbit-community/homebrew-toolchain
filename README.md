# MoonBit for Homebrew

Experimental community tap for Apple Silicon Macs. Linux x86_64 builds are also packaged but have not been tested here. For the official installer, see [MoonBit downloads](https://www.moonbitlang.com/download/).

## Install

```sh
brew tap moonbit-community/toolchain
brew install moonbit-community/toolchain/moonbit
moon version --all
brew test moonbit-community/toolchain/moonbit
```

If Homebrew asks for trust, review the [formula](Formula/moonbit.rb), then run `brew trust --formula moonbit-community/toolchain/moonbit` and retry. Use the corresponding formula name for nightly.

The default formula pins a release from the upstream `latest` channel, which may be a release candidate. If another installation takes precedence, check `command -v moon` and use `"$(brew --prefix moonbit-community/toolchain/moonbit)/bin/moon"` explicitly.

## Try nightly alongside the default toolchain

```sh
brew install moonbit-community/toolchain/moonbit-nightly
brew test moonbit-community/toolchain/moonbit-nightly
nightly="$(brew --prefix moonbit-community/toolchain/moonbit-nightly)"
PATH="$nightly/bin:$PATH" moon version --all
```

Nightly is keg-only: it does not replace `moon` on your PATH. To use it for a project, prefix your project commands with the same `PATH` assignment. Both formula tests compile and run a small program.

## Update

```sh
brew update
brew upgrade moonbit-community/toolchain/moonbit
```

For nightly, use `brew upgrade moonbit-community/toolchain/moonbit-nightly`. The [scheduled updater](script/update-nightly.sh) checks for new nightly builds. Release updates are reviewed separately. Use Homebrew, not `moon upgrade`, to update these installations.
