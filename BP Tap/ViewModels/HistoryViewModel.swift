import SwiftUI
import SwiftData
import Combine

@MainActor
final class HistoryViewModel: ObservableObject {
    @Published var searchText = ""

    var filteredReadings: [BPReading] {
        let base = readings.sorted { $0.timestamp > $1.timestamp }
        if searchText.isEmpty { return base }
        return base.filter { reading in
            let noteMatch = reading.note.localizedCaseInsensitiveContains(searchText)
            let valueMatch = "\(reading.systolic)/\(reading.diastolic)".contains(searchText) ||
                            "\(reading.pulse)".contains(searchText) ||
                            reading.category.rawValue.localizedCaseInsensitiveContains(searchText)
            return noteMatch || valueMatch
        }
    }

    var readings: [BPReading] = []

    var groupedByDate: [(String, [BPReading])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredReadings) { reading in
            calendar.startOfDay(for: reading.timestamp)
        }
        return grouped
            .sorted { $0.key > $1.key }
            .map { (date, readings) in
                let formatter = DateFormatter()
                if calendar.isDateInToday(date) {
                    formatter.dateStyle = .medium
                    return ("Today — \(formatter.string(from: date))", readings)
                } else if calendar.isDateInYesterday(date) {
                    return ("Yesterday", readings)
                } else {
                    formatter.dateStyle = .medium
                    return (formatter.string(from: date), readings)
                }
            }
    }

    func deleteReading(_ reading: BPReading, modelContext: ModelContext) {
        modelContext.delete(reading)
        do {
            try modelContext.save()
        } catch {
        }
    }

    func updateReading(_ reading: BPReading, systolic: Int, diastolic: Int, pulse: Int, note: String, position: BPPosition, modelContext: ModelContext) {
        reading.systolic = systolic
        reading.diastolic = diastolic
        reading.pulse = pulse
        reading.note = note
        reading.position = position
        do {
            try modelContext.save()
        } catch {
        }
    }
}
