#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手表端：睡眠债务与夜间基线异常预警页（苹果睡眠靛紫色系 + 硬件能力优雅降级）
public struct WatchSleepAnomalyView: View {
    public let sleepDebt: SleepDebtResult
    public let snapshot: DailyHealthSnapshot
    public let capabilities: HardwareCapabilities
    public let anomaly: AnomalyAlertResult

    public init(
        sleepDebt: SleepDebtResult,
        snapshot: DailyHealthSnapshot,
        capabilities: HardwareCapabilities,
        anomaly: AnomalyAlertResult
    ) {
        self.sleepDebt = sleepDebt
        self.snapshot = snapshot
        self.capabilities = capabilities
        self.anomaly = anomaly
    }

    private struct MetricCell: Identifiable {
        let id: String
        let title: String
        let value: String
        let isWarning: Bool
    }

    private var visibleCells: [MetricCell] {
        var cells: [MetricCell] = []
        if capabilities.hasWristTemperature, let temp = snapshot.wristTempDeltaC {
            cells.append(MetricCell(
                id: "temp",
                title: "腕温",
                value: String(format: "%+.1f℃", temp),
                isWarning: anomaly.deviatedMetrics.contains("手腕温度升高")
            ))
        }
        if let resp = snapshot.respiratoryRate {
            cells.append(MetricCell(
                id: "resp",
                title: "呼吸率",
                value: String(format: "%.1f次", resp),
                isWarning: anomaly.deviatedMetrics.contains("呼吸频率偏快")
            ))
        }
        if capabilities.hasBloodOxygen, let spo2 = snapshot.bloodOxygenPct {
            cells.append(MetricCell(
                id: "spo2",
                title: "血氧",
                value: "\(Int(spo2.rounded()))%",
                isWarning: anomaly.deviatedMetrics.contains("夜间血氧偏低")
            ))
        }
        if let rhr = snapshot.restingHeartRate {
            cells.append(MetricCell(
                id: "rhr",
                title: "静息",
                value: "\(Int(rhr.rounded()))次",
                isWarning: anomaly.deviatedMetrics.contains("静息心率偏高")
            ))
        }
        return cells
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                VStack(spacing: 4) {
                    HStack {
                        Text("7天睡眠债务")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(sleepDebt.debtMinutes == 0 ? "无缺口" : "欠 \(sleepDebt.debtMinutes) 分")
                            .font(.system(.caption, design: .rounded).bold())
                            .foregroundStyle(sleepDebt.debtMinutes > 30 ? .orange : .green)
                    }
                    HStack {
                        Text("今晚建议入睡")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(sleepDebt.recommendedBedtime)
                            .font(.system(.caption, design: .rounded).bold())
                            .foregroundStyle(.cyan)
                    }
                }
                .padding(9)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

                // 按当前手表传感器数量自动渲染 2~4 格（青春版与老机型不显示空白格）
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                    ForEach(visibleCells) { cell in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(cell.title)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(cell.value)
                                .font(.system(.caption, design: .rounded).bold())
                                .foregroundStyle(cell.isWarning ? .pink : .green)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .padding(.horizontal, 6)
        }
        .navigationTitle("睡眠预警")
        .containerBackground((anomaly.isAlertTriggered ? Color.pink : Color.indigo).gradient, for: .navigation)
    }
}
#endif
