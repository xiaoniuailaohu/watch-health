#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手表端垂直分页主容器（对齐苹果手表原生上下滚动切换体验）
public struct WatchRootTabView: View {
    public let recovery: RecoveryScoreResult
    public let remainingEnergy: Int
    public let currentStress: Int
    public let hourlyStress: [Double]
    public let stressCause: String
    public let workoutLoad: Int
    public let latestWorkoutName: String
    public let latestWorkoutMinutes: Int
    public let latestWorkoutKcal: Int
    public let workoutDrainPct: Int
    public let zones: HeartRateZoneMinutes
    public let sleepDebt: SleepDebtResult
    public let snapshot: DailyHealthSnapshot
    public let capabilities: HardwareCapabilities
    public let anomaly: AnomalyAlertResult
    public let advice: ActionableAdvice

    public init(
        recovery: RecoveryScoreResult,
        remainingEnergy: Int,
        currentStress: Int,
        hourlyStress: [Double],
        stressCause: String,
        workoutLoad: Int,
        latestWorkoutName: String,
        latestWorkoutMinutes: Int,
        latestWorkoutKcal: Int,
        workoutDrainPct: Int,
        zones: HeartRateZoneMinutes,
        sleepDebt: SleepDebtResult,
        snapshot: DailyHealthSnapshot,
        capabilities: HardwareCapabilities,
        anomaly: AnomalyAlertResult,
        advice: ActionableAdvice
    ) {
        self.recovery = recovery
        self.remainingEnergy = remainingEnergy
        self.currentStress = currentStress
        self.hourlyStress = hourlyStress
        self.stressCause = stressCause
        self.workoutLoad = workoutLoad
        self.latestWorkoutName = latestWorkoutName
        self.latestWorkoutMinutes = latestWorkoutMinutes
        self.latestWorkoutKcal = latestWorkoutKcal
        self.workoutDrainPct = workoutDrainPct
        self.zones = zones
        self.sleepDebt = sleepDebt
        self.snapshot = snapshot
        self.capabilities = capabilities
        self.anomaly = anomaly
        self.advice = advice
    }

    public var body: some View {
        TabView {
            NavigationStack {
                WatchSummaryView(
                    recovery: recovery,
                    remainingEnergy: remainingEnergy,
                    anomaly: anomaly,
                    advice: advice
                )
            }
            NavigationStack {
                WatchStressView(
                    currentStress: currentStress,
                    hourlySamples: hourlyStress,
                    peakCause: stressCause
                )
            }
            NavigationStack {
                WatchLoadView(
                    cumulativeLoad: workoutLoad,
                    latestWorkoutName: latestWorkoutName,
                    latestWorkoutMinutes: latestWorkoutMinutes,
                    latestWorkoutKcal: latestWorkoutKcal,
                    energyDrainPct: workoutDrainPct,
                    zones: zones
                )
            }
            NavigationStack {
                WatchSleepAnomalyView(
                    sleepDebt: sleepDebt,
                    snapshot: snapshot,
                    capabilities: capabilities,
                    anomaly: anomaly
                )
            }
            NavigationStack {
                WatchAdviceView(advice: advice)
            }
        }
        #if os(watchOS)
        .tabViewStyle(.verticalPage)
        #endif
    }
}
#endif
