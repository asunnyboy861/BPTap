import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BPReading.timestamp, order: .reverse) private var allReadings: [BPReading]
    @StateObject private var viewModel = HistoryViewModel()
    @State private var editingReading: BPReading?

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.groupedByDate.isEmpty {
                    ContentUnavailableView(
                        "No Readings Yet",
                        systemImage: "heart.text.square",
                        description: Text("Tap Record to add your first blood pressure reading.")
                    )
                } else {
                    List {
                        ForEach(viewModel.groupedByDate, id: \.0) { dateLabel, readings in
                            Section {
                                ForEach(readings) { reading in
                                    ReadingRow(reading: reading)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            editingReading = reading
                                        }
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                viewModel.deleteReading(reading, modelContext: modelContext)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            } header: {
                                HStack {
                                    Text(dateLabel)
                                    Spacer()
                                    Text("\(readings.count) readings")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("History")
            .searchable(text: $viewModel.searchText, prompt: "Search readings...")
            .sheet(item: $editingReading) { reading in
                EditReadingView(reading: reading)
            }
            .onChange(of: allReadings) { _, newValue in
                viewModel.readings = newValue
            }
            .onAppear {
                viewModel.readings = allReadings
            }
        }
    }
}

struct ReadingRow: View {
    let reading: BPReading

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: reading.category.colorHex))
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text("\(reading.systolic)/\(reading.diastolic)")
                        .font(.title3.bold())
                    Text("mmHg")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if !reading.note.isEmpty {
                    Text(reading.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(reading.pulse) BPM")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(reading.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}
