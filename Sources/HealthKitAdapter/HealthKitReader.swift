#if canImport(HealthKit)
import Foundation
import HealthKit
import HealthEngine

/// 苹果系统健康只读抓取适配层（仅读取，不写入重复运动记录）
public final class HealthKitReader {
    private let store = HKHealthStore()

    public init() {}

    public var readTypes: Set<HKObjectType> {
        var types: Set<HKObjectType> = [
            HKObjectType.workoutType(),
            HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
        ]
        let quantityIds: [HKQuantityTypeIdentifier] = [
            .heartRate,
            .restingHeartRate,
            .heartRateVariabilitySDNN,
            .respiratoryRate,
            .oxygenSaturation,
            .vo2Max,
            .heartRateRecoveryOneMinute,
            .timeInDaylight,
            .environmentalAudioExposure,
            .activeEnergyBurned
        ]
        for id in quantityIds {
            if let q = HKObjectType.quantityType(forIdentifier: id) {
                types.insert(q)
            }
        }
        if #available(iOS 16.0, watchOS 9.0, *),
           let wristTemp = HKObjectType.quantityType(forIdentifier: .appleSleepingWristTemperature) {
            types.insert(wristTemp)
        }
        return types
    }

    public func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        try await store.requestAuthorization(toShare: [], read: readTypes)
    }
}
#endif
