# LarpKeeper 5.0 APK — observed implementation notes

APK inspected: `larpkeeper 5.0(1).apk` (user-provided, 98,507,163 bytes).

These notes describe identifiers and strings present in the APK's DEX files. They are reverse-engineering observations, not a claim that every code path has been dynamically tested.

## Confirmed Larp-specific components

### UI and entry point
- `LarpMenus.kt` contains composables/functions including `LarpHubMenu`, `LarpCustomTokenMenu`, `LarpCollectibleMenu`, `LarpTokenCatalog`, `LarpTransactionMenu`, `LarpAddressEditor`, and `LarpAmountEditor`.
- `LarpCustomTokenScreen` and `LarpNftScreen` are dedicated screens.
- The APK contains a settings long-press callback named `onSettingsLongClick` / `setOnSettingsLongClick`, and a `WalletTopBarSwitch` with an `onLongClick` callback. This matches the reported long-press-on-gear entry gesture.

### Simulated token/account data
The DEX contains `com.tonapps.wallet.data.token.LarpSim` and methods/logic names for:
- `registerCurrency`, `createCustomCoin`, `setAmount`, `adjust`, `debitToken`, `remove`;
- `saveCustomCoins`, `saveAdjustments`, `saveStakes`;
- parsing holdings and identifying simulated tokens.

This indicates a local simulation layer for custom assets and balances. It must remain clearly marked as demo/simulated data in an iOS recreation and must never be confused with real on-chain wallet balances or real transactions.

### NFT / Fragment support
The DEX contains `com.tonapps.wallet.data.collectibles.LarpNft` and `LarpNftScreen`, including add/remove/hide/unhide operations and metadata enrichment paths.
Observed URL prefixes:
- `https://nft.fragment.com/gift/`
- `https://nft.fragment.com/number/`
- `https://nft.fragment.com/username/`

The APK also contains `LarpNftScreen.fetchOpenGraph`, `loadRemoteItems`, and `addCollectible` code paths.

### Local history
The DEX contains `com.tonapps.wallet.data.events.LarpHistory` and `LarpHistoryEvents.kt`, with local record/event mapping and clearing logic. The observed paths include receive-token records and event categories for NFT, staking, and swaps.

## iOS implementation plan

1. Add a long-press gesture to the existing settings/gear control, without changing its normal tap action.
2. Present a clearly labelled **Demo tools** hub.
3. Implement custom token entries and simulated balances in isolated local storage, not the live wallet asset/balance database.
4. Implement Fragment NFT/collectible preview and local add/remove/hide state.
5. Implement a separate demo activity/history feed; never inject fabricated records into the real transaction history.
6. Add tests proving demo balances/history cannot affect real wallet balances, transaction signing, or on-chain operations.

## Safety and product boundaries

- No private keys, seed phrases, signing flows, or real transaction submission are needed for these features.
- Never create fake blockchain confirmations or imply that a simulated balance is spendable.
- Preserve upstream Tonkeeper attribution/licensing and keep derivative changes clearly separated from official releases.
