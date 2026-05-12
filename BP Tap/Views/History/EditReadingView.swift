import SwiftUI
import SwiftData

struct EditReadingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let reading: BPReading

    @State private var systolicText: String
    @State private var diastolicText: String
    @State private var pulseText: String
    @State private var note: String
    @State private var position: BPPosition

    init(reading: BPReading) {
        self.reading = reading
        _systolicText = State(initialValue: "\(reading.systolic)")
        _diastolicText = State(initialValue: "\(reading.diastolic)")
        _pulseText = State(initialValue: "\(reading.pulse)")
        _note = State(initialValue: reading.note)
        _position = State(initialValue: reading.position)
    }

    private var isValid: Bool {
        guard let sys = Int(systolicText),
              let dia = Int(diastolicText),
              let pulse = Int(pulseText) else { return false }
        return sys >= 60 && sys <= 300 &&
               dia >= 40 && dia <= 200 &&
               pulse >= 30 && pulse <= 250 &&
               sys > dia
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Blood Pressure") {
                    HStack {
                        Text("Systolic")
                        Spacer()
                        TextField("120", text: $systolicText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .font(.body.bold())
                        Text("mmHg")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Diastolic")
                        Spacer()
                        TextField("80", text: $diastolicText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .font(.body.bold())
                        Text("mmHg")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Pulse")
                        Spacer()
                        TextField("72", text: $pulseText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .font(.body.bold())
                        Text("BPM")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Details") {
                    Picker("Position", selection: $position) {
                        ForEach(BPPosition.allCases, id: \.self) { pos in
                            Text(pos.rawValue).tag(pos)
                        }
                    }
                    TextField("Note", text: $note, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Edit Reading")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }

    private func saveChanges() {
        guard let sys = Int(systolicText),
              let dia = Int(diastolicText),
              let pulse = Int(pulseText) else { return }

        reading.systolic = sys
        reading.diastolic = dia
        reading.pulse = pulse
        reading.note = note
        reading.position = position

        do {
            try modelContext.save()
        } catch {
        }
    }
}
