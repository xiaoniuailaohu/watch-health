#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手表端主入口骨架：状态总览（苹果原生氛围渐变 + 磨砂卡片风格）
public struct WatchSummaryView: View {
    public let recovery: RecoveryScoreResult
    public let remainingEnergy: Int
    public let anomaly: AnomalyAlertResult
    public let advice: ActionableAdvice

    public init(
        recovery: RecoveryScoreResult,
        remainingEnergy: Int,
        anomaly: AnomalyAlertResult,
        advice: ActionableAdvice
    ) {
        self.recovery = recovery
        self.remainingEnergy = remainingEnergy
        self.anomaly = anomaly
        self.advice = advice
    }

    private var accentColor: Color {
        switch advice.level {
        case .green: return .green
        case .yellow: return .orange
        case .red: return .pink
        }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.15), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: CGFloat(recovery.score) / 100.0)
                        .stroke(accentColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 2) {
                        Text("\(recovery.score)")
                            .font(.system(.title2, design: .rounded).bold())
                        Text("恢复分")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 84, height: 84)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("剩余精力")
                        Spacer()
                        Text("\(remainingEnergy)%")
                            .font(.system(.footnote, design: .rounded).bold())
                            .foregroundStyle(accentColor)
                    }
                    Text(advice.headline)
                        .font(.caption)
                        .foregroundStyle(.primary)
                }
                .padding(10)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 6)
        }
        .navigationTitle("状态总览")
    }
}
#endif
