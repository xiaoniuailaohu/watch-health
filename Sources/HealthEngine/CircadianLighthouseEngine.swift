import Foundation

/// 个人生物钟表型（根据近 14 天平均睡眠中点自动判定）
public enum Chronotype: String, Equatable, Sendable {
    case earlyBird = "早鸟型"
    case intermediate = "中间型"
    case nightOwl = "夜猫子型"
}

/// 全天昼夜节律关键窗口
public struct CircadianWindow: Equatable, Sendable {
    public let title: String
    public let timeRange: String
    public let actionTip: String
    public let isCurrent: Bool
}

/// 昼夜节律灯塔分析结果
public struct CircadianLighthousePlan: Equatable, Sendable {
    public let chronotype: Chronotype
    public let sleepMidpointFormatted: String
    public let melatoninOnsetTime: String
    public let currentPhaseTitle: String
    public let currentGuidance: String
    public let hasAmbientLightData: Bool
    public let windows: [CircadianWindow]
}

/// 昼夜节律灯塔引擎：结合睡眠中点与日光捕捉，给出全天补光、咖啡因截止与降温入睡指引
public enum CircadianLighthouseEngine {

    /// 根据近 14 天入睡/起床时间（24 小时制小数，跨午夜如 00:30 记为 24.5）与当前小时生成节律灯塔方案
    public static func buildPlan(
        recentBedtimeHours: [Double],
        recentWakeHours: [Double],
        currentHour: Double,
        morningDaylightMinutes: Double?,
        hasAmbientLightSensor: Bool = true
    ) -> CircadianLighthousePlan {
        let avgBed = average(recentBedtimeHours, fallback: 23.0)
        let avgWake = average(recentWakeHours, fallback: 7.0)

        // 计算睡眠中点（统一换算到跨午夜连续小时轴）
        let normalizedWake = avgWake < avgBed ? avgWake + 24.0 : avgWake
        let rawMidpoint = (avgBed + normalizedWake) / 2.0
        let midpoint = rawMidpoint >= 24.0 ? rawMidpoint - 24.0 : rawMidpoint

        let chronotype: Chronotype
        if midpoint < 2.5 {
            chronotype = .earlyBird
        } else if midpoint <= 4.0 {
            chronotype = .intermediate
        } else {
            chronotype = .nightOwl
        }

        // 褪黑素开始分泌时刻（通常在习惯入睡前约 2 小时）
        let melatoninStart = wrapHour(avgBed - 2.0)
        // 黄金补光窗口（起床后 0.5 ~ 1.5 小时）
        let lightStart = wrapHour(avgWake + 0.5)
        let lightEnd = wrapHour(avgWake + 1.5)
        // 体能与专注峰值窗口（起床后 3 ~ 6 小时）
        let peakStart = wrapHour(avgWake + 3.0)
        let peakEnd = wrapHour(avgWake + 6.0)
        // 咖啡因截止线（入睡前 8 小时）
        let caffeineCutoff = wrapHour(avgBed - 8.0)

        let lightTip: String
        if hasAmbientLightSensor, let mins = morningDaylightMinutes {
            lightTip = mins >= 20
                ? "晨间补光已达标（\(Int(mins.rounded())) 分钟），昼夜节律锚定良好"
                : "建议到窗边或户外接受 15～20 分钟自然光，快速抑制残余褪黑素"
        } else {
            lightTip = "起床后 1 小时内接触自然光 15 分钟，有助于今晚准时入睡"
        }

        let windows: [CircadianWindow] = [
            CircadianWindow(
                title: "黄金补光窗",
                timeRange: "\(formatHour(lightStart)) - \(formatHour(lightEnd))",
                actionTip: lightTip,
                isCurrent: isHourInRange(currentHour, start: lightStart, end: lightEnd)
            ),
            CircadianWindow(
                title: "专注与体能峰值",
                timeRange: "\(formatHour(peakStart)) - \(formatHour(peakEnd))",
                actionTip: "核心体温处于高位，最适合处理高难度工作或安排中高强度训练",
                isCurrent: isHourInRange(currentHour, start: peakStart, end: peakEnd)
            ),
            CircadianWindow(
                title: "咖啡因截止线",
                timeRange: "\(formatHour(caffeineCutoff)) 前",
                actionTip: "过此时点后尽量避免咖啡与浓茶，防止夜间深睡比例被压缩",
                isCurrent: isHourInRange(currentHour, start: wrapHour(caffeineCutoff - 1.0), end: caffeineCutoff)
            ),
            CircadianWindow(
                title: "褪黑素爬坡与降温",
                timeRange: "\(formatHour(melatoninStart)) - \(formatHour(avgBed))",
                actionTip: "调暗室内灯光、远离强蓝光与剧烈运动，洗个温水澡帮助核心体温下降",
                isCurrent: isHourInRange(currentHour, start: melatoninStart, end: avgBed)
            )
        ]

        let activeWindow = windows.first(where: \.isCurrent)
        let currentPhaseTitle = activeWindow?.title ?? "平稳节律时段"
        let currentGuidance = activeWindow?.actionTip ?? "当前处于日常平稳期，顺应节奏保持规律作息与适度补水即可。"

        return CircadianLighthousePlan(
            chronotype: chronotype,
            sleepMidpointFormatted: formatHour(midpoint),
            melatoninOnsetTime: formatHour(melatoninStart),
            currentPhaseTitle: currentPhaseTitle,
            currentGuidance: currentGuidance,
            hasAmbientLightData: hasAmbientLightSensor && morningDaylightMinutes != nil,
            windows: windows
        )
    }

    private static func average(_ values: [Double], fallback: Double) -> Double {
        guard !values.isEmpty else { return fallback }
        return values.reduce(0, +) / Double(values.count)
    }

    private static func wrapHour(_ h: Double) -> Double {
        var r = h.truncatingRemainder(dividingBy: 24.0)
        if r < 0 { r += 24.0 }
        return r
    }

    private static func isHourInRange(_ current: Double, start: Double, end: Double) -> Bool {
        let c = wrapHour(current)
        let s = wrapHour(start)
        let e = wrapHour(end)
        if s <= e {
            return c >= s && c <= e
        } else {
            return c >= s || c <= e
        }
    }

    private static func formatHour(_ hour: Double) -> String {
        let wrapped = wrapHour(hour)
        let totalMinutes = Int((wrapped * 60.0).rounded()) % (24 * 60)
        let h = totalMinutes / 60
        let m = totalMinutes % 60
        return String(format: "%02d:%02d", h, m)
    }
}
