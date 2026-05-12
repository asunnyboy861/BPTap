import SwiftUI
import SwiftData

struct PDFExportView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BPReading.timestamp, order: .reverse) private var allReadings: [BPReading]
    @StateObject private var viewModel = PDFExportViewModel()
    @StateObject private var purchaseManager = PurchaseManager.shared
    @State private var showProPaywall = false

    var body: some View {
        NavigationStack {
            Group {
                if purchaseManager.isProUnlocked {
                    proContent
                } else {
                    lockedContent
                }
            }
            .navigationTitle("PDF Report")
        }
    }

    @ViewBuilder
    private var proContent: some View {
        Form {
            Section("Date Range") {
                DatePicker("Start", selection: $viewModel.startDate, displayedComponents: .date)
                DatePicker("End", selection: $viewModel.endDate, displayedComponents: .date)
            }

            Section {
                let filtered = allReadings.filter { $0.timestamp >= viewModel.startDate && $0.timestamp <= viewModel.endDate }
                HStack {
                    Text("Readings in range")
                    Spacer()
                    Text("\(filtered.count)")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button {
                    viewModel.generatePDF(readings: allReadings)
                } label: {
                    if viewModel.isGenerating {
                        ProgressView()
                    } else {
                        Label("Generate PDF Report", systemImage: "doc.richtext")
                    }
                }
                .disabled(viewModel.isGenerating)
            }

            if let data = viewModel.pdfData {
                Section {
                    ShareLink(
                        item: data,
                        preview: SharePreview("BP Tap Report.pdf", image: Image(systemName: "doc.richtext"))
                    ) {
                        Label("Share Report", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var lockedContent: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "doc.richtext.fill")
                .font(.system(size: 50))
                .foregroundStyle(.orange)

            Text("PDF Export")
                .font(.title2.bold())

            Text("Generate and share professional blood pressure reports with your healthcare provider.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button {
                showProPaywall = true
            } label: {
                Text("Upgrade to Pro")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(.orange)
                    .clipShape(Capsule())
            }

            Spacer()
        }
        .sheet(isPresented: $showProPaywall) {
            PaywallView()
        }
    }
}
