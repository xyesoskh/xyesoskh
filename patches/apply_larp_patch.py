from pathlib import Path

root = Path("tonkeeper-ios")
topbar = root / "LocalPackages/App/Sources/App/WalletModule/Modules/WalletContainer/Views/WalletContainerTopBarView.swift"
source = Path("patches/LarpHubMenuView.swift")
target = root / "LocalPackages/App/Sources/App/WalletModule/Modules/WalletContainer/Views/LarpHubMenuView.swift"

text = topbar.read_text()
state_line = "    @ObservedObject var state: WalletContainerTopBarState\n"
if "showsLarpDemoMenu" not in text:
    if text.count(state_line) != 1:
        raise SystemExit("Could not locate top-bar state declaration exactly once")
    text = text.replace(state_line, state_line + "    @State private var showsLarpDemoMenu = false\n", 1)

gesture_anchor = '                .accessibilityIdentifier("wallet_settings")\n'
gesture = gesture_anchor + '''                .simultaneousGesture(
                    LongPressGesture(minimumDuration: 0.7)
                        .onEnded { _ in showsLarpDemoMenu = true }
                )
'''
if "LongPressGesture(minimumDuration: 0.7)" not in text:
    if text.count(gesture_anchor) != 1:
        raise SystemExit("Could not locate settings button exactly once")
    text = text.replace(gesture_anchor, gesture, 1)

sheet_anchor = '''        .overlay(alignment: .bottom) {
            if !state.isSeparatorHidden {
                TKColor.separatorCommon
                    .frame(height: TKUIKit.Constants.separatorWidth)
            }
        }
'''
sheet = sheet_anchor + '''        .sheet(isPresented: $showsLarpDemoMenu) {
            LarpHubMenuView()
        }
'''
if ".sheet(isPresented: $showsLarpDemoMenu)" not in text:
    if text.count(sheet_anchor) != 1:
        raise SystemExit("Could not locate top-bar overlay exactly once")
    text = text.replace(sheet_anchor, sheet, 1)

topbar.write_text(text)
target.write_text(source.read_text())
print("Applied LarpKeeper demo hub and settings long-press gesture.")
