#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手机端主入口骨架：自动跟随系统浅色/深色外观，对齐苹果健康「摘要」风格
public struct PhoneSummaryView: View {
    public let recovery: RecoveryScoreResult
    public let remainingEnergy: Int
    public let sleepDebt: SleepDebtResult
    public let advice: ActionableAdvice

    public init(
        recovery: RecoveryScoreResult,
        remainingEnergy: Int,
        sleepDebt: SleepDebtResult,
        advice: ActionableAdvice
    ) {
        self.recovery = recovery
        self.remainingEnergy = remainingEnergy
        self.sleepDebt = sleepDebt
        self.advice = advice
    }

    public var body: some View {
        NavigationStack {
            List {
                Section("今日精力评估") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline) {
                            Text("\(recovery.score)")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                            Text("分 · \(advice.level.rawValue)")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("剩余 \(remainingEnergy)%")
                                .font(.system(.subheadline, design: .rounded).bold())
                        }
                        Text(advice.headline)
                            .font(.subheadline)
                        Text(advice.reason)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("睡眠债务与作息建议") {
                    LabeledContent("近 7 天睡眠债务", value: sleepDebt.debtMinutes == 0 ? "无缺口" : "欠 \(sleepDebt.debtMinutes) 分钟")
                    LabeledContent("今晚建议入睡", value: sleepDebt.recommendedBedtime)
                    Text(advice.bedtimeTip)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("摘要")
        }
    }
}
#endif
