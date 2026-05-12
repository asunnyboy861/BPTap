import SwiftUI
import SwiftData

struct BPRecordingView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = BPRecordingViewModel()
    @State private var showProPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    categoryBanner

                    VStack(spacing: 16) {
                        bpInputRow(label: "Systolic", text: $viewModel.systolicText, placeholder: "120", unit: "mmHg")
                        bpInputRow(label: "Diastolic", text: $viewModel.diastolicText, placeholder: "80", unit: "mmHg")
                        bpInputRow(label: "Pulse", text: $viewModel.pulseText, placeholder: "72", unit: "BPM")
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Position")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Picker("Position", selection: $viewModel.position) {
                            ForEach(BPPosition.allCases, id: \.self) { pos in
                                Text(pos.rawValue).tag(pos)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Note")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        TextField("Optional note...", text: $viewModel.note)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal)

                    Button {
                        Task { await viewModel.save(modelContext: modelContext) }
                    } label: {
                        Text("Save Reading")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(viewModel.isValid ? Color.blue : Color.gray.opacity(0.4))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(!viewModel.isValid)
                    .padding(.horizontal)

                    if viewModel.showSaveConfirmation {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("Reading saved!")
                                .font(.subheadline)
                                .foregroundStyle(.green)
                        }
                        .transition(.opacity)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("BP Tap")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showProPaywall = true
                    } label: {
                        Image(systemName: "star.circle")
                            .foregroundStyle(.orange)
                    }
                }
            }
            .sheet(isPresented: $showProPaywall) {
                PaywallView()
            }
        }
    }

    @ViewBuilder
    private var categoryBanner: some View {
        if let cat = viewModel.currentCategory {
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color(hex: cat.colorHex))
                        .frame(width: 12, height: 12)
                    Text(cat.rawValue)
                        .font(.title3.bold())
                        .foregroundStyle(Color(hex: cat.colorHex))
                }
                Text(cat.advice)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(Color(hex: cat.colorHex).opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
            .animation(.easeInOut(duration: 0.3), value: cat.rawValue)
        }
    }

    private func bpInputRow(label: String, text: Binding<String>, placeholder: String, unit: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 70, alignment: .leading)

            TextField(placeholder, text: text)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .font(.title2.bold())

            Text(unit)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 45, alignment: .trailing)
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 122, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
