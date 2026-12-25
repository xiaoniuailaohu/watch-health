import Foundation

/// 睡眠债务推算与夜间体征异常早期预警引擎（全机型优雅降级）
public enum SleepAndAnomalyEngine {

    /// 计算近 7 天累计睡眠债务并推算今晚建议入睡时间
    public static func evaluateSleepDebt(
        recent7DaysSleepMinutes: [Double],
        targetSleepMinutes: Double = 450,
        usualWakeHour: Int = 7,
        usualWakeMinute: Int = 0
    ) -> SleepDebtResult {
        let totalDeficit = recent7DaysSleepMinutes.reduce(0.0) { acc, slept in
            acc + max(0, targetSleepMinutes - slept)
        }
        let debtMinutes = Int(totalDeficit.rounded())

        let extraSleepNeeded = min(60.0, Double(debtMinutes) * 0.4)
        let tonightTarget = targetSleepMinutes + extraSleepNeeded

        let wakeTotalMinutes = usualWakeHour * 60 + usualWakeMinute
        var bedTotalMinutes = wakeTotalMinutes - Int(tonightTarget.rounded())
        if bedTotalMinutes < 0 { bedTotalMinutes += 24 * 60 }

        let bedH = (bedTotalMinutes / 60) % 24
        let bedM = bedTotalMinutes % 60
        let formatted = String(format: "%02d:%02d", bedH, bedM)

        return SleepDebtResult(debtMinutes: debtMinutes, recommendedBedtime: formatted)
    }

    /// 多指标基线偏离预警（支持青春版与老机型优雅降级）
    public static func evaluateNightlyAnomaly(
        today: DailyHealthSnapshot,
        baseline: PersonalBaseline,
        capabilities: HardwareCapabilities
    ) -> AnomalyAlertResult {
        var deviated: [String] = []
        var evaluatedCount = 0

        if capabilities.hasWristTemperature, let tempDelta = today.wristTempDeltaC {
            evaluatedCount += 1
            if tempDelta >= 0.5 {
                deviated.append("手腕温度升高")
            }
        }

        if capabilities.hasBloodOxygen, let spo2 = today.bloodOxygenPct {
            evaluatedCount += 1
            if baseline.avgBloodOxygenPct - spo2 >= 2.0 || spo2 < 95.0 {
                deviated.append("夜间血氧偏低")
            }
        }

        if let resp = today.respiratoryRate {
            evaluatedCount += 1
            if resp - baseline.avgRespiratoryRate >= 1.8 {
                deviated.append("呼吸频率偏快")
            }
        }

        if let rhr = today.restingHeartRate {
            evaluatedCount += 1
            if rhr - baseline.avgRestingHeartRate >= 4.5 {
                deviated.append("静息心率偏高")
            }
        }

        if !capabilities.hasWristTemperature && !capabilities.hasBloodOxygen,
           let hrv = today.hrvMs, baseline.avgHrvMs > 0 {
            evaluatedCount += 1
            if hrv / baseline.avgHrvMs <= 0.72 {
                deviated.append("心率变异性骤降")
            }
        }

        let triggered = deviated.count >= 2
        let summary: String
        if triggered {
            summary = "\(deviated.joined(separator: "、"))同步异常，疑似过劳或感冒前兆"
        } else if deviated.count == 1 {
            summary = "\(deviated[0])轻度偏离基线，建议留意身体感受"
        } else {
            summary = "夜间 \(evaluatedCount) 项体征均在个人基线范围内"
        }

        return AnomalyAlertResult(
            isAlertTriggered: triggered,
            deviatedMetrics: deviated,
            evaluatedMetricCount: evaluatedCount,
            summary: summary
        )
    }
}
