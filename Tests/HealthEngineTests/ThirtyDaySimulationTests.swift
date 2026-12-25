import XCTest
@testable import HealthEngine

/// 30 天真实生活曲线全链路仿真压测：
/// 覆盖规律健康期 -> 连续加班饮酒高压期 -> 感冒异常发烧期（含青春版降级） -> 高温恢复跑 -> 稳态回归
final class ThirtyDaySimulationTests: XCTestCase {

    func testFullThirtyDayLifecycleSimulation() {
        var snapshots: [DailyHealthSnapshot] = []
        var trendPoints: [DailyTrendPoint] = []
        var habitOutcomes: [DailyHabitOutcome] = []
        var daylightHistory: [Double] = []
        var peakStressHistory: [Int] = []
        var recoveryHistory: [Int] = []
        var bedtimeHistory: [Double] = []
        var wakeHistory: [Double] = []

        var unlockedFullAchievementsOnce = false
        var burnoutAlertTriggeredOnce = false
        var sickRestingPetTriggeredOnce = false
        var seDegradedSickAlertTriggeredOnce = false
        var heatCorrectionVerified = false

        let startDate = Date()

        for day in 1...30 {
            let date = Calendar.current.date(byAdding: .day, value: day - 1, to: startDate) ?? startDate

            let snapshot: DailyHealthSnapshot
            let zones: HeartRateZoneMinutes
            let ambientTemp: Double
            let highStressHours: Double
            let peakStress: Int
            let bedtime: Double
            let wake: Double
            let habits: Set<HabitTag>

            switch day {
            case 1...10:
                // 阶段 1：规律早睡 + 科学有氧 + 充足日照
                snapshot = DailyHealthSnapshot(
                    date: date,
                    hrvMs: 72 + Double(day % 4),
                    restingHeartRate: 53,
                    sleepMinutes: 468,
                    restorativeSleepMinutes: 198,
                    wristTempDeltaC: 0.0,
                    respiratoryRate: 14.0,
                    bloodOxygenPct: 98.5,
                    daylightMinutes: 45,
                    ambientNoiseDb: 54
                )
                zones = HeartRateZoneMinutes(z1Warmup: 5, z2FatBurn: 14, z3Aerobic: 18, z4Threshold: 6, z5Peak: 1)
                ambientTemp = 21
                highStressHours = 0.5
                peakStress = 32
                bedtime = 22.8
                wake = 6.6
                habits = [.earlyBedtime, .postWorkoutStretch, .adequateDaylight]

            case 11...15:
                // 阶段 2：连续 5 天高压加班 + 晚睡 + 晚间饮酒 + 高噪音
                snapshot = DailyHealthSnapshot(
                    date: date,
                    hrvMs: 46,
                    restingHeartRate: 61,
                    sleepMinutes: 350,
                    restorativeSleepMinutes: 115,
                    wristTempDeltaC: 0.2,
                    respiratoryRate: 15.1,
                    bloodOxygenPct: 97.5,
                    daylightMinutes: 10,
                    ambientNoiseDb: 82
                )
                zones = HeartRateZoneMinutes(z1Warmup: 4, z2FatBurn: 5, z3Aerobic: 0, z4Threshold: 0, z5Peak: 0)
                ambientTemp = 23
                highStressHours = 5.5
                peakStress = 84
                bedtime = 24.5
                wake = 6.8
                habits = [.eveningAlcohol, .lateCaffeine, .highNoiseExposure]

            case 16...18:
                // 阶段 3：疑似感冒发烧（多指标异常偏离）
                snapshot = DailyHealthSnapshot(
                    date: date,
                    hrvMs: 34,
                    restingHeartRate: 66,
                    sleepMinutes: 330,
                    restorativeSleepMinutes: 100,
                    wristTempDeltaC: 0.9,
                    respiratoryRate: 18.2,
                    bloodOxygenPct: 94.5,
                    daylightMinutes: 5,
                    ambientNoiseDb: 48
                )
                zones = HeartRateZoneMinutes()
                ambientTemp = 22
                highStressHours = 2.0
                peakStress = 76
                bedtime = 22.5
                wake = 7.5
                habits = []

            case 19...22:
                // 阶段 4：高温 34℃ 轻度恢复慢跑
                snapshot = DailyHealthSnapshot(
                    date: date,
                    hrvMs: 62,
                    restingHeartRate: 56,
                    sleepMinutes: 465,
                    restorativeSleepMinutes: 188,
                    wristTempDeltaC: 0.1,
                    respiratoryRate: 14.3,
                    bloodOxygenPct: 98.0,
                    daylightMinutes: 35,
                    ambientNoiseDb: 60
                )
                zones = HeartRateZoneMinutes(z1Warmup: 6, z2FatBurn: 16, z3Aerobic: 14, z4Threshold: 4, z5Peak: 0)
                ambientTemp = 34
                highStressHours = 1.0
                peakStress = 45
                bedtime = 22.7
                wake = 6.8
                habits = [.earlyBedtime, .adequateDaylight]

            default:
                // 阶段 5：回归高恢复稳态
                snapshot = DailyHealthSnapshot(
                    date: date,
                    hrvMs: 74,
                    restingHeartRate: 52,
                    sleepMinutes: 475,
                    restorativeSleepMinutes: 204,
                    wristTempDeltaC: 0.0,
                    respiratoryRate: 13.9,
                    bloodOxygenPct: 99.0,
                    daylightMinutes: 42,
                    ambientNoiseDb: 52
                )
                zones = HeartRateZoneMinutes(z1Warmup: 5, z2FatBurn: 12, z3Aerobic: 18, z4Threshold: 8, z5Peak: 2)
                ambientTemp = 22
                highStressHours = 0.5
                peakStress = 28
                bedtime = 22.8
                wake = 6.7
                habits = [.earlyBedtime, .postWorkoutStretch, .adequateDaylight]
            }

            // 用最近最多 14 天构建滚动个人基线
            let recent14 = Array(snapshots.suffix(14))
            let baseline = RecoveryCalculator.buildBaseline(history: recent14)
            let recovery = RecoveryCalculator.calculate(today: snapshot, baseline: baseline)
            let load = EnergyAndLoadEngine.calculateWorkoutLoad(zones: zones, ambientTempC: ambientTemp)
            let remaining = EnergyAndLoadEngine.calculateRemainingEnergy(
                morningRecoveryScore: recovery.score,
                cumulativeWorkoutLoad: load,
                highStressHours: highStressHours,
                ambientNoiseDb: snapshot.ambientNoiseDb
            )

            // 严格边界断言
            XCTAssertTrue((1...100).contains(recovery.score), "第 \(day) 天恢复分越界")
            XCTAssertTrue((0...100).contains(load), "第 \(day) 天运动负荷越界")
            XCTAssertTrue((5...100).contains(remaining), "第 \(day) 天剩余精力越界")

            if day == 20 {
                let normalTempLoad = EnergyAndLoadEngine.calculateWorkoutLoad(zones: zones, ambientTempC: 20)
                XCTAssertLessThan(load, normalTempLoad, "高温天运动负荷应自动折减")
                heatCorrectionVerified = true
            }

            let recent7Sleep = Array(snapshots.suffix(6).map(\.sleepMinutes)) + [snapshot.sleepMinutes]
            let debt = SleepAndAnomalyEngine.evaluateSleepDebt(recent7DaysSleepMinutes: recent7Sleep)
            let anomalyFull = SleepAndAnomalyEngine.evaluateNightlyAnomaly(
                today: snapshot,
                baseline: baseline,
                capabilities: .full
            )
            let advice = AdviceGenerator.generate(
                recovery: recovery,
                remainingEnergy: remaining,
                workoutLoad: load,
                sleepDebt: debt,
                anomaly: anomalyFull
            )

            let pet = GamificationEngine.evaluatePet(
                recoveryScore: recovery.score,
                remainingEnergy: remaining,
                isAnomalyAlert: anomalyFull.isAlertTriggered,
                totalHealthyDays: recoveryHistory.filter { $0 >= 75 }.count
            )

            if day == 17 {
                XCTAssertTrue(anomalyFull.isAlertTriggered)
                XCTAssertEqual(advice.level, .red)
                XCTAssertEqual(pet.mood, .resting)
                XCTAssertEqual(pet.name, "噗噗豚")
                sickRestingPetTriggeredOnce = true

                // 同步验证青春版无腕温无血氧的优雅降级预警
                let seSnapshot = DailyHealthSnapshot(
                    date: date,
                    hrvMs: snapshot.hrvMs,
                    restingHeartRate: snapshot.restingHeartRate,
                    sleepMinutes: snapshot.sleepMinutes,
                    restorativeSleepMinutes: snapshot.restorativeSleepMinutes,
                    wristTempDeltaC: nil,
                    respiratoryRate: snapshot.respiratoryRate,
                    bloodOxygenPct: nil
                )
                let anomalySE = SleepAndAnomalyEngine.evaluateNightlyAnomaly(
                    today: seSnapshot,
                    baseline: baseline,
                    capabilities: .basicSE
                )
                XCTAssertTrue(anomalySE.isAlertTriggered)
                seDegradedSickAlertTriggeredOnce = true
            }

            // 记录历史
            snapshots.append(snapshot)
            daylightHistory.append(snapshot.daylightMinutes)
            peakStressHistory.append(peakStress)
            recoveryHistory.append(recovery.score)
            bedtimeHistory.append(bedtime)
            wakeHistory.append(wake)

            let point = DailyTrendPoint(
                date: date,
                recoveryScore: recovery.score,
                workoutLoad: load,
                sleepMinutes: snapshot.sleepMinutes,
                hrvMs: snapshot.hrvMs ?? 60,
                restingHeartRate: snapshot.restingHeartRate ?? 56,
                bedtimeHour: bedtime
            )
            trendPoints.append(point)

            // 记录前一天习惯对今天恢复分的影响
            if day > 1 {
                habitOutcomes.append(DailyHabitOutcome(
                    date: date,
                    activeHabits: habits,
                    nextDayRecoveryScore: recovery.score
                ))
            }

            if day == 10 {
                let badges = GamificationEngine.evaluateAchievements(
                    recentPoints: trendPoints,
                    daylightMinutesHistory: daylightHistory
                )
                if badges.allSatisfy(\.isUnlocked) {
                    unlockedFullAchievementsOnce = true
                }
            }

            if day == 15 {
                let burnout = GamificationEngine.evaluateBurnoutAlert(
                    dailyPeakStressScores: peakStressHistory,
                    recentRecoveryScores: recoveryHistory
                )
                XCTAssertTrue(burnout.isTriggered)
                XCTAssertGreaterThanOrEqual(burnout.consecutiveHighStressDays, 4)
                burnoutAlertTriggeredOnce = true
            }
        }

        // 30 天汇总校验：趋势关联 + 习惯归因 + 昼夜节律灯塔
        let report30 = TrendCorrelationEngine.buildReport(points: trendPoints)
        XCTAssertEqual(report30.daysCount, 30)
        XCTAssertTrue(report30.insights.contains { $0.title == "睡眠与恢复关联" })

        let habitImpacts = HabitImpactEngine.analyze(records: habitOutcomes)
        let alcoholImpact = habitImpacts.first { $0.habit == .eveningAlcohol }
        XCTAssertNotNil(alcoholImpact)
        XCTAssertLessThan(alcoholImpact?.averageScoreDelta ?? 0, -10)

        let circadian = CircadianLighthouseEngine.buildPlan(
            recentBedtimeHours: Array(bedtimeHistory.suffix(14)),
            recentWakeHours: Array(wakeHistory.suffix(14)),
            currentHour: 7.5,
            morningDaylightMinutes: 40,
            hasAmbientLightSensor: true
        )
        XCTAssertEqual(circadian.windows.count, 4)

        // 确认五大核心压测场景全部命中
        XCTAssertTrue(unlockedFullAchievementsOnce)
        XCTAssertTrue(burnoutAlertTriggeredOnce)
        XCTAssertTrue(sickRestingPetTriggeredOnce)
        XCTAssertTrue(seDegradedSickAlertTriggeredOnce)
        XCTAssertTrue(heatCorrectionVerified)
    }
}
