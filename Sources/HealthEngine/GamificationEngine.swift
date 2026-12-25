import Foundation

/// 元气宠物当前情绪与活力形态
public enum PetMood: String, Equatable, Sendable {
    case energetic = "元气满满"
    case calm = "平稳陪伴"
    case sleepy = "困倦充能"
    case resting = "盖被求休"
}

/// 元气宠物「噗噗豚」实时状态（极简水豚 + 头顶精力叶片动态变色）
public struct VitalityPetState: Equatable, Sendable {
    public let name: String
    public let mood: PetMood
    public let emoji: String
    public let leafColorName: String
    public let level: Int
    public let energyPercent: Int
    public let dialogue: String
    public let unlockedExpression: String
}

/// 成就勋章定义
public enum AchievementId: String, CaseIterable, Equatable, Sendable {
    case earlyBird = "早睡达人"
    case energyMaster = "精力管理大师"
    case sunCatcher = "阳光捕手"
    case smartTrainer = "科学训练者"
}

/// 单个成就勋章进度与解锁状态
public struct AchievementProgress: Equatable, Sendable {
    public let id: AchievementId
    public let title: String
    public let description: String
    public let currentStreak: Int
    public let targetStreak: Int
    public let isUnlocked: Bool
    public let shareCaption: String
}

/// 压力反弹幽默劝休预警
public struct BurnoutHumorAlert: Equatable, Sendable {
    public let isTriggered: Bool
    public let consecutiveHighStressDays: Int
    public let title: String
    public let humorousMessage: String
    public let suggestedBreakMinutes: Int
}

/// 趣味养成、成就勋章与压力反弹幽默预警引擎
public enum GamificationEngine {

    /// 根据当前身体状态生成元气宠物状态与互动台词
    public static func evaluatePet(
        recoveryScore: Int,
        remainingEnergy: Int,
        isAnomalyAlert: Bool,
        totalHealthyDays: Int
    ) -> VitalityPetState {
        let level = max(1, 1 + totalHealthyDays / 5)

        if isAnomalyAlert {
            return VitalityPetState(
                name: "噗噗豚",
                mood: .resting,
                emoji: "🛌",
                leafColorName: "耷拉浅粉",
                level: level,
                energyPercent: remainingEnergy,
                dialogue: "噗噗豚已瘫成糯米团子啦！体征提示需要休整，今天一起盖好毛巾彻底躺平吧。",
                unlockedExpression: "糯米团瘫平"
            )
        }

        if remainingEnergy >= 70 && recoveryScore >= 75 {
            return VitalityPetState(
                name: "噗噗豚",
                mood: .energetic,
                emoji: "♨️",
                leafColorName: "翠绿",
                level: level,
                energyPercent: remainingEnergy,
                dialogue: "头顶精力叶片绿油油！温泉泡满电冒爱心，今天状态超神，去刷个新配速吧～",
                unlockedExpression: "泡温泉冒爱心"
            )
        }

        if remainingEnergy >= 40 {
            return VitalityPetState(
                name: "噗噗豚",
                mood: .calm,
                emoji: "🍊",
                leafColorName: "青绿",
                level: level,
                energyPercent: remainingEnergy,
                dialogue: "头顶一颗小橘子，情绪稳稳的，记得喝口水、站起来伸个懒腰哦。",
                unlockedExpression: "稳稳顶橘子"
            )
        }

        return VitalityPetState(
            name: "噗噗豚",
            mood: .sleepy,
            emoji: "🌙",
            leafColorName: "微黄卷边",
            level: level,
            energyPercent: remainingEnergy,
            dialogue: "精力叶片快卷边啦……再熬下去噗噗豚就要原地瘫平打呼噜了。",
            unlockedExpression: "困倦打哈欠"
        )
    }

    /// 评估连续达标成就勋章进度
    public static func evaluateAchievements(
        recentPoints: [DailyTrendPoint],
        daylightMinutesHistory: [Double]
    ) -> [AchievementProgress] {
        // 1. 早睡达人：连续 7 天 23:00 前入睡
        let earlyStreak = trailingStreak(recentPoints) { $0.bedtimeHour <= 23.0 }
        let earlyBadge = AchievementProgress(
            id: .earlyBird,
            title: AchievementId.earlyBird.rawValue,
            description: "连续 7 天在 23:00 前规律入睡",
            currentStreak: earlyStreak,
            targetStreak: 7,
            isUnlocked: earlyStreak >= 7,
            shareCaption: "已连续 \(earlyStreak) 天 23 点前入睡，成功点亮「早睡达人」勋章！"
        )

        // 2. 精力管理大师：连续 5 天恢复分 >= 80
        let energyStreak = trailingStreak(recentPoints) { $0.recoveryScore >= 80 }
        let energyBadge = AchievementProgress(
            id: .energyMaster,
            title: AchievementId.energyMaster.rawValue,
            description: "连续 5 天晨间恢复度评分达到 80 分以上",
            currentStreak: energyStreak,
            targetStreak: 5,
            isUnlocked: energyStreak >= 5,
            shareCaption: "连续 \(energyStreak) 天恢复分 80+，解锁「精力管理大师」称号！"
        )

        // 3. 阳光捕手：连续 5 天户外日照 >= 30 分钟
        let sunStreak = trailingStreak(daylightMinutesHistory) { $0 >= 30.0 }
        let sunBadge = AchievementProgress(
            id: .sunCatcher,
            title: AchievementId.sunCatcher.rawValue,
            description: "连续 5 天户外日光照射满 30 分钟",
            currentStreak: sunStreak,
            targetStreak: 5,
            isUnlocked: sunStreak >= 5,
            shareCaption: "连续 \(sunStreak) 天拥抱自然光，点亮「阳光捕手」勋章！"
        )

        // 4. 科学训练者：连续 3 天运动负荷在 35~75 黄金区间
        let trainStreak = trailingStreak(recentPoints) { $0.workoutLoad >= 35 && $0.workoutLoad <= 75 }
        let trainBadge = AchievementProgress(
            id: .smartTrainer,
            title: AchievementId.smartTrainer.rawValue,
            description: "连续 3 天将运动负荷稳控在黄金高效区间",
            currentStreak: trainStreak,
            targetStreak: 3,
            isUnlocked: trainStreak >= 3,
            shareCaption: "拒绝盲目透支，连续 \(trainStreak) 天科学控荷，点亮「科学训练者」！"
        )

        return [earlyBadge, energyBadge, sunBadge, trainBadge]
    }

    /// 压力反弹幽默预警：当连续 >= 3 天高压或低恢复时触发劝休弹窗
    public static func evaluateBurnoutAlert(
        dailyPeakStressScores: [Int],
        recentRecoveryScores: [Int]
    ) -> BurnoutHumorAlert {
        let stressStreak = trailingStreak(dailyPeakStressScores) { $0 >= 70 }
        let lowRecoveryStreak = trailingStreak(recentRecoveryScores) { $0 < 55 }
        let consecutive = max(stressStreak, lowRecoveryStreak)

        if consecutive >= 4 {
            return BurnoutHumorAlert(
                isTriggered: true,
                consecutiveHighStressDays: consecutive,
                title: "系统建议：立刻强制关机",
                humorousMessage: "你已经连续 \(consecutive) 天把发条拧太紧了！工作明天做不完，但心率变异性正在举白旗，现在马上去喝杯热饮放空 15 分钟。",
                suggestedBreakMinutes: 15
            )
        }

        if consecutive == 3 {
            return BurnoutHumorAlert(
                isTriggered: true,
                consecutiveHighStressDays: consecutive,
                title: "压力反弹提醒",
                humorousMessage: "连续 3 天高压运转啦，你的元气宠物已经搬好小板凳催你休息，去散步 10 分钟给大脑换换气吧。",
                suggestedBreakMinutes: 10
            )
        }

        return BurnoutHumorAlert(
            isTriggered: false,
            consecutiveHighStressDays: consecutive,
            title: "压力节奏良好",
            humorousMessage: "近期张弛有度，继续保持这份松弛感。",
            suggestedBreakMinutes: 0
        )
    }

    private static func trailingStreak<T>(_ items: [T], predicate: (T) -> Bool) -> Int {
        var count = 0
        for item in items.reversed() {
            if predicate(item) {
                count += 1
            } else {
                break
            }
        }
        return count
    }
}
