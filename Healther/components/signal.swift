import SwiftUI

struct SignalStrengthView: View {
    let value: Int?

    private var color: Color {
        guard let v = value else { return .gray }
        switch v {
        case ..<100: return .green
        case ..<300: return .orange
        default: return .red
        }
    }

    private var filledCount: Int {
        guard let v = value else { return 0 }
        switch v {
        case ..<100: return 3
        case ..<300: return 2
        default: return 1
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(0..<3) { index in
                    Capsule()
                        .frame(width: 4, height: CGFloat((index + 1) * 6))
                        .foregroundStyle(index < filledCount ? color : .gray.opacity(0.3))
                }
            }
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        SignalStrengthView(value: 50)
        SignalStrengthView(value: 150)
        SignalStrengthView(value: 350)
        SignalStrengthView(value: nil)
    }
    .padding()
}
