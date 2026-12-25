import Foundation

/// 晨间恢复度与 14 天个人基线计算引擎
public enum RecoveryCalculator {

    /// 从近 14 天历史样本构建个人基线（自动过滤空值）
    public static func buildBaseline(
        history: [DailyHealthSnapshot],
        targetSleepMinutes: Double = 450
    ) -> PersonalBaseline {
        let hrvValues = history.compactMap(\.hrvMs)
        let rhrValues = history.compactMap(\.restingHeartRate)
        let respValues = history.compactMap(\.respiratoryRate)
        let spo2Values = history.compactMap(\.bloodOxygenPct)

        return PersonalBaseline(
            avgHrvMs: average(hrvValues, fallback: 60),
            avgRestingHeartRate: average(rhrValues, fallback: 58),
            targetSleepMinutes: targetSleepMinutes,
            avgRespiratoryRate: average(respValues, fallback: 14.2),
            avgBloodOxygenPct: average(spo2Values, fallback: 98.0)
        )
    }

    /// 计算晨间恢复度评分（心率变异性 45% + 静息心率 30% + 睡眠质量 25%，缺失项自动权重归一化）
    public static func calculate(
        today: DailyHealthSnapshot,
        baseline: PersonalBaseline
    ) -> RecoveryScoreResult {
        var weightedSum = 0.0
        var totalWeight = 0.0

        // 1. 心率变异性（权重 45%）
        var hrvSub: Int? = nil
        if let hrv = today.hrvMs, baseline.avgHrvMs > 0 {
            let ratio = hrv / baseline.avgHrvMs
            let score = clamp(75.0 + (ratio - 1.0) * 140.0, min: 15, max: 100)
            hrvSub = Int(score.rounded())
            weightedSum += score * 0.45
            totalWeight += 0.45
        }

        // 2. 静息心率（权重 30%）
        var rhrSub: Int? = nil
        if let rhr = today.restingHeartRate {
            let delta = rhr - baseline.avgRestingHeartRate
            let score = delta > 0
                ? clamp(80.0 - delta * 6.0, min: 15, max: 100)
                : clamp(80.0 + (-delta) * 4.0, min: 15, max: 100)
            rhrSub = Int(score.rounded())
            weightedSum += score * 0.30
            totalWeight += 0.30
        }

        // 3. 睡眠质量（权重 25%）：总时长占 70% + 深睡/快动眼占比占 30%
        let durationRatio = today.sleepMinutes / max(baseline.targetSleepMinutes, 1)
        let durationScore = clamp(durationRatio * 88.0, min: 10, max: 100)
        let restorativeRatio = today.sleepMinutes > 0
            ? today.restorativeSleepMinutes / today.sleepMinutes
            : 0
        let qualityScore = clamp((restorativeRatio / 0.42) * 95.0, min: 20, max: 100)
        let sleepFinal = durationScore * 0.70 + qualityScore * 0.30
        let sleepSub = Int(sleepFinal.rounded())
        weightedSum += sleepFinal * 0.25
        totalWeight += 0.25

        let finalScore = Int(clamp(weightedSum / max(totalWeight, 0.01), min: 1, max: 100).rounded())
        let level: ReadinessLevel = finalScore >= 75 ? .green : (finalScore >= 50 ? .yellow : .red)

        let driver = identifyPrimaryDriver(hrvSub: hrvSub, rhrSub: rhrSub, sleepSub: sleepSub)

        return RecoveryScoreResult(
            score: finalScore,
            level: level,
            hrvSubScore: hrvSub,
            rhrSubScore: rhrSub,
            sleepSubScore: sleepSub,
            primaryDriver: driver
        )
    }

    private static func identifyPrimaryDriver(hrvSub: Int?, rhrSub: Int?, sleepSub: Int) -> String {
        var candidates: [(String, Int)] = [("昨晚睡眠质量", sleepSub)]
        if let h = hrvSub { candidates.append(("夜间心率变异性", h)) }
        if let r = rhrSub { candidates.append(("静息心率", r)) }

        guard let lowest = candidates.min(by: { $0.1 < $1.1 }),
              let highest = candidates.max(by: { $0.1 < $1.1 }) else {
            return "体征平稳"
        }
        if lowest.1 < 60 {
            return "\(lowest.0)偏低拉低了今日恢复分"
        }
        return "\(highest.0)表现优异，恢复充分"
    }

    private static func average(_ values: [Double], fallback: Double) -> Double {
        guard !values.isEmpty else { return fallback }
        return values.reduce(0, +) / Double(values.count)
    }

    private static func clamp(_ v: Double, min lower: Double, max upper: Double) -> Double {
        Swift.max(lower, Swift.min(upper, v))
    }
}
