import PingScannerKit
import SwiftUI

struct LatencySignalBars: View {
    let latency: TimeInterval

    private var activeBars: Int {
        let ms = latency * 1000
        if ms < 15 { return 3 }
        if ms < 50 { return 2 }
        return 1
    }

    private var barColor: Color {
        switch activeBars {
        case 3: .green
        case 2: .teal
        default: .orange
        }
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(1 ... 3, id: \.self) { level in
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(level <= activeBars ? AnyShapeStyle(barColor) : AnyShapeStyle(Color.primary.opacity(0.14)))
                    .frame(width: 3, height: CGFloat(level * 4 + 2))
            }
        }
        .accessibilityHidden(true)
    }
}
