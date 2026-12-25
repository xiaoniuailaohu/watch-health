import XCTest
@testable import HealthEngine

final class HabitAndTrendTests: XCTestCase {

    func testHabitImpactQuantifiesPositiveAndNegativeEffects() {
        var records: [DailyHabitOutcome] = []
        // 6 天早睡+拉伸 -> 高分（86~90）
        for _ in 0..<6 {
            records.append(DailyHabitOutcome(
                activeHabits: [.earlyBedtime, .postWorkoutStretch],
                nextDayRecoveryScore: 88
            ))
        }
        // 5 天晚间饮酒 -> 低分（64）
        for _ in 0..<5 {
            records.append(DailyHabitOutcome(
                activeHabits: [.eveningAlcohol],
                nextDayRecoveryScore: 64
            ))
        }
        // 5 天常规基线 -> 中等分（78）
        for _ in 0..<5 {
            records.append(DailyHabitOutcome(
                activeHabits: [],
                nextDayRecoveryScore: 78
            ))
        }

        let impacts = HabitImpactEngine.analyze(records: records)
        let alcohol = impacts.first { $0.habit == .eveningAlcohol }
        let early = impacts.first { $0.habit == .earlyBedtime }

        XCTAssertNotNil(alcohol)
        XCTAssertNotNil(early)
        XCTAssertEqual(alcohol?.confidence, .high)
        XCTAssertLessThan(alcohol?.averageScoreDelta ?? 0, -10)
        XCTAssertGreaterThan(early?.averageScoreDelta ?? 0, 8)

        let predictedIfDrink = HabitImpactEngine.predictTomorrowScore(
            baselineScore: 80,
            todayHabits: [.eveningAlcohol],
            impacts: impacts
        )
        XCTAssertLessThan(predictedIfDrink, 70)
    }

    func testTrendCorrelationDetectsLateBedtimeHrvDrop() {
        let points: [DailyTrendPoint] = [
            DailyTrendPoint(recoveryScore: 86, workoutLoad: 40, sleepMinutes: 470, hrvMs: 74, restingHeartRate: 54, bedtimeHour: 22.8),
            DailyTrendPoint(recoveryScore: 84, workoutLoad: 45, sleepMinutes: 465, hrvMs: 72, restingHeartRate: 54, bedtimeHour: 23.0),
            DailyTrendPoint(recoveryScore: 68, workoutLoad: 70, sleepMinutes: 390, hrvMs: 56, restingHeartRate: 57, bedtimeHour: 24.0),
            DailyTrendPoint(recoveryScore: 64, workoutLoad: 50, sleepMinutes: 380, hrvMs: 54, restingHeartRate: 58, bedtimeHour: 24.2),
            DailyTrendPoint(recoveryScore: 85, workoutLoad: 35, sleepMinutes: 460, hrvMs: 71, restingHeartRate: 53, bedtimeHour: 22.7),
            DailyTrendPoint(recoveryScore: 88, workoutLoad: 48, sleepMinutes: 480, hrvMs: 76, restingHeartRate: 52, bedtimeHour: 22.9)
        ]

        let report = TrendCorrelationEngine.buildReport(points: points)
        XCTAssertEqual(report.daysCount, 6)
        XCTAssertTrue(report.insights.contains { $0.title == "睡眠与恢复关联" })
        XCTAssertTrue(report.insights.contains { $0.title == "高强度训练恢复规律" })
    }
}
