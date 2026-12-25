#if canImport(SwiftUI) && canImport(WidgetKit)
import SwiftUI
import WidgetKit
import HealthEngine

/// 表盘小组件与智能叠放卡片时间线数据
public struct HealthWidgetEntry: TimelineEntry {
    public let date: Date
    public let recoveryScore: Int
    public let remainingEnergy: Int
    public let level: ReadinessLevel
    public let shortAdvice: String
    public let recommendedBedtime: String

    public init(
        date: Date = Date(),
        recoveryScore: Int,
        remainingEnergy: Int,
        level: ReadinessLevel,
        shortAdvice: String,
        recommendedBedtime: String
    ) {
        self.date = date
        self.recoveryScore = recoveryScore
        self.remainingEnergy = remainingEnergy
        self.level = level
        self.shortAdvice = shortAdvice
        self.recommendedBedtime = recommendedBedtime
    }
}

/// 适配圆形表盘组件与矩形智能叠放卡片
public struct HealthComplicationView: View {
    @Environment(\.widgetFamily) private var family
    public let entry: HealthWidgetEntry

    public init(entry: HealthWidgetEntry) {
        self.entry = entry
    }

    private var accent: Color {
        switch entry.level {
        case .green: return .green
        case .yellow: return .orange
        case .red: return .pink
        }
    }

    public var body: some View {
        switch family {
        case .accessoryCircular:
            Gauge(value: Double(entry.recoveryScore), in: 0...100) {
                Text("精力")
            } currentValueLabel: {
                Text("\(entry.recoveryScore)")
                    .font(.system(.body, design: .rounded).bold())
            }
            .gaugeStyle(.accessoryCircular)
            .tint(accent)

        default:
            // 智能叠放与模块化矩形大组件
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text("今日精力 \(entry.recoveryScore)")
                        .font(.system(.caption, design: .rounded).bold())
                        .foregroundStyle(accent)
                    Spacer()
                    Text("剩 \(entry.remainingEnergy)%")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(entry.shortAdvice)
                    .font(.caption2)
                    .lineLimit(1)
                Text("建议入睡 \(entry.recommendedBedtime)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
#endif
