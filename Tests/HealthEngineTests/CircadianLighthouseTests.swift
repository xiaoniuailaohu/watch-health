import XCTest
@testable import HealthEngine

final class CircadianLighthouseTests: XCTestCase {

    func testEarlyBirdAndMorningLightWindow() {
        let plan = CircadianLighthouseEngine.buildPlan(
            recentBedtimeHours: [22.0, 22.0, 22.5],
            recentWakeHours: [6.0, 6.0, 6.2],
            currentHour: 7.0,
            morningDaylightMinutes: 10,
            hasAmbientLightSensor: true
        )

        XCTAssertEqual(plan.chronotype, .earlyBird)
        XCTAssertEqual(plan.currentPhaseTitle, "黄金补光窗")
        XCTAssertTrue(plan.hasAmbientLightData)
        XCTAssertEqual(plan.windows.count, 4)
    }

    func testNightOwlAndGracefulDegradationWithoutLightSensor() {
        let plan = CircadianLighthouseEngine.buildPlan(
            recentBedtimeHours: [25.0, 25.5, 25.0], // 凌晨 01:00 ~ 01:30
            recentWakeHours: [9.0, 9.5, 9.0],
            currentHour: 23.5,
            morningDaylightMinutes: nil,
            hasAmbientLightSensor: false
        )

        XCTAssertEqual(plan.chronotype, .nightOwl)
        XCTAssertEqual(plan.currentPhaseTitle, "褪黑素爬坡与降温")
        XCTAssertFalse(plan.hasAmbientLightData)
    }
}
