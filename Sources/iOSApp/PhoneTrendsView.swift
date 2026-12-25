#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手机端：7天 / 30天长期趋势与跨指标关联分析页（自动跟随系统浅色/深色外观）
public struct PhoneTrendsView: View {
    @State private var selectedDays: Int = 7
    public let points7Days: [DailyTrendPoint]
    public let points30Days: [DailyTrendPoint]

    public init(points7Days: [DailyTrendPoint], points30Days: [DailyTrendPoint]) {
        self.points7Days = points7Days
        self.points30Days = points30Days
    }

    private var activePoints: [DailyTrendPoint] {
        selectedDays == 7 ? points7Days : points30Days
    }

    private var report: TrendReport {
        TrendCorrelationEngine.buildReport(points: activePoints)
    }

    public var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("统计周期", selection: $selectedDays) {
                        Text("近 7 天").tag(7)
                        Text("近 30 天").tag(30)
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                }

                Section("恢复度与运动负荷双曲线") {
                    VStack(alignment: .leading, spacing: 10) {
                        GeometryReader { geo in
                            let w = geo.size.width
                            let h = geo.size.height
                            ZStack {
                                // 恢复度折线（系统绿）
                                trendPath(values: activePoints.map { Double($0.recoveryScore) }, width: w, height: h)
                                    .stroke(Color.green, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                                // 运动负荷折线（系统橙虚线）
                                trendPath(values: activePoints.map { Double($0.workoutLoad) }, width: w, height: h)
                                    .stroke(Color.orange, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [4, 3]))
                            }
                        }
                        .frame(height: 120)

                        HStack {
                            Label("恢复均值 \(report.averageRecovery)", systemImage: "circle.fill")
                                .font(.caption)
                                .foregroundStyle(.green)
                            Spacer()
                            Label("负荷均值 \(report.averageWorkoutLoad)", systemImage: "circle.fill")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section("自动发现的跨指标关联") {
                    if report.insights.isEmpty {
                        Text("持续佩戴 6 天以上将自动提炼个人睡眠、心肺与恢复规律。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(Array(report.insights.enumerated()), id: \.offset) { _, insight in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(insight.title)
                                    .font(.subheadline.weight(.semibold))
                                Text(insight.detail)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .navigationTitle("趋势")
        }
    }

    private func trendPath(values: [Double], width: CGFloat, height: CGFloat) -> Path {
        Path { path in
            guard values.count >= 2 else { return }
            let step = width / CGFloat(values.count - 1)
            for (idx, val) in values.enumerated() {
                let x = CGFloat(idx) * step
                let y = height * (1.0 - CGFloat(max(0, min(100, val))) / 100.0)
                if idx == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
        }
    }
}
#endif
