#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手表端：日内压力曲线与消耗归因页（天蓝色氛围渐变）
public struct WatchStressView: View {
    public let currentStress: Int
    public let hourlySamples: [Double] // 0~100，按小时采样
    public let peakCause: String

    public init(currentStress: Int, hourlySamples: [Double], peakCause: String) {
        self.currentStress = currentStress
        self.hourlySamples = hourlySamples
        self.peakCause = peakCause
    }

    private var levelLabel: (String, Color) {
        if currentStress < 35 { return ("轻松平稳", .green) }
        if currentStress < 70 { return ("中等偏高", .orange) }
        return ("持续高压", .pink)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(currentStress)")
                        .font(.system(.title2, design: .rounded).bold())
                    Text(levelLabel.0)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(levelLabel.1)
                    Spacer()
                    Text("08-20时")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                // 极简日内压力折线卡片
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let pts = normalizedPoints(width: w, height: h)
                    ZStack {
                        Path { path in
                            guard let first = pts.first else { return }
                            path.move(to: first)
                            for pt in pts.dropFirst() {
                                path.addLine(to: pt)
                            }
                        }
                        .stroke(Color.cyan, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                        if let peak = pts.min(by: { $0.y < $1.y }) {
                            Circle()
                                .fill(Color.pink)
                                .frame(width: 7, height: 7)
                                .position(peak)
                        }
                    }
                }
                .frame(height: 62)
                .padding(8)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

                Text(peakCause)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .padding(.horizontal, 6)
        }
        .navigationTitle("日内压力")
        .containerBackground(Color.cyan.gradient, for: .navigation)
    }

    private func normalizedPoints(width: CGFloat, height: CGFloat) -> [CGPoint] {
        guard hourlySamples.count >= 2 else { return [] }
        let step = width / CGFloat(hourlySamples.count - 1)
        return hourlySamples.enumerated().map { idx, value in
            let clamped = max(0, min(100, value))
            let x = CGFloat(idx) * step
            let y = height * (1.0 - CGFloat(clamped) / 100.0)
            return CGPoint(x: x, y: y)
        }
    }
}
#endif
