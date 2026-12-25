#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

@main
struct WatchHealthiOSApp: App {
    private let sampleSnapshot = DailyHealthSnapshot(
        hrvMs: 68,
        restingHeartRate: 54,
        sleepMinutes: 462,
        restorativeSleepMinutes: 194,
        wristTempDeltaC: 0.1,
        respiratoryRate: 14.2,
        bloodOxygenPct: 98,
        daylightMinutes: 42,
        ambientNoiseDb: 58
    )

    var body: some Scene {
        let baseline = PersonalBaseline(avgHrvMs: 65, avgRestingHeartRate: 55)
        let recovery = RecoveryCalculator.calculate(today: sampleSnapshot, baseline: baseline)
        let debt = SleepAndAnomalyEngine.evaluateSleepDebt(recent7DaysSleepMinutes: [440, 450, 430, 460, 445, 455, 462])
        let anomaly = SleepAndAnomalyEngine.evaluateNightlyAnomaly(today: sampleSnapshot, baseline: baseline, capabilities: .full)
        let advice = AdviceGenerator.generate(recovery: recovery, remainingEnergy: 68, workoutLoad: 48, sleepDebt: debt, anomaly: anomaly)
        let points7 = [
            DailyTrendPoint(recoveryScore: 80, workoutLoad: 45, sleepMinutes: 450, hrvMs: 66, restingHeartRate: 55, bedtimeHour: 23.0),
            DailyTrendPoint(recoveryScore: 86, workoutLoad: 38, sleepMinutes: 470, hrvMs: 72, restingHeartRate: 54, bedtimeHour: 22.8),
            DailyTrendPoint(recoveryScore: 74, workoutLoad: 68, sleepMinutes: 420, hrvMs: 61, restingHeartRate: 56, bedtimeHour: 23.8),
            DailyTrendPoint(recoveryScore: 84, workoutLoad: 48, sleepMinutes: 462, hrvMs: 68, restingHeartRate: 54, bedtimeHour: 22.9)
        ]
        let impacts = [
            HabitImpactSummary(habit: .earlyBedtime, occurrences: 19, averageScoreDelta: 9, confidence: .high, explanation: "近 30 天触发 19 次，次日恢复分平均提升 +9 分"),
            HabitImpactSummary(habit: .postWorkoutStretch, occurrences: 14, averageScoreDelta: 6, confidence: .high, explanation: "近 30 天触发 14 次，次日恢复分平均提升 +6 分"),
            HabitImpactSummary(habit: .eveningAlcohol, occurrences: 6, averageScoreDelta: -14, confidence: .high, explanation: "近 30 天触发 6 次，次日恢复分平均下降 14 分")
        ]

        WindowGroup {
            PhoneRootTabView(
                recovery: recovery,
                remainingEnergy: 68,
                sleepDebt: debt,
                advice: advice,
                points7Days: points7,
                points30Days: points7,
                habitImpacts: impacts,
                snapshot: sampleSnapshot
            )
        }
    }
}
#endif
