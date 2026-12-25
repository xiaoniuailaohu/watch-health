import Foundation

/// 每日长期趋势数据点（供 7 天 / 30 天图表与跨指标关联分析使用）
public struct DailyTrendPoint: Equatable, Sendable {
    public let date: Date
    public let recoveryScore: Int
    public let workoutLoad: Int
    public let sleepMinutes: Double
    public let hrvMs: Double
    public let restingHeartRate: Double
    /// 入睡时刻（按 24 小时制小数表示，例如 23.5 代表 23:30，凌晨 00:30 记为 24.5）
    public let bedtimeHour: Double

    public init(
        date: Date = Date(),
        recoveryScore: Int,
        workoutLoad: Int,
        sleepMinutes: Double,
        hrvMs: Double,
        restingHeartRate: Double,
        bedtimeHour: Double
    ) {
        self.date = date
        self.recoveryScore = recoveryScore
        self.workoutLoad = workoutLoad
        self.sleepMinutes = sleepMinutes
        self.hrvMs = hrvMs
        self.restingHeartRate = restingHeartRate
        self.bedtimeHour = bedtimeHour
    }
}

/// 自动发现的跨指标洞察结论
public struct CorrelationInsight: Equatable, Sendable {
    public let title: String
    public let detail: String
}

/// 周期趋势汇总报告
public struct TrendReport: Equatable, Sendable {
    public let daysCount: Int
    public let averageRecovery: Int
    public let averageWorkoutLoad: Int
    public let rhrTrendDelta: Double
    public let hrvTrendPercent: Int
    public let insights: [CorrelationInsight]
}

/// 7 天 / 30 天长期趋势与跨指标关联分析引擎
public enum TrendCorrelationEngine {

    /// 生成指定周期的趋势报告与自动关联洞察
    public static func buildReport(points: [DailyTrendPoint]) -> TrendReport {
        guard !points.isEmpty else {
            return TrendReport(
                daysCount: 0,
                averageRecovery: 0,
                averageWorkoutLoad: 0,
                rhrTrendDelta: 0,
                hrvTrendPercent: 0,
                insights: []
            )
        }

        let avgRec = Int((Double(points.map(\.recoveryScore).reduce(0, +)) / Double(points.count)).rounded())
        let avgLoad = Int((Double(points.map(\.workoutLoad).reduce(0, +)) / Double(points.count)).rounded())

        // 将周期分为前半段与后半段，观察静息心率与心率变异性的长期走势
        let mid = max(1, points.count / 2)
        let firstHalf = Array(points.prefix(mid))
        let secondHalf = Array(points.suffix(points.count - mid))

        let rhrFirst = average(firstHalf.map(\.restingHeartRate))
        let rhrSecond = secondHalf.isEmpty ? rhrFirst : average(secondHalf.map(\.restingHeartRate))
        let rhrDelta = ((rhrSecond - rhrFirst) * 10).rounded() / 10.0

        let hrvFirst = average(firstHalf.map(\.hrvMs))
        let hrvSecond = secondHalf.isEmpty ? hrvFirst : average(secondHalf.map(\.hrvMs))
        let hrvPct = hrvFirst > 0 ? Int((((hrvSecond - hrvFirst) / hrvFirst) * 100.0).rounded()) : 0

        var insights: [CorrelationInsight] = []

        // 关联 1：晚睡（23:30 以后）对心率变异性的影响
        let lateNights = points.filter { $0.bedtimeHour >= 23.5 }
        let earlyNights = points.filter { $0.bedtimeHour < 23.5 }
        if lateNights.count >= 2 && earlyNights.count >= 2 {
            let lateHrv = average(lateNights.map(\.hrvMs))
            let earlyHrv = average(earlyNights.map(\.hrvMs))
            if earlyHrv > 0 {
                let dropPct = Int((((earlyHrv - lateHrv) / earlyHrv) * 100.0).rounded())
                if dropPct >= 8 {
                    insights.append(CorrelationInsight(
                        title: "睡眠与恢复关联",
                        detail: "晚于 23:30 入睡时，次日心率变异性平均下降 \(dropPct)%。"
                    ))
                }
            }
        }

        // 关联 2：长期体能底子变化（静息心率下降或心率变异性提升）
        if points.count >= 6 {
            if rhrDelta <= -1.5 || hrvPct >= 8 {
                insights.append(CorrelationInsight(
                    title: "心肺底子稳步提升",
                    detail: "近 \(points.count) 天静息心率变化 \(rhrDelta) 次/分，心率变异性提升 \(hrvPct)%。"
                ))
            } else if rhrDelta >= 2.0 || hrvPct <= -10 {
                insights.append(CorrelationInsight(
                    title: "累积疲劳提示",
                    detail: "近 \(points.count) 天静息心率抬升 \(rhrDelta) 次/分，建议安排 1～2 天低强度恢复日。"
                ))
            }
        }

        // 关联 3：高负荷日对次日恢复的影响
        if points.count >= 4 {
            var postHighLoadScores: [Int] = []
            for i in 0..<(points.count - 1) where points[i].workoutLoad >= 65 {
                postHighLoadScores.append(points[i + 1].recoveryScore)
            }
            if !postHighLoadScores.isEmpty {
                let avgPost = Int((Double(postHighLoadScores.reduce(0, +)) / Double(postHighLoadScores.count)).rounded())
                insights.append(CorrelationInsight(
                    title: "高强度训练恢复规律",
                    detail: "单日负荷超过 65 后，次日平均恢复分为 \(avgPost) 分，可据此安排隔日训练节奏。"
                ))
            }
        }

        return TrendReport(
            daysCount: points.count,
            averageRecovery: avgRec,
            averageWorkoutLoad: avgLoad,
            rhrTrendDelta: rhrDelta,
            hrvTrendPercent: hrvPct,
            insights: insights
        )
    }

    private static func average(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        return values.reduce(0, +) / Double(values.count)
    }
}
