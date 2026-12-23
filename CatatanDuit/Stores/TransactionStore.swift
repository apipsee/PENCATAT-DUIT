import Foundation
import Combine

@MainActor
final class TransactionStore: ObservableObject {
    @Published private(set) var transactions: [Transaction] = []
    @Published var isDarkMode: Bool {
        didSet { UserDefaults.standard.set(isDarkMode, forKey: "darkMode") }
    }

    init() {
        let defaults = UserDefaults.standard
        self.isDarkMode = defaults.object(forKey: "darkMode") as? Bool ?? true
        if let data = try? Data(contentsOf: Self.fileURL),
           let saved = try? JSONDecoder().decode([Transaction].self, from: data) {
            self.transactions = saved
        }
    }

    private static var fileURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("transactions.json")
    }

    func save(_ transaction: Transaction) {
        if let index = transactions.firstIndex(where: { $0.id == transaction.id }) {
            transactions[index] = transaction
        } else {
            transactions.append(transaction)
        }
        transactions.sort { $0.date > $1.date }
        persist()
    }

    func delete(id: UUID) {
        transactions.removeAll { $0.id == id }
        persist()
    }

    private func persist() {
        do {
            try FileManager.default.createDirectory(at: Self.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(transactions)
            try data.write(to: Self.fileURL, options: .atomic)
        } catch {
            // ponytail: keep the in-memory data usable; add user-visible persistence errors if needed.
        }
    }
}
