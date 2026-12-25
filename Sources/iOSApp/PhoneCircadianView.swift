#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手机端：昼夜节律灯塔时间轴视图（自动跟随系统浅色/深色外观）
public struct PhoneCircadianView: View {
    public let plan: CircadianLighthousePlan

    public init(plan: CircadianLighthousePlan) {
        self.plan = plan
    }

    public var body: some View {
        NavigationStack {
            List {
                Section("我的生物钟表型") {
                    LabeledContent("表型判定", value: plan.chronotype.rawValue)
                    LabeledContent("平均睡眠中点", value: plan.sleepMidpointFormatted)
                    LabeledContent("褪黑素分泌起点", value: plan.melatoninOnsetTime)
                    if !plan.hasAmbientLightData {
                        Text("当前手表未采集环境光数据，系统已自动切换为按作息时间引导补光。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("今日节律灯塔时间轴") {
                    ForEach(Array(plan.windows.enumerated()), id: \.offset) { _, win in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(win.isCurrent ? "● \(win.title)" : win.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(win.isCurrent ? .orange : .primary)
                                Spacer()
                                Text(win.timeRange)
                                    .font(.system(.caption, design: .rounded).bold())
                                    .foregroundStyle(.secondary)
                            }
                            Text(win.actionTip)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 3)
                    }
                }
            }
            .navigationTitle("节律灯塔")
        }
    }
}
#endif
