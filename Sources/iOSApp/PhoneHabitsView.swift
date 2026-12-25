#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手机端：个性化习惯影响归因与明日恢复分实时预测页
public struct PhoneHabitsView: View {
    public let baselineScore: Int
    public let impacts: [HabitImpactSummary]
    @State private var todayHabits: Set<HabitTag>

    public init(
        baselineScore: Int,
        impacts: [HabitImpactSummary],
        initialTodayHabits: Set<HabitTag> = [.earlyBedtime, .adequateDaylight]
    ) {
        self.baselineScore = baselineScore
        self.impacts = impacts
        self._todayHabits = State(initialValue: initialTodayHabits)
    }

    private var predictedTomorrow: Int {
        HabitImpactEngine.predictTomorrowScore(
            baselineScore: baselineScore,
            todayHabits: todayHabits,
            impacts: impacts
        )
    }

    public var body: some View {
        NavigationStack {
            List {
                Section("明日恢复分实时预测") {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("基于今日已勾选习惯推算")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Text("勾选下方行为，实时观察对明天状态的影响")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(predictedTomorrow) 分")
                            .font(.system(.title2, design: .rounded).bold())
                            .foregroundStyle(predictedTomorrow >= 75 ? .green : (predictedTomorrow >= 60 ? .orange : .pink))
                    }
                    .padding(.vertical, 4)
                }

                Section("今日行为轻量打卡") {
                    ForEach(HabitTag.allCases, id: \.self) { tag in
                        Toggle(tag.rawValue, isOn: binding(for: tag))
                    }
                }

                Section("个人模型量化影响（近 30 天）") {
                    ForEach(impacts, id: \.habit) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.habit.rawValue)
                                    .font(.subheadline.weight(.medium))
                                Text(item.explanation)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(item.averageScoreDelta >= 0 ? "+\(item.averageScoreDelta) 分" : "\(item.averageScoreDelta) 分")
                                .font(.system(.subheadline, design: .rounded).bold())
                                .foregroundStyle(item.averageScoreDelta >= 0 ? .green : .pink)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .navigationTitle("习惯")
        }
    }

    private func binding(for tag: HabitTag) -> Binding<Bool> {
        Binding(
            get: { todayHabits.contains(tag) },
            set: { isOn in
                if isOn {
                    todayHabits.insert(tag)
                } else {
                    todayHabits.remove(tag)
                }
            }
        )
    }
}
#endif
