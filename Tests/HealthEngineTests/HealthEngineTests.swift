import XCTest
@testable import HealthEngine

final class HealthEngineTests: XCTestCase {

    private let baseline = PersonalBaseline(
        avgHrvMs: 65,
        avgRestingHeartRate: 55,
        targetSleepMinutes: 450,
        avgRespiratoryRate: 14.2,
        avgBloodOxygenPct: 98.0
    )

    func testPeakReadinessProducesGreenAdvice() {
        let today = DailyHealthSnapshot(
            hrvMs: 76,
            restingHeartRate: 52,
            sleepMinutes: 480,
            restorativeSleepMinutes: 205,
            wristTempDeltaC: 0.0,
            respiratoryRate: 13.9,
            bloodOxygenPct: 99.0
        )
        let recovery = RecoveryCalculator.calculate(today: today, baseline: baseline)
        let anomaly = SleepAndAnomalyEngine.evaluateNightlyAnomaly(
            today: today,
            baseline: baseline,
            capabilities: .full
        )
        let debt = SleepAndAnomalyEngine.evaluateSleepDebt(recent7DaysSleepMinutes: Array(repeating: 460, count: 7))
        let advice = AdviceGenerator.generate(
            recovery: recovery,
            remainingEnergy: recovery.score,
            workoutLoad: 0,
            sleepDebt: debt,
            anomaly: anomaly
        )

        XCTAssertEqual(recovery.level, .green)
        XCTAssertGreaterThanOrEqual(recovery.score, 80)
        XCTAssertFalse(anomaly.isAlertTriggered)
        XCTAssertEqual(advice.level, .green)
    }

    func testWorkoutLoadAndHeatCorrection() {
        let zones = HeartRateZoneMinutes(z1Warmup: 5, z2FatBurn: 10, z3Aerobic: 20, z4Threshold: 8, z5Peak: 2)
        let normalLoad = EnergyAndLoadEngine.calculateWorkoutLoad(zones: zones, ambientTempC: 20)
        let hotLoad = EnergyAndLoadEngine.calculateWorkoutLoad(zones: zones, ambientTempC: 32)

        XCTAssertGreaterThan(normalLoad, 35)
        XCTAssertLessThan(hotLoad, normalLoad)
    }

    func testMultiMetricAnomalyTriggersRedAlert() {
        let sickDay = DailyHealthSnapshot(
            hrvMs: 36,
            restingHeartRate: 64,
            sleepMinutes: 330,
            restorativeSleepMinutes: 110,
            wristTempDeltaC: 0.8,
            respiratoryRate: 17.5,
            bloodOxygenPct: 95.0
        )
        let anomaly = SleepAndAnomalyEngine.evaluateNightlyAnomaly(
            today: sickDay,
            baseline: baseline,
            capabilities: .full
        )
        XCTAssertTrue(anomaly.isAlertTriggered)
        XCTAssertGreaterThanOrEqual(anomaly.deviatedMetrics.count, 3)
    }

    func testSEModelGracefulDegradationWithoutTempAndBloodOxygen() {
        let fatiguedSE = DailyHealthSnapshot(
            hrvMs: 42,
            restingHeartRate: 62,
            sleepMinutes: 360,
            restorativeSleepMinutes: 120,
            wristTempDeltaC: nil,
            respiratoryRate: 16.8,
            bloodOxygenPct: nil
        )
        let anomaly = SleepAndAnomalyEngine.evaluateNightlyAnomaly(
            today: fatiguedSE,
            baseline: baseline,
            capabilities: .basicSE
        )
        XCTAssertEqual(anomaly.evaluatedMetricCount, 3)
        XCTAssertTrue(anomaly.isAlertTriggered)
    }
}
