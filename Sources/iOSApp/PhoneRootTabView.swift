#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手机伴侣端底部四标签导航主容器（自动跟随系统浅色/深色外观）
public struct PhoneRootTabView: View {
    public let recovery: RecoveryScoreResult
    public let remainingEnergy: Int
    public let sleepDebt: SleepDebtResult
    public let advice: ActionableAdvice
    public let points7Days: [DailyTrendPoint]
    public let points30Days: [DailyTrendPoint]
    public let habitImpacts: [HabitImpactSummary]
    public let snapshot: DailyHealthSnapshot
    public let ambientTempC: Double

    public init(
        recovery: RecoveryScoreResult,
        remainingEnergy: Int,
        sleepDebt: SleepDebtResult,
        advice: ActionableAdvice,
        points7Days: [DailyTrendPoint],
        points30Days: [DailyTrendPoint],
        habitImpacts: [HabitImpactSummary],
        snapshot: DailyHealthSnapshot,
        ambientTempC: Double = 24.0
    ) {
        self.recovery = recovery
        self.remainingEnergy = remainingEnergy
        self.sleepDebt = sleepDebt
        self.advice = advice
        self.points7Days = points7Days
        self.points30Days = points30Days
        self.habitImpacts = habitImpacts
        self.snapshot = snapshot
        self.ambientTempC = ambientTempC
    }

    public var body: some View {
        TabView {
            PhoneSummaryView(
                recovery: recovery,
                remainingEnergy: remainingEnergy,
                sleepDebt: sleepDebt,
                advice: advice
            )
            .tabItem {
                Label("摘要", systemImage: "heart.text.square.fill")
            }

            PhoneTrendsView(
                points7Days: points7Days,
                points30Days: points30Days
            )
            .tabItem {
                Label("趋势", systemImage: "chart.xyaxis.line")
            }

            PhoneHabitsView(
                baselineScore: recovery.score,
                impacts: habitImpacts
            )
            .tabItem {
                Label("习惯", systemImage: "checklist")
            }

            PhoneEnvironmentView(
                daylightMinutes: snapshot.daylightMinutes,
                ambientNoiseDb: snapshot.ambientNoiseDb,
                ambientTempC: ambientTempC
            )
            .tabItem {
                Label("环境", systemImage: "sun.max.fill")
            }
        }
    }
}
#endif
