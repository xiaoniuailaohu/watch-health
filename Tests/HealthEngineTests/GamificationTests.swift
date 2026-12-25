import XCTest
@testable import HealthEngine

final class GamificationTests: XCTestCase {

    func testPetMoodMatchesEnergyAndAnomalyState() {
        let peakPet = GamificationEngine.evaluatePet(
            recoveryScore: 88,
            remainingEnergy: 82,
            isAnomalyAlert: false,
            totalHealthyDays: 12
        )
        XCTAssertEqual(peakPet.mood, .energetic)
        XCTAssertEqual(peakPet.level, 3)

        let sickPet = GamificationEngine.evaluatePet(
            recoveryScore: 45,
            remainingEnergy: 30,
            isAnomalyAlert: true,
            totalHealthyDays: 12
        )
        XCTAssertEqual(sickPet.mood, .resting)
    }

    func testAchievementsUnlockOnConsecutiveStreaks() {
        let points = (0..<7).map { _ in
            DailyTrendPoint(
                recoveryScore: 85,
                workoutLoad: 50,
                sleepMinutes: 465,
                hrvMs: 72,
                restingHeartRate: 53,
                bedtimeHour: 22.8
            )
        }
        let sun = [35.0, 40.0, 45.0, 32.0, 50.0]

        let badges = GamificationEngine.evaluateAchievements(
            recentPoints: points,
            daylightMinutesHistory: sun
        )

        XCTAssertTrue(badges.first { $0.id == .earlyBird }?.isUnlocked == true)
        XCTAssertTrue(badges.first { $0.id == .energyMaster }?.isUnlocked == true)
        XCTAssertTrue(badges.first { $0.id == .sunCatcher }?.isUnlocked == true)
        XCTAssertTrue(badges.first { $0.id == .smartTrainer }?.isUnlocked == true)
    }

    func testBurnoutHumorAlertTriggersAfterThreeHighStressDays() {
        let alert = GamificationEngine.evaluateBurnoutAlert(
            dailyPeakStressScores: [45, 72, 78, 84],
            recentRecoveryScores: [80, 62, 58, 52]
        )
        XCTAssertTrue(alert.isTriggered)
        XCTAssertEqual(alert.consecutiveHighStressDays, 3)
        XCTAssertEqual(alert.suggestedBreakMinutes, 10)
    }
}
