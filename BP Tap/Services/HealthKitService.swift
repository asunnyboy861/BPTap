import Foundation
import HealthKit

@MainActor
final class HealthKitService {
    static let shared = HealthKitService()

    private let healthStore = HKHealthStore()

    private var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    private let systolicType = HKQuantityType(.bloodPressureSystolic)
    private let diastolicType = HKQuantityType(.bloodPressureDiastolic)
    private let heartRateType = HKQuantityType(.heartRate)

    var isAuthorized = false

    private init() {}

    func requestAuthorization() async -> Bool {
        guard isAvailable else { return false }

        do {
            try await healthStore.requestAuthorization(toShare: [systolicType, diastolicType, heartRateType], read: [systolicType, diastolicType, heartRateType])
            isAuthorized = true
            return true
        } catch {
            return false
        }
    }

    func saveReading(systolic: Int, diastolic: Int, pulse: Int, date: Date) async {
        guard isAuthorized else { return }

        let systolicQuantity = HKQuantity(unit: .millimeterOfMercury(), doubleValue: Double(systolic))
        let diastolicQuantity = HKQuantity(unit: .millimeterOfMercury(), doubleValue: Double(diastolic))
        let pulseQuantity = HKQuantity(unit: .count().unitDivided(by: .minute()), doubleValue: Double(pulse))

        let systolicSample = HKQuantitySample(type: systolicType, quantity: systolicQuantity, start: date, end: date)
        let diastolicSample = HKQuantitySample(type: diastolicType, quantity: diastolicQuantity, start: date, end: date)
        let pulseSample = HKQuantitySample(type: heartRateType, quantity: pulseQuantity, start: date, end: date)

        let bpCorrelationType = HKCorrelationType(.bloodPressure)
        let bpCorrelation = HKCorrelation(type: bpCorrelationType, start: date, end: date, objects: [systolicSample, diastolicSample])

        do {
            try await healthStore.save([bpCorrelation, pulseSample])
        } catch {
        }
    }

    func deleteReading(id: UUID, date: Date) async {
        guard isAuthorized else { return }

        let predicate = HKQuery.predicateForObjects(withMetadataKey: HKMetadataKeyExternalUUID, operatorType: .equalTo, value: id.uuidString)

        let types: [HKSampleType] = [systolicType, diastolicType, heartRateType, HKCorrelationType(.bloodPressure)]
        for type in types {
            do {
                try await healthStore.deleteObjects(of: type, predicate: predicate)
            } catch {
            }
        }
    }

    func fetchRecentReadings(days: Int = 30) async -> [BPReading] {
        guard isAuthorized else { return [] }

        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: Date(), options: .strictStartDate)

        let correlationType = HKCorrelationType(.bloodPressure)
        let query = HKCorrelationQuery(type: correlationType, predicate: predicate, samplePredicates: nil) { _, correlations, _ in
        }

        healthStore.execute(query)
        return []
    }
}
