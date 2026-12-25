#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手表端：综合行动建议页（氛围光随红/黄/绿灯结论动态切换）
public struct WatchAdviceView: View {
    public let advice: ActionableAdvice

    public init(advice: ActionableAdvice) {
        self.advice = advice
    }

    private var themeColor: Color {
        switch advice.level {
        case .green: return .green
        case .yellow: return .orange
        case .red: return .pink
        }
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("今日结论")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(advice.level.rawValue)
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(themeColor.opacity(0.24), in: Capsule())
                            .foregroundStyle(themeColor)
                    }
                    Text(advice.headline)
                        .font(.caption.weight(.semibold))
                }
                .padding(10)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

                Text(advice.reason)
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Text(advice.bedtimeTip)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 6)
        }
        .navigationTitle("行动建议")
        .containerBackground(themeColor.gradient, for: .navigation)
    }
}
#endif
