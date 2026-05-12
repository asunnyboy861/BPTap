import SwiftUI
import SwiftData
import Combine

enum TrendsTimeRange: String, CaseIterable {
    case week = "7 Days"
    case month = "30 Days"
    case quarter = "90 Days"
    case all = "All"

    var days: Int? {
        switch self {
        case .week: return 7
        case .month: return 30
        case .quarter: return 90
        case .all: return nil
        }
    }
}

@MainActor
final class TrendsViewModel: ObservableObject {
    @Published var selectedRange: TrendsTimeRange = .week

    var filteredReadings: [BPReading] = []

    var averageSystolic: Int {
        guard !filteredReadings.isEmpty else { return 0 }
        let sum = filteredReadings.map(\.systolic).reduce(0, +)
        return sum / filteredReadings.count
    }

    var averageDiastolic: Int {
        guard !filteredReadings.isEmpty else { return 0 }
        let sum = filteredReadings.map(\.diastolic).reduce(0, +)
        return sum / filteredReadings.count
    }

    var averagePulse: Int {
        guard !filteredReadings.isEmpty else { return 0 }
        let sum = filteredReadings.map(\.pulse).reduce(0, +)
        return sum / filteredReadings.count
    }

    var maxSystolic: Int { filteredReadings.map(\.systolic).max() ?? 0 }
    var minSystolic: Int { filteredReadings.map(\.systolic).min() ?? 0 }
    var maxDiastolic: Int { filteredReadings.map(\.diastolic).max() ?? 0 }
    var minDiastolic: Int { filteredReadings.map(\.diastolic).min() ?? 0 }

    var map: Double {
        guard !filteredReadings.isEmpty else { return 0 }
        return Double(averageDiastolic) + Double(averageSystolic - averageDiastolic) / 3.0
    }

    var pulsePressure: Int {
        averageSystolic - averageDiastolic
    }

    var ahaDistribution: [(BPCategory, Int, Double)] {
        let total = filteredReadings.count
        return BPCategory.allCases.compactMap { cat in
            let count = filteredReadings.filter { $0.category == cat }.count
            if count == 0 { return nil }
            let pct = Double(count) / Double(total) * 100
            return (cat, count, pct)
        }
    }

    func filterReadings(from allReadings: [BPReading]) -> [BPReading] {
        let sorted = allReadings.sorted { $0.timestamp < $1.timestamp }
        if let days = selectedRange.days {
            let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
            filteredReadings = sorted.filter { $0.timestamp >= cutoff }
        } else {
            filteredReadings = sorted
        }
        return filteredReadings
    }
}
