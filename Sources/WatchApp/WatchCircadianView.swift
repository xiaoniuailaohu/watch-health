#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手表端：昼夜节律灯塔视图（当前生物钟窗口 + 补光与降温微习惯指引）
public struct WatchCircadianView: View {
    public let plan: CircadianLighthousePlan

    public init(plan: CircadianLighthousePlan) {
        self.plan = plan
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(plan.chronotype.rawValue)
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.yellow.opacity(0.24), in: Capsule())
                        .foregroundStyle(.yellow)
                    Spacer()
                    Text("褪黑素 \(plan.melatoninOnsetTime)")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("当前：\(plan.currentPhaseTitle)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.yellow)
                    Text(plan.currentGuidance)
                        .font(.caption2)
                        .foregroundStyle(.primary)
                }
                .padding(10)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 6)
        }
        .navigationTitle("节律灯塔")
        .containerBackground(Color.indigo.gradient, for: .navigation)
    }
}
#endif
