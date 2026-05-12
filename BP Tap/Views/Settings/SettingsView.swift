import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = SettingsViewModel()
    @EnvironmentObject private var purchaseManager: PurchaseManager
    @State private var showPaywall = false
    @State private var healthKitAuthorized = false
    @State private var exportItem: ShareItem?

    private let githubUser = "asunnyboy861"

    var body: some View {
        NavigationStack {
            Form {
                proSection
                healthKitSection
                remindersSection
                dataSection
                supportSection
                aboutSection
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .sheet(item: $exportItem) { item in
                ActivityViewController(activityItems: [item.url])
            }
        }
    }

    @ViewBuilder
    private var proSection: some View {
        Section {
            if purchaseManager.isProUnlocked {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                    Text("BP Tap Pro")
                        .font(.headline)
                    Spacer()
                    Text("Active")
                        .font(.subheadline)
                        .foregroundStyle(.green)
                }
            } else {
                Button {
                    showPaywall = true
                } label: {
                    HStack {
                        Image(systemName: "star.circle.fill")
                            .foregroundStyle(.orange)
                        Text("Upgrade to Pro")
                            .font(.headline)
                            .foregroundStyle(.orange)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        } header: {
            Text("Pro")
        }
    }

    @ViewBuilder
    private var healthKitSection: some View {
        Section {
            HStack {
                Image(systemName: "heart.text.square")
                    .foregroundStyle(.red)
                Text("HealthKit Sync")
                Spacer()
                Text(healthKitAuthorized ? "On" : "Off")
                    .foregroundStyle(healthKitAuthorized ? .green : .secondary)
            }

            Button {
                Task {
                    healthKitAuthorized = await HealthKitService.shared.requestAuthorization()
                }
            } label: {
                Text(healthKitAuthorized ? "Re-authorize HealthKit" : "Enable HealthKit")
            }
        } header: {
            Text("Health")
        }
    }

    @ViewBuilder
    private var remindersSection: some View {
        Section {
            Toggle("Morning Reminder", isOn: $viewModel.morningReminderEnabled)
                .onChange(of: viewModel.morningReminderEnabled) { _, _ in
                    Task { await viewModel.updateReminders() }
                }

            if viewModel.morningReminderEnabled {
                DatePicker("Morning Time", selection: Binding(
                    get: {
                        Calendar.current.date(bySettingHour: viewModel.morningReminderHour, minute: viewModel.morningReminderMinute, second: 0, of: Date()) ?? Date()
                    },
                    set: { date in
                        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                        viewModel.morningReminderHour = components.hour ?? 8
                        viewModel.morningReminderMinute = components.minute ?? 0
                        Task { await viewModel.updateReminders() }
                    }
                ), displayedComponents: .hourAndMinute)
            }

            Toggle("Evening Reminder", isOn: $viewModel.eveningReminderEnabled)
                .onChange(of: viewModel.eveningReminderEnabled) { _, _ in
                    Task { await viewModel.updateReminders() }
                }

            if viewModel.eveningReminderEnabled {
                DatePicker("Evening Time", selection: Binding(
                    get: {
                        Calendar.current.date(bySettingHour: viewModel.eveningReminderHour, minute: viewModel.eveningReminderMinute, second: 0, of: Date()) ?? Date()
                    },
                    set: { date in
                        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                        viewModel.eveningReminderHour = components.hour ?? 20
                        viewModel.eveningReminderMinute = components.minute ?? 0
                        Task { await viewModel.updateReminders() }
                    }
                ), displayedComponents: .hourAndMinute)
            }
        } header: {
            Text("Reminders")
        } footer: {
            if !purchaseManager.isProUnlocked {
                Text("Reminders require BP Tap Pro.")
            }
        }
        .disabled(!purchaseManager.isProUnlocked)
    }

    @ViewBuilder
    private var dataSection: some View {
        Section {
            NavigationLink {
                PDFExportView()
            } label: {
                Label("PDF Report", systemImage: "doc.richtext")
            }

            Button {
                if let url = viewModel.exportData(modelContext: modelContext) {
                    exportItem = ShareItem(url: url)
                }
            } label: {
                Label("Export Data (CSV)", systemImage: "square.and.arrow.up")
            }
        } header: {
            Text("Data")
        }
    }

    @ViewBuilder
    private var supportSection: some View {
        Section {
            NavigationLink {
                ContactSupportView()
            } label: {
                Label("Contact Support", systemImage: "envelope")
            }

            Link(destination: URL(string: "https://\(githubUser).github.io/BPTap/support.html")!) {
                Label("Support Page", systemImage: "questionmark.circle")
            }

            Link(destination: URL(string: "https://\(githubUser).github.io/BPTap/privacy.html")!) {
                Label("Privacy Policy", systemImage: "hand.raised")
            }

            Link(destination: URL(string: "https://\(githubUser).github.io/BPTap/terms.html")!) {
                Label("Terms of Use", systemImage: "doc.text")
            }

            if !purchaseManager.isProUnlocked {
                Button {
                    Task { await viewModel.restorePurchases() }
                } label: {
                    Label("Restore Purchases", systemImage: "arrow.uturn.backward")
                }
            }
        } header: {
            Text("Support & Legal")
        }
    }

    @ViewBuilder
    private var aboutSection: some View {
        Section {
            HStack {
                Text("Version")
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("About")
        }
    }
}

struct ShareItem: Identifiable {
    let id = UUID()
    let url: URL
}

struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
