#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手表端：元气宠物能量槽与最新勋章互动页
public struct WatchPetBadgeView: View {
    public let pet: VitalityPetState
    public let latestBadge: AchievementProgress?
    public let burnoutAlert: BurnoutHumorAlert
    @State private var bounce = false

    public init(
        pet: VitalityPetState,
        latestBadge: AchievementProgress?,
        burnoutAlert: BurnoutHumorAlert
    ) {
        self.pet = pet
        self.latestBadge = latestBadge
        self.burnoutAlert = burnoutAlert
    }

    private var moodColor: Color {
        switch pet.mood {
        case .energetic: return .green
        case .calm: return .cyan
        case .sleepy: return .orange
        case .resting: return .pink
        }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) {
                        bounce.toggle()
                    }
                } label: {
                    VStack(spacing: 4) {
                        Text(pet.emoji)
                            .font(.system(size: 36))
                            .scaleEffect(bounce ? 1.18 : 1.0)
                        Text("\(pet.mood.rawValue) · Lv.\(pet.level)")
                            .font(.system(.caption, design: .rounded).bold())
                            .foregroundStyle(moodColor)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                }
                .buttonStyle(.plain)

                Text(burnoutAlert.isTriggered ? burnoutAlert.humorousMessage : pet.dialogue)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)

                if let badge = latestBadge {
                    HStack {
                        Text(badge.isUnlocked ? "🏅 \(badge.title)" : "进度：\(badge.title)")
                            .font(.caption2.weight(.semibold))
                        Spacer()
                        Text("\(badge.currentStreak)/\(badge.targetStreak)")
                            .font(.system(.caption2, design: .rounded).bold())
                            .foregroundStyle(badge.isUnlocked ? .green : .orange)
                    }
                    .padding(8)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(.horizontal, 6)
        }
        .navigationTitle("元气宠物")
        .containerBackground(moodColor.gradient, for: .navigation)
    }
}
#endif
