# Tonkeeper iOS — personal build workspace

This repository is a personal build/extension workspace for the official
[Tonkeeper iOS source](https://github.com/tonkeeper/ios).

The upstream project is licensed under GPL-3.0. Keep its license and notices
with any redistributed derivative. This workspace does not claim to be an
official Tonkeeper release.

## Build

Open **Actions → Build Tonkeeper IPA → Run workflow**.

The workflow checks out the official upstream source and attempts an unsigned
iOS device build on a GitHub-hosted macOS runner. The resulting IPA is unsigned;
install it only after signing it with a certificate you control (for example,
through Feather).

## Planned extension

Larp-style local demo features will be kept separate from verified wallet
assets. Simulated balances/history must be visibly labelled as demo data and
must never be presented as real on-chain holdings or transactions.
