#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手机端：元气宠物养成、连续达标勋章墙与幽默压力提醒（自动跟随系统浅色/深色外观）
public struct PhonePetAchievementsView: View {
    public let pet: VitalityPetState
    public let achievements: [AchievementProgress]
    public let burnoutAlert: BurnoutHumorAlert

    public init(
        pet: VitalityPetState,
        achievements: [AchievementProgress],
        burnoutAlert: BurnoutHumorAlert
    ) {
        self.pet = pet
        self.achievements = achievements
        self.burnoutAlert = burnoutAlert
    }

    public var body: some View {
        NavigationStack {
            List {
                if burnoutAlert.isTriggered {
                    Section("压力反弹提醒") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(burnoutAlert.title)
                                .font(.headline)
                                .foregroundStyle(.pink)
                            Text(burnoutAlert.humorousMessage)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("我的元气宠物") {
                    HStack(spacing: 14) {
                        Text(pet.emoji)
                            .font(.system(size: 44))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(pet.mood.rawValue) · 等级 \(pet.level)")
                                .font(.headline)
                            Text("专属动作：\(pet.unlockedExpression) · 能量 \(pet.energyPercent)%")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(pet.dialogue)
                                .font(.footnote)
                                .padding(.top, 2)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("连续达标成就勋章") {
                    ForEach(achievements, id: \.id) { badge in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(badge.isUnlocked ? "🏅 \(badge.title)" : badge.title)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Text(badge.isUnlocked ? "已点亮" : "\(badge.currentStreak)/\(badge.targetStreak) 天")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(badge.isUnlocked ? .green : .orange)
                            }
                            Text(badge.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            ProgressView(value: Double(min(badge.currentStreak, badge.targetStreak)), total: Double(badge.targetStreak))
                                .tint(badge.isUnlocked ? .green : .blue)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("趣味养成")
        }
    }
}
#endif
