import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: TransactionStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedMonth = Date()
    @State private var filter: TransactionType?
    @State private var editorTransaction: Transaction?
    @State private var showingEditor = false
    @State private var showingStats = false
    @State private var showingMenu = false
    @State private var transactionToDelete: Transaction?

    private var palette: Palette { Palette(dark: colorScheme == .dark) }
    private var calendar: Calendar { .current }

    private var monthlyTransactions: [Transaction] {
        store.transactions.filter { calendar.isDate($0.date, equalTo: selectedMonth, toGranularity: .month) }
    }

    private var visibleTransactions: [Transaction] {
        monthlyTransactions
            .filter { filter == nil || $0.type == filter }
            .sorted { $0.date > $1.date }
    }

    private var expenseTotal: Int64 {
        monthlyTransactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }

    private var incomeTotal: Int64 {
        monthlyTransactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        GeometryReader { geometry in
            let compact = geometry.size.width < 400
            ZStack {
            LinearGradient(colors: [palette.backgroundTop, palette.backgroundBottom],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    header(compact: compact)
                    balanceCard
                    monthSelector
                    filters
                    transactionList
                }
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, compact ? 16 : 20)
                .padding(.top, 12)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ZStack(alignment: .bottom) {
                    LinearGradient(colors: [palette.backgroundBottom.opacity(0), palette.backgroundBottom],
                                   startPoint: .top, endPoint: .bottom)
                        .allowsHitTesting(false)
                    Button {
                            editorTransaction = nil
                            showingEditor = true
                        } label: {
                            Text("＋  Catat transaksi")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: 560)
                                .padding(.vertical, 17)
                                .background(
                                    LinearGradient(colors: [Color(hex: 0xC9A7FF), Color(hex: 0x7C3AED)],
                                                   startPoint: .leading, endPoint: .trailing),
                                    in: RoundedRectangle(cornerRadius: 22)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 22)
                                        .stroke(Color.white.opacity(0.45), lineWidth: 1)
                                )
                                .shadow(color: Color(hex: 0x6D28D9).opacity(0.28), radius: 18, y: 10)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("add-transaction-button")
                        .padding(.horizontal, compact ? 16 : 20)
                        .padding(.top, 20)
                        .padding(.bottom, 12)
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditor) {
            TransactionEditor(transaction: editorTransaction, selectedMonth: $selectedMonth)
                .environmentObject(store)
                .preferredColorScheme(store.isDarkMode ? .dark : .light)
        }
        .sheet(isPresented: $showingStats) {
            StatisticsView(month: selectedMonth, transactions: monthlyTransactions)
                .preferredColorScheme(store.isDarkMode ? .dark : .light)
        }
        .sheet(isPresented: $showingMenu) {
            MenuView()
                .preferredColorScheme(store.isDarkMode ? .dark : .light)
        }
        .alert("Hapus transaksi?", isPresented: Binding(
            get: { transactionToDelete != nil },
            set: { if !$0 { transactionToDelete = nil } }
        )) {
            Button("Batal", role: .cancel) { transactionToDelete = nil }
            Button("Hapus", role: .destructive) {
                if let transaction = transactionToDelete { store.delete(id: transaction.id) }
                transactionToDelete = nil
            }
        } message: {
            Text("Tindakan ini tidak bisa dibatalkan.")
        }
    }

    private func header(compact: Bool) -> some View {
        HStack(alignment: .top, spacing: compact ? 6 : 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Catatan Duit")
                    .font(.custom("Righteous-Regular", size: compact ? 23 : 26))
                    .foregroundStyle(palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text("Uang tercatat, hidup lebih tenang.")
                    .font(.custom("Righteous-Regular", size: compact ? 10.5 : 12))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .padding(.leading, compact ? 2 : 6)

            Spacer(minLength: 2)

            HeaderIconButton(systemName: store.isDarkMode ? "sun.max" : "moon.fill",
                             accessibilityLabel: "Ganti tema terang/gelap",
                             palette: palette) { store.isDarkMode.toggle() }
            HeaderIconButton(systemName: "chart.bar.fill",
                             accessibilityLabel: "Statistik",
                             palette: palette) { showingStats = true }
            HeaderIconButton(systemName: "ellipsis",
                             accessibilityLabel: "Menu",
                             palette: palette) { showingMenu = true }
        }
    }

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("SALDO BULAN INI")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(palette.muted)
                Text(Money.rupiah(incomeTotal - expenseTotal))
                    .font(.custom("Righteous-Regular", size: 32))
                    .foregroundStyle(palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
            }

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("PENGELUARAN")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(palette.muted)
                    Text(Money.rupiah(expenseTotal))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palette.expense)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("PEMASUKAN")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(palette.muted)
                    Text(Money.rupiah(incomeTotal))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palette.income)
                }
            }
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(palette.stroke, lineWidth: 1)
        )
        .shadow(color: palette.purple.opacity(0.12), radius: 24, y: 12)
    }

    private var monthSelector: some View {
        HStack(spacing: 12) {
            Button { changeMonth(-1) } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(palette.muted)
                    .frame(width: 44, height: 44)
                    .background(palette.control, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Bulan sebelumnya")

            Text(Money.monthLabel(selectedMonth))
                .font(.custom("Righteous-Regular", size: 18))
                .foregroundStyle(palette.ink)
                .frame(maxWidth: .infinity)

            Button { changeMonth(1) } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(palette.muted)
                    .frame(width: 44, height: 44)
                    .background(palette.control, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Bulan berikutnya")
        }
    }

    private var filters: some View {
        HStack(spacing: 8) {
            FilterChip(title: "Semua", active: filter == nil, palette: palette) { filter = nil }
            FilterChip(title: "Keluar", active: filter == .expense, palette: palette) { filter = .expense }
            FilterChip(title: "Masuk", active: filter == .income, palette: palette) { filter = .income }
        }
    }

    private var transactionList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Catatan")
                .font(.custom("Righteous-Regular", size: 18))
                .foregroundStyle(palette.ink)
                .padding(.top, 4)

            if visibleTransactions.isEmpty {
                Text(filter == nil ? "Belum ada transaksi bulan ini." : "Belum ada transaksi untuk filter ini.")
                    .font(.system(size: 14))
                    .foregroundStyle(palette.muted)
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity)
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(visibleTransactions) { transaction in
                        TransactionRow(transaction: transaction, palette: palette) {
                            editorTransaction = transaction
                            showingEditor = true
                        } onDelete: {
                            transactionToDelete = transaction
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                transactionToDelete = transaction
                            } label: {
                                Label("Hapus", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
    }

    private func changeMonth(_ value: Int) {
        if let date = calendar.date(byAdding: .month, value: value, to: selectedMonth) {
            selectedMonth = date
        }
    }
}

private struct FilterChip: View {
    let title: String
    let active: Bool
    let palette: Palette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(active ? .white : palette.muted)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(active ? palette.purple : palette.control, in: Capsule())
                .overlay(Capsule().stroke(palette.stroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

private struct TransactionRow: View {
    let transaction: Transaction
    let palette: Palette
    let onEdit: () -> Void
    let onDelete: () -> Void

    private var tint: Color { transaction.type == .expense ? palette.expense : palette.income }

    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: 12) {
                Image(systemName: transaction.type == .expense ? "arrow.up.right" : "arrow.down.left")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(tint)
                    .frame(width: 40, height: 40)
                    .background(tint.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(transaction.category)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palette.ink)
                    Text(transaction.note.isEmpty
                         ? Money.dateLabel(transaction.date)
                         : "\(Money.dateLabel(transaction.date)) · \(transaction.note)")
                        .font(.system(size: 12))
                        .foregroundStyle(palette.muted)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                Text(Money.rupiah(transaction.amount, signed: true))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(tint)
            }
            .padding(14)
            .background(palette.control, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(palette.stroke, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("transaction-row")
        .contextMenu {
            Button("Ubah", action: onEdit)
            Button("Hapus", role: .destructive, action: onDelete)
        }
    }
}
