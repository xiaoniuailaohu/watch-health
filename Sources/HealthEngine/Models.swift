import Foundation

/// 传感器硬件能力检测结果（用于全机型优雅降级）
public struct HardwareCapabilities: Equatable, Sendable {
    public let hasWristTemperature: Bool
    public let hasBloodOxygen: Bool

    public init(hasWristTemperature: Bool, hasBloodOxygen: Bool) {
        self.hasWristTemperature = hasWristTemperature
        self.hasBloodOxygen = hasBloodOxygen
    }

    /// 8/9/10/11 代及极限版全传感器
    public static let full = HardwareCapabilities(hasWristTemperature: true, hasBloodOxygen: true)
    /// 青春版或老机型（无腕温与血氧）
    public static let basicSE = HardwareCapabilities(hasWristTemperature: false, hasBloodOxygen: false)
}

/// 每日健康原始快照（从系统健康只读抓取）
public struct DailyHealthSnapshot: Equatable, Sendable {
    public let date: Date
    /// 昨晚夜间平均心率变异性（毫秒）
    public let hrvMs: Double?
    /// 静息心率（次/分）
    public let restingHeartRate: Double?
    /// 昨晚总睡眠时长（分钟）
    public let sleepMinutes: Double
    /// 深睡 + 快速眼动睡眠时长（分钟）
    public let restorativeSleepMinutes: Double
    /// 夜间手腕温度相对基线偏移（摄氏度，老机型为 nil）
    public let wristTempDeltaC: Double?
    /// 夜间平均呼吸频率（次/分）
    public let respiratoryRate: Double?
    /// 夜间平均血氧（0-100，青春版为 nil）
    public let bloodOxygenPct: Double?
    /// 今日户外日光照射时长（分钟）
    public let daylightMinutes: Double
    /// 今日环境平均噪音（分贝）
    public let ambientNoiseDb: Double

    public init(
        date: Date = Date(),
        hrvMs: Double?,
        restingHeartRate: Double?,
        sleepMinutes: Double,
        restorativeSleepMinutes: Double,
        wristTempDeltaC: Double? = nil,
        respiratoryRate: Double? = nil,
        bloodOxygenPct: Double? = nil,
        daylightMinutes: Double = 30,
        ambientNoiseDb: Double = 55
    ) {
        self.date = date
        self.hrvMs = hrvMs
        self.restingHeartRate = restingHeartRate
        self.sleepMinutes = sleepMinutes
        self.restorativeSleepMinutes = restorativeSleepMinutes
        self.wristTempDeltaC = wristTempDeltaC
        self.respiratoryRate = respiratoryRate
        self.bloodOxygenPct = bloodOxygenPct
        self.daylightMinutes = daylightMinutes
        self.ambientNoiseDb = ambientNoiseDb
    }
}

/// 个人 14 天滚动基线
public struct PersonalBaseline: Equatable, Sendable {
    public let avgHrvMs: Double
    public let avgRestingHeartRate: Double
    public let targetSleepMinutes: Double
    public let avgRespiratoryRate: Double
    public let avgBloodOxygenPct: Double

    public init(
        avgHrvMs: Double,
        avgRestingHeartRate: Double,
        targetSleepMinutes: Double = 450,
        avgRespiratoryRate: Double = 14.2,
        avgBloodOxygenPct: Double = 98.0
    ) {
        self.avgHrvMs = avgHrvMs
        self.avgRestingHeartRate = avgRestingHeartRate
        self.targetSleepMinutes = targetSleepMinutes
        self.avgRespiratoryRate = avgRespiratoryRate
        self.avgBloodOxygenPct = avgBloodOxygenPct
    }
}

/// 五档心率区间停留时长（分钟）
public struct HeartRateZoneMinutes: Equatable, Sendable {
    public let z1Warmup: Double
    public let z2FatBurn: Double
    public let z3Aerobic: Double
    public let z4Threshold: Double
    public let z5Peak: Double

    public init(
        z1Warmup: Double = 0,
        z2FatBurn: Double = 0,
        z3Aerobic: Double = 0,
        z4Threshold: Double = 0,
        z5Peak: Double = 0
    ) {
        self.z1Warmup = z1Warmup
        self.z2FatBurn = z2FatBurn
        self.z3Aerobic = z3Aerobic
        self.z4Threshold = z4Threshold
        self.z5Peak = z5Peak
    }
}

/// 状态红黄绿灯等级
public enum ReadinessLevel: String, Equatable, Sendable {
    case green = "绿灯"
    case yellow = "黄灯"
    case red = "红灯"
}

/// 晨间恢复度评分结果
public struct RecoveryScoreResult: Equatable, Sendable {
    public let score: Int
    public let level: ReadinessLevel
    public let hrvSubScore: Int?
    public let rhrSubScore: Int?
    public let sleepSubScore: Int
    public let primaryDriver: String
}

/// 睡眠债务与入睡窗口建议
public struct SleepDebtResult: Equatable, Sendable {
    public let debtMinutes: Int
    public let recommendedBedtime: String
}

/// 夜间多指标异常预警结果
public struct AnomalyAlertResult: Equatable, Sendable {
    public let isAlertTriggered: Bool
    public let deviatedMetrics: [String]
    public let evaluatedMetricCount: Int
    public let summary: String
}

/// 最终综合行动建议
public struct ActionableAdvice: Equatable, Sendable {
    public let level: ReadinessLevel
    public let headline: String
    public let reason: String
    public let bedtimeTip: String
}
