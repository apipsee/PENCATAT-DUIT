import SwiftUI

struct TransactionEditor: View {
    @EnvironmentObject private var store: TransactionStore
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @FocusState private var amountFocused: Bool

    let transaction: Transaction?
    @Binding var selectedMonth: Date

    @State private var amount: String
    @State private var type: TransactionType
    @State private var category: String
    @State private var date: Date
    @State private var note: String

    init(transaction: Transaction?, selectedMonth: Binding<Date>) {
        self.transaction = transaction
        self._selectedMonth = selectedMonth
        _amount = State(initialValue: transaction.map { String($0.amount) } ?? "")
        _type = State(initialValue: transaction?.type ?? .expense)
        _category = State(initialValue: transaction?.category ?? TransactionType.expense.categories[0])
        _date = State(initialValue: transaction?.date ?? Date())
        _note = State(initialValue: transaction?.note ?? "")
    }

    private var palette: Palette { Palette(dark: colorScheme == .dark) }
    private var amountDigits: String { amount.filter { $0.isNumber } }
    private var parsedAmount: Int64? { Int64(amountDigits) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Jenis transaksi") {
                    Picker("Jenis", selection: $type) {
                        Text("Pengeluaran").tag(TransactionType.expense)
                        Text("Pemasukan").tag(TransactionType.income)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: type) { newValue in
                        category = newValue.categories[0]
                    }
                }

                Section("Nominal") {
                    HStack {
                        Text("Rp")
                            .foregroundStyle(palette.muted)
                        TextField("Contoh: 25000", text: $amount)
                            .keyboardType(.numberPad)
                            .focused($amountFocused)
                    }
                    if !amountDigits.isEmpty && (parsedAmount == nil || parsedAmount == 0 || parsedAmount! > 1_000_000_000_000) {
                        Text("Nominal harus Rp1–Rp1 triliun.")
                            .font(.footnote)
                            .foregroundStyle(palette.expense)
                    }
                }

                Section("Kategori") {
                    Picker("Kategori", selection: $category) {
                        ForEach(type.categories, id: \.self) { item in
                            Text(item).tag(item)
                        }
                    }
                }

                Section("Tanggal") {
                    DatePicker("Tanggal", selection: $date, displayedComponents: .date)
                }

                Section("Catatan (opsional)") {
                    TextField("Makan siang, gaji, dll.", text: $note)
                }
            }
            .frame(maxWidth: 375)
            .scrollContentBackground(.hidden)
            .background(
                LinearGradient(colors: [palette.backgroundTop, palette.backgroundBottom],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
            )
            .navigationTitle(transaction == nil ? "Transaksi baru" : "Ubah transaksi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") { save() }
                        .disabled(!canSave)
                }
            }
            .onAppear { amountFocused = true }
        }
        .tint(palette.purple)
    }

    private var canSave: Bool {
        guard let value = parsedAmount else { return false }
        return value > 0 && value <= 1_000_000_000_000
    }

    private func save() {
        guard let value = parsedAmount, value > 0, value <= 1_000_000_000_000 else { return }
        let item = Transaction(id: transaction?.id ?? UUID(),
                               amount: value,
                               type: type,
                               category: category,
                               date: date,
                               note: note.trimmingCharacters(in: .whitespacesAndNewlines))
        store.save(item)
        selectedMonth = date
        dismiss()
    }
}
