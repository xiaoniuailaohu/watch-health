#if canImport(AppIntents)
import Foundation
import AppIntents
import HealthEngine

/// 快捷指令 1：查询今日精力恢复分与噗噗豚状态（可绑定「早晨关闭闹钟」自动化播报）
@available(iOS 16.0, watchOS 9.0, *)
public struct GetDailyRecoveryIntent: AppIntent {
    public static var title: LocalizedStringResource = "查看今日精力与噗噗豚状态"
    public static var description = IntentDescription("播报今日晨间恢复度评分、剩余精力电量、噗噗豚状态与行动建议。")
    public static var openAppWhenRun: Bool = false

    public init() {}

    public func perform() async throws -> some IntentResult & ProvidesDialog {
        // 实际接入真机时从 LocalHealthRepository 读取最新快照与基线
        let snapshot = DailyHealthSnapshot(
            hrvMs: 70,
            restingHeartRate: 54,
            sleepMinutes: 465,
            restorativeSleepMinutes: 196
        )
        let baseline = PersonalBaseline(avgHrvMs: 65, avgRestingHeartRate: 55)
        let recovery = RecoveryCalculator.calculate(today: snapshot, baseline: baseline)
        let debt = SleepAndAnomalyEngine.evaluateSleepDebt(recent7DaysSleepMinutes: [445, 450, 440, 460, 455, 450, 465])
        let anomaly = SleepAndAnomalyEngine.evaluateNightlyAnomaly(today: snapshot, baseline: baseline, capabilities: .full)
        let advice = AdviceGenerator.generate(
            recovery: recovery,
            remainingEnergy: recovery.score,
            workoutLoad: 0,
            sleepDebt: debt,
            anomaly: anomaly
        )
        let pet = GamificationEngine.evaluatePet(
            recoveryScore: recovery.score,
            remainingEnergy: recovery.score,
            isAnomalyAlert: anomaly.isAlertTriggered,
            totalHealthyDays: 10
        )

        let spoken = "今日恢复度 \(recovery.score) 分，属于\(advice.level.rawValue)状态。噗噗豚当前\(pet.mood.rawValue)，头顶叶片呈\(pet.leafColorName)。\(advice.headline)。"
        return .result(dialog: IntentDialog(stringLiteral: spoken))
    }
}

/// 快捷指令 2：查询当前昼夜节律灯塔建议（可绑定「晚间褪黑素起点」联动开启睡眠专注模式）
@available(iOS 16.0, watchOS 9.0, *)
public struct GetCircadianBeaconIntent: AppIntent {
    public static var title: LocalizedStringResource = "查看当前昼夜节律指引"
    public static var description = IntentDescription("获取当前所处的昼夜节律窗口与微习惯建议。")
    public static var openAppWhenRun: Bool = false

    public init() {}

    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let now = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let currentHour = Double(now.hour ?? 9) + Double(now.minute ?? 0) / 60.0
        let plan = CircadianLighthouseEngine.buildPlan(
            recentBedtimeHours: [23.0, 22.8, 23.2],
            recentWakeHours: [7.0, 6.9, 7.1],
            currentHour: currentHour,
            morningDaylightMinutes: 35,
            hasAmbientLightSensor: true
        )

        let spoken = "你是\(plan.chronotype.rawValue)，当前处于\(plan.currentPhaseTitle)。\(plan.currentGuidance)"
        return .result(dialog: IntentDialog(stringLiteral: spoken))
    }
}

/// 向苹果系统「快捷指令」与语音助手注册预设捷径
@available(iOS 16.0, watchOS 9.0, *)
public struct WatchHealthShortcutsProvider: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GetDailyRecoveryIntent(),
            phrases: [
                "用 \(.applicationName) 看看今日精力",
                "用 \(.applicationName) 看看噗噗豚状态"
            ],
            shortTitle: "今日精力状态",
            systemImageName: "heart.circle.fill"
        )
        AppShortcut(
            intent: GetCircadianBeaconIntent(),
            phrases: [
                "用 \(.applicationName) 查看节律灯塔"
            ],
            shortTitle: "昼夜节律指引",
            systemImageName: "sun.horizon.fill"
        )
    }
}
#endif
