import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}

struct Palette {
    let backgroundTop: Color
    let backgroundBottom: Color
    let ink: Color
    let muted: Color
    let purple: Color
    let purpleFill: Color
    let control: Color
    let stroke: Color
    let expense: Color
    let income: Color

    init(dark: Bool) {
        if dark {
            backgroundTop = Color(hex: 0x120A1C)
            backgroundBottom = Color(hex: 0x08060C)
            ink = .white
            muted = Color(hex: 0xB9AFC7)
            purple = Color(hex: 0xC9A7FF)
            purpleFill = Color(hex: 0x7C3AED)
            control = Color(hex: 0x251A33)
            stroke = Color.white.opacity(0.12)
            expense = Color(hex: 0xFF7B89)
            income = Color(hex: 0x6EE7B7)
        } else {
            backgroundTop = Color(hex: 0xFBF7FF)
            backgroundBottom = Color(hex: 0xF3EDF8)
            ink = Color(hex: 0x1D1526)
            muted = Color(hex: 0x756A80)
            purple = Color(hex: 0x7C3AED)
            purpleFill = Color(hex: 0x7C3AED)
            control = .white
            stroke = Color(hex: 0x6D28D9).opacity(0.14)
            expense = Color(hex: 0xD9485F)
            income = Color(hex: 0x12805C)
        }
    }
}

struct HeaderIconButton: View {
    let systemName: String
    let accessibilityLabel: String
    let palette: Palette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(palette.muted)
                .frame(width: 44, height: 44)
                .background(palette.control, in: Circle())
                .overlay(Circle().stroke(palette.stroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}
