import Foundation

/// 综合行动建议生成器（将分析数据转化为一句话可执行指南）
public enum AdviceGenerator {

    public static func generate(
        recovery: RecoveryScoreResult,
        remainingEnergy: Int,
        workoutLoad: Int,
        sleepDebt: SleepDebtResult,
        anomaly: AnomalyAlertResult
    ) -> ActionableAdvice {
        if anomaly.isAlertTriggered {
            return ActionableAdvice(
                level: .red,
                headline: "多项体征偏离基线，今日停止剧烈运动彻底休整",
                reason: "归因：\(anomaly.summary)",
                bedtimeTip: "作息：多喝温水，建议今晚 \(sleepDebt.recommendedBedtime) 前上床休息"
            )
        }

        if recovery.level == .red || remainingEnergy < 30 {
            return ActionableAdvice(
                level: .red,
                headline: "精力储备偏低，今日以拉伸散步和恢复为主",
                reason: "归因：\(recovery.primaryDriver)，当前剩余精力 \(remainingEnergy)%",
                bedtimeTip: "作息：今晚建议 \(sleepDebt.recommendedBedtime) 入睡，补齐 \(sleepDebt.debtMinutes) 分钟睡眠缺口"
            )
        }

        if recovery.level == .yellow || workoutLoad >= 55 {
            return ActionableAdvice(
                level: .yellow,
                headline: workoutLoad >= 55
                    ? "今日运动负荷已达标，晚间轻度放松不再加练"
                    : "状态平稳，适合安排中低强度有氧并控制时长",
                reason: "归因：\(recovery.primaryDriver)，当前累积负荷 \(workoutLoad)",
                bedtimeTip: "作息：建议 \(sleepDebt.recommendedBedtime) 前入睡，保持明日恢复水平"
            )
        }

        return ActionableAdvice(
            level: .green,
            headline: "体能储备充足，今天适合安排中高强度训练或突破配速",
            reason: "归因：\(recovery.primaryDriver)，夜间体征正常",
            bedtimeTip: sleepDebt.debtMinutes > 20
                ? "作息：建议 \(sleepDebt.recommendedBedtime) 入睡，顺手还清 \(sleepDebt.debtMinutes) 分钟缺口"
                : "作息：当前无明显睡眠债务，保持 \(sleepDebt.recommendedBedtime) 左右规律入睡即可"
        )
    }
}
