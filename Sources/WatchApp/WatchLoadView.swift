#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手表端：自动抓取的系统运动负荷分析页（暖橙色氛围渐变，无重复运动记录按钮）
public struct WatchLoadView: View {
    public let cumulativeLoad: Int
    public let latestWorkoutName: String
    public let latestWorkoutMinutes: Int
    public let latestWorkoutKcal: Int
    public let energyDrainPct: Int
    public let zones: HeartRateZoneMinutes

    public init(
        cumulativeLoad: Int,
        latestWorkoutName: String,
        latestWorkoutMinutes: Int,
        latestWorkoutKcal: Int,
        energyDrainPct: Int,
        zones: HeartRateZoneMinutes
    ) {
        self.cumulativeLoad = cumulativeLoad
        self.latestWorkoutName = latestWorkoutName
        self.latestWorkoutMinutes = latestWorkoutMinutes
        self.latestWorkoutKcal = latestWorkoutKcal
        self.energyDrainPct = energyDrainPct
        self.zones = zones
    }

    private var loadBadge: (String, Color) {
        if cumulativeLoad == 0 { return ("尚未运动", .secondary) }
        if cumulativeLoad < 40 { return ("轻松", .green) }
        if cumulativeLoad < 75 { return ("适中", .orange) }
        return ("偏高过载", .pink)
    }

    private var zoneRatios: [(Color, CGFloat)] {
        let total = max(1.0, zones.z1Warmup + zones.z2FatBurn + zones.z3Aerobic + zones.z4Threshold + zones.z5Peak)
        return [
            (.cyan, CGFloat(zones.z1Warmup / total)),
            (.green, CGFloat(zones.z2FatBurn / total)),
            (.yellow, CGFloat(zones.z3Aerobic / total)),
            (.orange, CGFloat(zones.z4Threshold / total)),
            (.pink, CGFloat(zones.z5Peak / total))
        ]
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(cumulativeLoad)")
                        .font(.system(.title, design: .rounded).bold())
                    Text("/ 100")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(loadBadge.0)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(loadBadge.1.opacity(0.24), in: Capsule())
                        .foregroundStyle(loadBadge.1)
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(latestWorkoutName)
                            .font(.caption.weight(.semibold))
                        Spacer()
                        Text("自动抓取")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("\(latestWorkoutMinutes)分钟 · \(latestWorkoutKcal)千卡")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("-\(energyDrainPct)%")
                            .font(.system(.caption2, design: .rounded).bold())
                            .foregroundStyle(.pink)
                    }

                    // 五档心率区间分布条
                    GeometryReader { geo in
                        HStack(spacing: 2) {
                            ForEach(Array(zoneRatios.enumerated()), id: \.offset) { _, item in
                                if item.1 > 0.01 {
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(item.0)
                                        .frame(width: max(4, geo.size.width * item.1 - 2))
                                }
                            }
                        }
                    }
                    .frame(height: 8)
                }
                .padding(10)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 6)
        }
        .navigationTitle("运动负荷")
        .containerBackground(Color.orange.gradient, for: .navigation)
    }
}
#endif
