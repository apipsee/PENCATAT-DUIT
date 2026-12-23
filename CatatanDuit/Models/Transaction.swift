import Foundation

enum TransactionType: String, Codable, CaseIterable, Identifiable, Hashable {
    case expense, income

    var id: String { rawValue }

    var title: String {
        switch self {
        case .expense: return "Pengeluaran"
        case .income: return "Pemasukan"
        }
    }

    var categories: [String] {
        switch self {
        case .expense:
            return ["Makanan", "Transportasi", "Belanja", "Tagihan", "Hiburan", "Kesehatan", "Pendidikan", "Lainnya"]
        case .income:
            return ["Gaji", "Bonus", "Lainnya"]
        }
    }
}

struct Transaction: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var amount: Int64
    var type: TransactionType
    var category: String
    var date: Date
    var note: String
}

enum Money {
    static func rupiah(_ amount: Int64, signed: Bool = false) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        let number = formatter.string(from: NSNumber(value: abs(amount))) ?? String(amount)
        let sign = amount < 0 ? "−" : (signed && amount > 0 ? "+" : "")
        return sign + "Rp" + number
    }

    static func monthLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date).capitalized
    }

    static func dateLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: date)
    }
}
