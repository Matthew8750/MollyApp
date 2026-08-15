import SwiftUI

extension Color {
    static let mollyCoral = Color(red: 0.93, green: 0.47, blue: 0.37)
    static let mollyCream = Color(red: 1.00, green: 0.98, blue: 0.96)
    static let mollyWarm = Color(red: 0.97, green: 0.92, blue: 0.88)
    static let mollyInk = Color(red: 0.22, green: 0.18, blue: 0.16)
    static let mollyMuted = Color(red: 0.50, green: 0.44, blue: 0.41)
    static let mollyGreen = Color(red: 0.31, green: 0.62, blue: 0.47)
}

struct MollyBrand: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "pawprint.fill")
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(Color.mollyCoral, in: RoundedRectangle(cornerRadius: 14))
                .rotationEffect(.degrees(-4))
            Text("Molly").font(.system(size: 26, weight: .black, design: .rounded)).foregroundStyle(Color.mollyInk)
        }
    }
}

struct MollyPrimaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.bold))
            .frame(maxWidth: .infinity, minHeight: 58)
            .foregroundStyle(.white)
            .background(Color.mollyCoral.opacity(configuration.isPressed ? 0.82 : 1), in: RoundedRectangle(cornerRadius: 19))
            .shadow(color: Color.mollyCoral.opacity(0.25), radius: 14, y: 8)
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
    }
}

struct MollySecondaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.bold))
            .frame(maxWidth: .infinity, minHeight: 56)
            .foregroundStyle(Color.mollyInk)
            .background(Color.mollyWarm.opacity(configuration.isPressed ? 0.75 : 1), in: RoundedRectangle(cornerRadius: 19))
    }
}

extension View {
    func mollyCard() -> some View {
        padding(18)
            .foregroundStyle(Color.mollyInk)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.045), radius: 18, y: 7)
    }
}
