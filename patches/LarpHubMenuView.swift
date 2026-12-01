import SwiftUI

private struct LarpDemoToken: Codable, Identifiable {
    var id = UUID()
    var name: String
    var symbol: String
    var address: String
    var decimals: Int
    var amount: String
}

private struct LarpDemoCollectible: Codable, Identifiable {
    var id = UUID()
    var title: String
    var url: String
    var isHidden = false
}

private struct LarpDemoEvent: Codable, Identifiable {
    var id = UUID()
    var title: String
    var date = Date()
}

@MainActor
private final class LarpDemoStore: ObservableObject {
    @Published private(set) var tokens: [LarpDemoToken] = []
    @Published private(set) var collectibles: [LarpDemoCollectible] = []
    @Published private(set) var events: [LarpDemoEvent] = []

    private let defaults = UserDefaults.standard
    private let tokenKey = "com.xy.larpdemo.tokens.v1"
    private let collectibleKey = "com.xy.larpdemo.collectibles.v1"
    private let eventKey = "com.xy.larpdemo.events.v1"

    init() {
        tokens = decode([LarpDemoToken].self, key: tokenKey)
        collectibles = decode([LarpDemoCollectible].self, key: collectibleKey)
        events = decode([LarpDemoEvent].self, key: eventKey)
    }

    func addToken(name: String, symbol: String, address: String, decimals: Int, amount: String) {
        let token = LarpDemoToken(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            symbol: symbol.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
            address: address.trimmingCharacters(in: .whitespacesAndNewlines),
            decimals: decimals,
            amount: amount
        )
        tokens.append(token)
        save(tokens, key: tokenKey)
        addEvent("Добавлен demo-токен \(token.symbol)")
    }

    func adjust(_ token: LarpDemoToken, by delta: Decimal) {
        guard let index = tokens.firstIndex(where: { $0.id == token.id }) else { return }
        let current = Decimal(string: tokens[index].amount) ?? 0
        tokens[index].amount = NSDecimalNumber(decimal: max(0, current + delta)).stringValue
        save(tokens, key: tokenKey)
        addEvent("\(delta >= 0 ? "Начислено" : "Списано") \(NSDecimalNumber(decimal: abs(delta)).stringValue) \(token.symbol)")
    }

    func remove(_ token: LarpDemoToken) {
        tokens.removeAll { $0.id == token.id }
        save(tokens, key: tokenKey)
        addEvent("Удалён demo-токен \(token.symbol)")
    }

    func addCollectible(url: URL) {
        guard let component = url.pathComponents.last, component != "/" else { return }
        let title = component.replacingOccurrences(of: ".webp", with: "")
        guard !collectibles.contains(where: { $0.url == url.absoluteString }) else { return }
        collectibles.append(LarpDemoCollectible(title: title, url: url.absoluteString))
        save(collectibles, key: collectibleKey)
        addEvent("Добавлен demo NFT: \(title)")
    }

    func toggleHidden(_ item: LarpDemoCollectible) {
        guard let index = collectibles.firstIndex(where: { $0.id == item.id }) else { return }
        collectibles[index].isHidden.toggle()
        save(collectibles, key: collectibleKey)
    }

    func remove(_ item: LarpDemoCollectible) {
        collectibles.removeAll { $0.id == item.id }
        save(collectibles, key: collectibleKey)
        addEvent("Удалён demo NFT: \(item.title)")
    }

    func clearHistory() {
        events.removeAll()
        save(events, key: eventKey)
    }

    private func addEvent(_ title: String) {
        events.insert(LarpDemoEvent(title: title), at: 0)
        events = Array(events.prefix(100))
        save(events, key: eventKey)
    }

    private func decode<T: Decodable>(_ type: T.Type, key: String) -> T {
        guard let data = defaults.data(forKey: key),
              let value = try? JSONDecoder().decode(type, from: data)
        else { return (try? JSONDecoder().decode(type, from: Data())) ?? ( [] as! T ) }
        return value
    }

    private func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}

struct LarpHubMenuView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var store = LarpDemoStore()
    @State private var selectedTab = 0
    @State private var showsAddToken = false
    @State private var showsAddNFT = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Text("Демо-данные хранятся отдельно и не меняют реальные активы кошелька.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                Picker("Раздел", selection: $selectedTab) {
                    Text("Токены").tag(0)
                    Text("NFT").tag(1)
                    Text("История").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                Group {
                    if selectedTab == 0 { tokenList }
                    else if selectedTab == 1 { collectibleList }
                    else { historyList }
                }
            }
            .navigationTitle("LarpKeeper • Demo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Закрыть") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedTab == 0 {
                        Button { showsAddToken = true } label: { Image(systemName: "plus") }
                    } else if selectedTab == 1 {
                        Button { showsAddNFT = true } label: { Image(systemName: "plus") }
                    } else {
                        Button("Очистить") { store.clearHistory() }
                    }
                }
            }
            .sheet(isPresented: $showsAddToken) {
                LarpAddTokenView { name, symbol, address, decimals, amount in
                    store.addToken(name: name, symbol: symbol, address: address, decimals: decimals, amount: amount)
                }
            }
            .sheet(isPresented: $showsAddNFT) {
                LarpAddNFTView { url in store.addCollectible(url: url) }
            }
        }
        .navigationViewStyle(.stack)
    }

    private var tokenList: some View {
        List {
            if store.tokens.isEmpty {
                ContentUnavailableView("Нет demo-токенов", systemImage: "bitcoinsign.circle", description: Text("Нажми +, чтобы добавить тестовый токен."))
            }
            ForEach(store.tokens) { token in
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text(token.name).font(.headline)
                        Spacer()
                        Text(token.symbol).font(.subheadline).foregroundColor(.secondary)
                    }
                    Text("Demo-баланс: \(token.amount)")
                        .font(.system(.body, design: .rounded).monospacedDigit())
                    Text(token.address.isEmpty ? "Локальный токен" : token.address)
                        .font(.caption2).foregroundColor(.secondary).lineLimit(1)
                    HStack {
                        Button("+1") { store.adjust(token, by: 1) }
                        Button("+100") { store.adjust(token, by: 100) }
                        Button("−1") { store.adjust(token, by: -1) }
                        Spacer()
                        Button(role: .destructive) { store.remove(token) } label: { Image(systemName: "trash") }
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.vertical, 4)
            }
        }
        .listStyle(.insetGrouped)
    }

    private var collectibleList: some View {
        List {
            if store.collectibles.isEmpty {
                ContentUnavailableView("Нет demo NFT", systemImage: "photo.on.rectangle", description: Text("Добавь ссылку на nft.fragment.com."))
            }
            ForEach(store.collectibles.filter { !$0.isHidden }) { item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title).font(.headline)
                    Text(item.url).font(.caption2).foregroundColor(.secondary).lineLimit(2)
                    HStack {
                        Button("Скрыть") { store.toggleHidden(item) }
                        Spacer()
                        Button(role: .destructive) { store.remove(item) } label: { Image(systemName: "trash") }
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.vertical, 4)
            }
            Section("Скрытые") {
                ForEach(store.collectibles.filter { $0.isHidden }) { item in
                    HStack {
                        Text(item.title)
                        Spacer()
                        Button("Показать") { store.toggleHidden(item) }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var historyList: some View {
        List {
            if store.events.isEmpty {
                ContentUnavailableView("История пуста", systemImage: "clock", description: Text("Действия с demo-данными появятся здесь."))
            }
            ForEach(store.events) { event in
                VStack(alignment: .leading, spacing: 4) {
                    Text(event.title)
                    Text(event.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption).foregroundColor(.secondary)
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

private struct LarpAddTokenView: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (String, String, String, Int, String) -> Void
    @State private var name = ""
    @State private var symbol = ""
    @State private var address = ""
    @State private var decimals = "9"
    @State private var amount = "1000"

    var body: some View {
        NavigationView {
            Form {
                Section("Параметры токена") {
                    TextField("Название", text: $name)
                    TextField("Тикер", text: $symbol).textInputAutocapitalization(.characters)
                    TextField("Адрес контракта (необязательно)", text: $address)
                    TextField("Decimals", text: $decimals).keyboardType(.numberPad)
                    TextField("Начальный demo-баланс", text: $amount).keyboardType(.decimalPad)
                }
                Section {
                    Text("Токен будет виден только в этом demo-разделе. Он не появится в настоящем портфеле.")
                        .font(.footnote).foregroundColor(.secondary)
                }
            }
            .navigationTitle("Новый demo-токен")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        onSave(name, symbol, address, Int(decimals) ?? 9, amount)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty ||
                              symbol.trimmingCharacters(in: .whitespaces).isEmpty ||
                              Decimal(string: amount) == nil)
                }
            }
        }
    }
}

private struct LarpAddNFTView: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (URL) -> Void
    @State private var link = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Ссылка Fragment") {
                    TextField("https://nft.fragment.com/…", text: $link)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section {
                    Text("Поддерживаются ссылки на gift, number и username. Добавляется локальная карточка без подтверждения владения NFT.")
                        .font(.footnote).foregroundColor(.secondary)
                }
            }
            .navigationTitle("Добавить demo NFT")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Добавить") {
                        if let url = URL(string: link), isFragmentURL(url) {
                            onSave(url)
                            dismiss()
                        }
                    }
                    .disabled(!isFragmentURL(URL(string: link)))
                }
            }
        }
    }

    private func isFragmentURL(_ url: URL?) -> Bool {
        guard let url, url.scheme == "https", url.host == "nft.fragment.com" else { return false }
        return ["/gift/", "/number/", "/username/"].contains { url.path.hasPrefix($0) }
    }
}
