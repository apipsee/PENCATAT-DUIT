import SwiftUI

struct StatisticsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    let month: Date
    let transactions: [Transaction]

    private var palette: Palette { Palette(dark: colorScheme == .dark) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Statistik \(Money.monthLabel(month))")
                        .font(.custom("Righteous-Regular", size: 20))
                        .foregroundStyle(palette.ink)

                    statsSection(title: "Pengeluaran", type: .expense, color: palette.expense)
                    statsSection(title: "Pemasukan", type: .income, color: palette.income)
                }
                .padding(24)
                .frame(maxWidth: 375)
                .frame(maxWidth: .infinity)
            }
            .scrollContentBackground(.hidden)
            .background(
                LinearGradient(colors: [palette.backgroundTop, palette.backgroundBottom],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
            )
            .navigationTitle("Statistik")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("TUTUP") { dismiss() }
                }
            }
        }
        .tint(palette.purple)
    }

    private func statsSection(title: String, type: TransactionType, color: Color) -> some View {
        let items = transactions.filter { $0.type == type }
        let total = items.reduce(Int64(0)) { $0 + $1.amount }
        let grouped = Dictionary(grouping: items, by: \.category)
        let rows = grouped.map { CategoryTotal(category: $0.key, amount: $0.value.reduce(Int64(0)) { $0 + $1.amount }) }
            .sorted { $0.amount > $1.amount }
        let maximum = rows.map(\.amount).max() ?? 0

        return VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(color)
            Text(Money.rupiah(total))
                .font(.custom("Righteous-Regular", size: 24))
                .foregroundStyle(palette.ink)

            if rows.isEmpty {
                Text("Belum ada \(title.lowercased()) bulan ini.")
                    .font(.system(size: 14))
                    .foregroundStyle(palette.muted)
                    .padding(.vertical, 8)
            } else {
                ForEach(rows) { row in
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(row.category)
                                .foregroundStyle(palette.ink)
                            Spacer()
                            Text(Money.rupiah(row.amount))
                                .foregroundStyle(palette.ink)
                                .fontWeight(.semibold)
                        }
                        .font(.system(size: 14))

                        ProgressView(value: maximum == 0 ? 0 : Double(row.amount) / Double(maximum))
                            .tint(color)
                            .frame(height: 8)
                    }
                    .padding(.top, 6)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(palette.control, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(palette.stroke, lineWidth: 1)
        )
    }
}

private struct CategoryTotal: Identifiable {
    let id = UUID()
    let category: String
    let amount: Int64
}
