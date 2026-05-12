import SwiftUI
import SwiftData
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @AppStorage("morningReminderEnabled") var morningReminderEnabled = false
    @AppStorage("morningReminderHour") var morningReminderHour = 8
    @AppStorage("morningReminderMinute") var morningReminderMinute = 0
    @AppStorage("eveningReminderEnabled") var eveningReminderEnabled = false
    @AppStorage("eveningReminderHour") var eveningReminderHour = 20
    @AppStorage("eveningReminderMinute") var eveningReminderMinute = 0

    let purchaseManager = PurchaseManager.shared

    func updateReminders() async {
        await NotificationService.shared.scheduleReminders(
            morningEnabled: morningReminderEnabled,
            morningHour: morningReminderHour,
            morningMinute: morningReminderMinute,
            eveningEnabled: eveningReminderEnabled,
            eveningHour: eveningReminderHour,
            eveningMinute: eveningReminderMinute
        )
    }

    func restorePurchases() async {
        await purchaseManager.restorePurchases()
    }

    func exportData(modelContext: ModelContext) -> URL? {
        do {
            let readings = try modelContext.fetch(FetchDescriptor<BPReading>(sortBy: [SortDescriptor(\.timestamp, order: .reverse)]))
            var csv = "Date,Systolic,Diastolic,Pulse,Position,Note,Category\n"
            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            dateFormatter.timeStyle = .short
            for r in readings {
                let note = r.note.replacingOccurrences(of: "\"", with: "\"\"")
                csv += "\(dateFormatter.string(from: r.timestamp)),\(r.systolic),\(r.diastolic),\(r.pulse),\(r.position.rawValue),\"\(note)\",\(r.category.rawValue)\n"
            }
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("BPTap_Export_\(Int(Date().timeIntervalSince1970)).csv")
            try csv.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
