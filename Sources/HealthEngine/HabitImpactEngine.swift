import Foundation

/// 常见日常习惯标签（可与系统自动读取的环境标签联合参与归因）
public enum HabitTag: String, CaseIterable, Hashable, Sendable {
    case earlyBedtime = "23点前入睡"
    case postWorkoutStretch = "运动后拉伸放松"
    case adequateDaylight = "户外日照达标"
    case lateCaffeine = "16点后摄入咖啡"
    case eveningAlcohol = "晚间饮酒"
    case highNoiseExposure = "长期高噪音暴露"
}

/// 单日习惯打卡与次日恢复结果配对记录
public struct DailyHabitOutcome: Equatable, Sendable {
    public let date: Date
    public let activeHabits: Set<HabitTag>
    public let nextDayRecoveryScore: Int
    public let nextDayRestingHeartRate: Double?

    public init(
        date: Date = Date(),
        activeHabits: Set<HabitTag>,
        nextDayRecoveryScore: Int,
        nextDayRestingHeartRate: Double? = nil
    ) {
        self.date = date
        self.activeHabits = activeHabits
        self.nextDayRecoveryScore = nextDayRecoveryScore
        self.nextDayRestingHeartRate = nextDayRestingHeartRate
    }
}

/// 习惯影响置信度
public enum ImpactConfidence: String, Equatable, Sendable {
    case high = "高置信"
    case medium = "初步趋势"
    case collecting = "样本积累中"
}

/// 单个习惯对个人恢复分的量化影响结果
public struct HabitImpactSummary: Equatable, Sendable {
    public let habit: HabitTag
    public let occurrences: Int
    public let averageScoreDelta: Int
    public let confidence: ImpactConfidence
    public let explanation: String
}

/// 个性化习惯影响量化与明日恢复预测引擎
public enum HabitImpactEngine {

    /// 分析历史打卡记录，量化每个习惯对你个人恢复分的真实加减分
    public static func analyze(records: [DailyHabitOutcome]) -> [HabitImpactSummary] {
        guard !records.isEmpty else { return [] }

        var results: [HabitImpactSummary] = []

        for habit in HabitTag.allCases {
            let withHabit = records.filter { $0.activeHabits.contains(habit) }
            let withoutHabit = records.filter { !$0.activeHabits.contains(habit) }
            let count = withHabit.count
            guard count > 0 else { continue }

            let confidence: ImpactConfidence
            if count >= 5 && withoutHabit.count >= 5 {
                confidence = .high
            } else if count >= 3 && withoutHabit.count >= 2 {
                confidence = .medium
            } else {
                confidence = .collecting
            }

            let withAvg = Double(withHabit.map(\.nextDayRecoveryScore).reduce(0, +)) / Double(count)
            let baselineAvg = withoutHabit.isEmpty
                ? withAvg
                : Double(withoutHabit.map(\.nextDayRecoveryScore).reduce(0, +)) / Double(withoutHabit.count)

            let delta = Int((withAvg - baselineAvg).rounded())
            let sign = delta >= 0 ? "+\(delta)" : "\(delta)"

            let explanation: String
            if confidence == .collecting {
                explanation = "已记录 \(count) 次，满 3 次后将展示更稳定的个人影响分"
            } else if delta >= 3 {
                explanation = "近 \(records.count) 天触发 \(count) 次，次日恢复分平均提升 \(sign) 分"
            } else if delta <= -3 {
                explanation = "近 \(records.count) 天触发 \(count) 次，次日恢复分平均下降 \(abs(delta)) 分"
            } else {
                explanation = "近 \(records.count) 天触发 \(count) 次，对你次日恢复分影响较中性（\(sign) 分）"
            }

            results.append(HabitImpactSummary(
                habit: habit,
                occurrences: count,
                averageScoreDelta: delta,
                confidence: confidence,
                explanation: explanation
            ))
        }

        // 按影响绝对值从大到小排序，让最有价值的习惯排在最前面
        return results.sorted { abs($0.averageScoreDelta) > abs($1.averageScoreDelta) }
    }

    /// 根据今日已触发的习惯，结合个人模型实时预估明日恢复分（1-100）
    public static func predictTomorrowScore(
        baselineScore: Int,
        todayHabits: Set<HabitTag>,
        impacts: [HabitImpactSummary]
    ) -> Int {
        let lookup = Dictionary(uniqueKeysWithValues: impacts.map { ($0.habit, $0) })
        var totalDelta = 0

        for habit in todayHabits {
            if let summary = lookup[habit], summary.confidence != .collecting {
                totalDelta += summary.averageScoreDelta
            }
        }

        return max(15, min(99, baselineScore + totalDelta))
    }
}
