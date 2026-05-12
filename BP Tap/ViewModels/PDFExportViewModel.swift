import SwiftUI
import SwiftData
import Combine

@MainActor
final class PDFExportViewModel: ObservableObject {
    @Published var startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date())!
    @Published var endDate = Date()
    @Published var isGenerating = false
    @Published var pdfData: Data?
    @Published var errorMessage: String?

    var dateRange: ClosedRange<Date> {
        startDate...endDate
    }

    func generatePDF(readings: [BPReading]) {
        isGenerating = true
        defer { isGenerating = false }

        let filtered = readings.filter { $0.timestamp >= startDate && $0.timestamp <= endDate }
        pdfData = PDFService.shared.generatePDF(readings: filtered, dateRange: dateRange)

        if pdfData == nil {
            errorMessage = "Failed to generate PDF."
        }
    }
}
