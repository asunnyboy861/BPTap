import SwiftUI
import SwiftData
import Combine

@MainActor
final class BPRecordingViewModel: ObservableObject {
    @Published var systolicText = ""
    @Published var diastolicText = ""
    @Published var pulseText = ""
    @Published var note = ""
    @Published var position: BPPosition = .sitting
    @Published var showSaveConfirmation = false
    @Published var errorMessage: String?

    var currentCategory: BPCategory? {
        let sys = Int(systolicText) ?? 0
        let dia = Int(diastolicText) ?? 0
        guard sys > 0 && dia > 0 else { return nil }
        return BPCategory.classify(systolic: sys, diastolic: dia)
    }

    var isValid: Bool {
        guard let sys = Int(systolicText),
              let dia = Int(diastolicText),
              let pulse = Int(pulseText) else { return false }
        return sys >= 60 && sys <= 300 &&
               dia >= 40 && dia <= 200 &&
               pulse >= 30 && pulse <= 250 &&
               sys > dia
    }

    func save(modelContext: ModelContext) async {
        guard isValid else { return }

        let sys = Int(systolicText)!
        let dia = Int(diastolicText)!
        let pulse = Int(pulseText)!

        let reading = BPReading(
            systolic: sys,
            diastolic: dia,
            pulse: pulse,
            note: note,
            position: position
        )

        modelContext.insert(reading)

        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
            return
        }

        await HealthKitService.shared.saveReading(systolic: sys, diastolic: dia, pulse: pulse, date: reading.timestamp)

        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        showSaveConfirmation = true

        systolicText = ""
        diastolicText = ""
        pulseText = ""
        note = ""
        position = .sitting

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.showSaveConfirmation = false
        }
    }
}
