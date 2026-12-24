import SwiftUI

struct MenuView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    private var palette: Palette { Palette(dark: colorScheme == .dark) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 14) {
                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 56, height: 56)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("CADUT")
                                .font(.custom("Righteous-Regular", size: 20))
                                .foregroundStyle(palette.ink)
                            Text("Versi \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-")")
                                .font(.system(size: 13))
                                .foregroundStyle(palette.muted)
                        }
                    }
                }

                Section {
                    Text("Data transaksi tersimpan lokal di iPhone. Tidak memerlukan akun atau internet.")
                        .foregroundStyle(palette.muted)
                } header: {
                    Text("Privasi")
                }
            }
            .frame(maxWidth: 375)
            .scrollContentBackground(.hidden)
            .background(
                LinearGradient(colors: [palette.backgroundTop, palette.backgroundBottom],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
            )
            .navigationTitle("Menu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("TUTUP") { dismiss() }
                }
            }
        }
        .tint(palette.purple)
    }
}
