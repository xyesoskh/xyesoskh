# Tonkeeper iOS — personal LarpKeeper port workspace

This repository contains a small, isolated iOS extension layer for the official
[Tonkeeper iOS source](https://github.com/tonkeeper/ios). It does not contain a
copy of upstream source; the build workflow checks out upstream and applies the
patches from this repository.

The upstream project is licensed under GPL-3.0. Preserve its license and notices
when redistributing a derivative. This is an unofficial personal build.

## Current implementation

- Long-press the wallet settings gear to open the **LarpKeeper • Demo** hub.
- Create local demo tokens with a name, ticker, optional contract address,
  decimals and an initial demo balance.
- Adjust or remove demo balances.
- Add, hide, unhide and remove local NFT cards from supported
  `nft.fragment.com` gift, number and username links.
- Keep a separate local demo activity feed.

All demo records are stored in their own UserDefaults keys. They are not injected
into the real wallet portfolio, transaction history, signing flow or blockchain.

## Build

Open **Actions → Build Tonkeeper LarpKeeper IPA** and inspect the latest run.
The workflow builds an unsigned IPA on a GitHub-hosted macOS runner. A placeholder
Firebase plist is used only to get through the build phase; Firebase-backed
services such as push notifications and remote configuration are not configured.

The IPA must be signed with a certificate and provisioning profile you control
before installation (for example, with Feather). It is not signed by Tonkeeper
or OpenAI.
