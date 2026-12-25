import Foundation

/// 运动负荷与日间剩余精力电量计算引擎
public enum EnergyAndLoadEngine {

    /// 根据自动抓取的系统运动五档心率时长计算训练负荷（0-100）
    /// 支持高温高湿天气的心率漂移校正，避免误判过劳
    public static func calculateWorkoutLoad(
        zones: HeartRateZoneMinutes,
        ambientTempC: Double = 22.0
    ) -> Int {
        let rawPoints =
            zones.z1Warmup * 0.6 +
            zones.z2FatBurn * 1.1 +
            zones.z3Aerobic * 1.8 +
            zones.z4Threshold * 3.0 +
            zones.z5Peak * 4.5

        let heatCorrection: Double
        if ambientTempC > 26.0 {
            let steps = (ambientTempC - 26.0) / 2.0
            heatCorrection = max(0.85, 1.0 - steps * 0.03)
        } else {
            heatCorrection = 1.0
        }

        let normalized = min(100.0, rawPoints * heatCorrection * 0.65)
        return Int(normalized.rounded())
    }

    /// 计算当前剩余精力电量（0-100%）
    public static func calculateRemainingEnergy(
        morningRecoveryScore: Int,
        cumulativeWorkoutLoad: Int,
        highStressHours: Double,
        ambientNoiseDb: Double
    ) -> Int {
        let workoutDrain = Double(cumulativeWorkoutLoad) * 0.55
        let stressDrain = max(0, highStressHours) * 4.0
        let noiseDrain = ambientNoiseDb >= 75.0 ? 4.0 : 0.0

        let remaining = Double(morningRecoveryScore) - workoutDrain - stressDrain - noiseDrain
        return Int(max(5.0, min(100.0, remaining)).rounded())
    }
}
