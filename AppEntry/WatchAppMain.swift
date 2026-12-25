#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

@main
struct WatchHealthWatchApp: App {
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
        let zones = HeartRateZoneMinutes(z1Warmup: 4, z2FatBurn: 10, z3Aerobic: 14, z4Threshold: 4, z5Peak: 0)
        let load = EnergyAndLoadEngine.calculateWorkoutLoad(zones: zones)
        let remaining = EnergyAndLoadEngine.calculateRemainingEnergy(
            morningRecoveryScore: recovery.score,
            cumulativeWorkoutLoad: load,
            highStressHours: 1.5,
            ambientNoiseDb: sampleSnapshot.ambientNoiseDb
        )
        let debt = SleepAndAnomalyEngine.evaluateSleepDebt(recent7DaysSleepMinutes: [440, 450, 430, 460, 445, 455, 462])
        let anomaly = SleepAndAnomalyEngine.evaluateNightlyAnomaly(today: sampleSnapshot, baseline: baseline, capabilities: .full)
        let advice = AdviceGenerator.generate(recovery: recovery, remainingEnergy: remaining, workoutLoad: load, sleepDebt: debt, anomaly: anomaly)

        WindowGroup {
            WatchRootTabView(
                recovery: recovery,
                remainingEnergy: remaining,
                currentStress: 54,
                hourlyStress: [25, 42, 36, 48, 72, 56, 44],
                stressCause: "峰值 14:00 · 久坐开会叠加晨跑",
                workoutLoad: load,
                latestWorkoutName: "户外跑步",
                latestWorkoutMinutes: 32,
                latestWorkoutKcal: 310,
                workoutDrainPct: 22,
                zones: zones,
                sleepDebt: debt,
                snapshot: sampleSnapshot,
                capabilities: .full,
                anomaly: anomaly,
                advice: advice
            )
        }
    }
}
#endif
