import SwiftUI
import SwiftData
import Charts

struct TrendsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BPReading.timestamp) private var allReadings: [BPReading]
    @StateObject private var viewModel = TrendsViewModel()
    @EnvironmentObject private var purchaseManager: PurchaseManager
    @State private var showProPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Picker("Time Range", selection: $viewModel.selectedRange) {
                        ForEach(TrendsTimeRange.allCases, id: \.self) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    if viewModel.selectedRange != .week && !purchaseManager.isProUnlocked {
                        proFeatureOverlay
                    } else {
                        trendsContent
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Trends")
            .onChange(of: viewModel.selectedRange) { _, _ in
                _ = viewModel.filterReadings(from: allReadings)
            }
            .onChange(of: allReadings) { _, newValue in
                _ = viewModel.filterReadings(from: newValue)
            }
            .onAppear {
                _ = viewModel.filterReadings(from: allReadings)
            }
        }
    }

    @ViewBuilder
    private var trendsContent: some View {
        if viewModel.filteredReadings.isEmpty {
            ContentUnavailableView(
                "No Data",
                systemImage: "chart.line.uptrend.xyaxis",
                description: Text("Record some readings to see trends.")
            )
            .padding(.top, 40)
        } else {
            bpChart

            statsGrid

            ahaDistributionSection
        }
    }

    @ViewBuilder
    private var bpChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Blood Pressure Trend")
                .font(.headline)
                .padding(.horizontal)

            Chart(viewModel.filteredReadings) { reading in
                LineMark(
                    x: .value("Date", reading.timestamp),
                    y: .value("Systolic", reading.systolic)
                )
                .foregroundStyle(.red)
                .lineStyle(StrokeStyle(lineWidth: 2))

                LineMark(
                    x: .value("Date", reading.timestamp),
                    y: .value("Diastolic", reading.diastolic)
                )
                .foregroundStyle(.blue)
                .lineStyle(StrokeStyle(lineWidth: 2))

                PointMark(
                    x: .value("Date", reading.timestamp),
                    y: .value("Systolic", reading.systolic)
                )
                .foregroundStyle(.red)
                .symbolSize(20)

                PointMark(
                    x: .value("Date", reading.timestamp),
                    y: .value("Diastolic", reading.diastolic)
                )
                .foregroundStyle(.blue)
                .symbolSize(20)
            }
            .chartYScale(domain: 40...200)
            .chartLegend {
                HStack(spacing: 16) {
                    Label("Systolic", systemImage: "circle.fill")
                        .foregroundStyle(.red)
                        .font(.caption)
                    Label("Diastolic", systemImage: "circle.fill")
                        .foregroundStyle(.blue)
                        .font(.caption)
                }
                .padding(.top, 4)
            }
            .frame(height: 220)
            .padding(.horizontal)
        }
    }

    @ViewBuilder
    private var statsGrid: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                StatCard(title: "Avg SYS", value: "\(viewModel.averageSystolic)", unit: "mmHg", color: .red)
                StatCard(title: "Avg DIA", value: "\(viewModel.averageDiastolic)", unit: "mmHg", color: .blue)
            }
            HStack(spacing: 12) {
                StatCard(title: "Avg Pulse", value: "\(viewModel.averagePulse)", unit: "BPM", color: .green)
                StatCard(title: "MAP", value: String(format: "%.1f", viewModel.map), unit: "mmHg", color: .orange)
            }
            HStack(spacing: 12) {
                StatCard(title: "SYS Range", value: "\(viewModel.minSystolic)–\(viewModel.maxSystolic)", unit: "mmHg", color: .red.opacity(0.7))
                StatCard(title: "Pulse Pressure", value: "\(viewModel.pulsePressure)", unit: "mmHg", color: .purple)
            }
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private var ahaDistributionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("AHA Category Distribution")
                .font(.headline)
                .padding(.horizontal)

            let dist = viewModel.ahaDistribution
            Chart {
                ForEach(Array(dist.enumerated()), id: \.offset) { index, item in
                    BarMark(
                        x: .value("Category", item.0.rawValue),
                        y: .value("Count", item.1)
                    )
                    .foregroundStyle(Color(hex: item.0.colorHex))
                    .annotation(position: .top) {
                        Text(String(format: "%.0f%%", item.2))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 160)
            .padding(.horizontal)
        }
    }

    @ViewBuilder
    private var proFeatureOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.fill")
                .font(.system(size: 40))
                .foregroundStyle(.orange)
            Text("Unlock Extended Trends")
                .font(.headline)
            Text("Get 30-day, 90-day, and all-time trend views with BP Tap Pro.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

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
        }
        .padding(.top, 60)
        .sheet(isPresented: $showProPaywall) {
            PaywallView()
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title2.bold())
                    .foregroundStyle(color)
                Text(unit)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
