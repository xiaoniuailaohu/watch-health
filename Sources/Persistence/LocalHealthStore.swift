#if canImport(SwiftData)
import Foundation
import SwiftData
import HealthEngine

/// 每日健康分析记录持久化模型（用于 14 天基线与 30 天趋势曲线）
@available(iOS 17.0, watchOS 10.0, *)
@Model
public final class DailyRecordEntity {
    @Attribute(.unique) public var dayKey: String // 例如 "2026-12-25"
    public var date: Date
    public var recoveryScore: Int
    public var workoutLoad: Int
    public var sleepMinutes: Double
    public var restorativeSleepMinutes: Double
    public var hrvMs: Double?
    public var restingHeartRate: Double?
    public var bedtimeHour: Double
    public var wakeHour: Double
    public var daylightMinutes: Double
    public var ambientNoiseDb: Double
    public var peakStressScore: Int

    public init(
        dayKey: String,
        date: Date,
        recoveryScore: Int,
        workoutLoad: Int,
        sleepMinutes: Double,
        restorativeSleepMinutes: Double,
        hrvMs: Double?,
        restingHeartRate: Double?,
        bedtimeHour: Double,
        wakeHour: Double,
        daylightMinutes: Double,
        ambientNoiseDb: Double,
        peakStressScore: Int
    ) {
        self.dayKey = dayKey
        self.date = date
        self.recoveryScore = recoveryScore
        self.workoutLoad = workoutLoad
        self.sleepMinutes = sleepMinutes
        self.restorativeSleepMinutes = restorativeSleepMinutes
        self.hrvMs = hrvMs
        self.restingHeartRate = restingHeartRate
        self.bedtimeHour = bedtimeHour
        self.wakeHour = wakeHour
        self.daylightMinutes = daylightMinutes
        self.ambientNoiseDb = ambientNoiseDb
        self.peakStressScore = peakStressScore
    }

    public func toTrendPoint() -> DailyTrendPoint {
        DailyTrendPoint(
            date: date,
            recoveryScore: recoveryScore,
            workoutLoad: workoutLoad,
            sleepMinutes: sleepMinutes,
            hrvMs: hrvMs ?? 60,
            restingHeartRate: restingHeartRate ?? 58,
            bedtimeHour: bedtimeHour
        )
    }
}

/// 每日轻量习惯打卡记录（用于习惯归因模型量化加减分）
@available(iOS 17.0, watchOS 10.0, *)
@Model
public final class HabitLogEntity {
    @Attribute(.unique) public var dayKey: String
    public var date: Date
    public var habitRawValues: [String]

    public init(dayKey: String, date: Date, habits: Set<HabitTag>) {
        self.dayKey = dayKey
        self.date = date
        self.habitRawValues = habits.map(\.rawValue)
    }

    public var habits: Set<HabitTag> {
        Set(habitRawValues.compactMap(HabitTag.init(rawValue:)))
    }
}

/// 噗噗豚成长等级与已点亮勋章持久化记录
@available(iOS 17.0, watchOS 10.0, *)
@Model
public final class PetProgressEntity {
    @Attribute(.unique) public var profileId: String
    public var totalHealthyDays: Int
    public var unlockedBadgeIds: [String]
    public var updatedAt: Date

    public init(
        profileId: String = "default",
        totalHealthyDays: Int = 0,
        unlockedBadgeIds: [String] = [],
        updatedAt: Date = Date()
    ) {
        self.profileId = profileId
        self.totalHealthyDays = totalHealthyDays
        self.unlockedBadgeIds = unlockedBadgeIds
        self.updatedAt = updatedAt
    }
}

/// 本机数据仓储工厂（纯本地存储，不依赖外部云服务）
@available(iOS 17.0, watchOS 10.0, *)
public enum LocalHealthContainer {
    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([
            DailyRecordEntity.self,
            HabitLogEntity.self,
            PetProgressEntity.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [config])
    }
}
#endif
