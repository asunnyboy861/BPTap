import SwiftUI
import PDFKit
import CoreGraphics

@MainActor
final class PDFService {
    static let shared = PDFService()

    private init() {}

    func generatePDF(readings: [BPReading], dateRange: ClosedRange<Date>) -> Data? {
        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 50

        let pdfMetaData: [CFString: Any] = [
            kCGPDFContextTitle: "BP Tap — Blood Pressure Report",
            kCGPDFContextCreator: "BP Tap"
        ]

        let data = NSMutableData()
        guard let consumer = CGDataConsumer(data: data as CFMutableData) else {
            return nil
        }

        var mediaBox = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        guard let context = CGContext(consumer: consumer, mediaBox: &mediaBox, pdfMetaData as CFDictionary) else {
            return nil
        }

        var y: CGFloat = margin
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium

        func beginPage() {
            var mediaBox = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
            context.beginPage(mediaBox: &mediaBox)
            y = margin
        }

        func drawLine(_ text: String, fontSize: CGFloat = 12, isBold: Bool = false, color: CGColor = CGColor(red: 0, green: 0, blue: 0, alpha: 1)) {
            let attributes: [NSAttributedString.Key: Any] = [
                .font: isBold ? UIFont.boldSystemFont(ofSize: fontSize) : UIFont.systemFont(ofSize: fontSize),
                .foregroundColor: UIColor(cgColor: color)
            ]
            let nsString = text as NSString
            nsString.draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: attributes)
            y += fontSize + 6
        }

        beginPage()

        let title = "BP Tap — Blood Pressure Report"
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 24),
            .foregroundColor: UIColor.systemBlue
        ]
        (title as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: titleAttrs)
        y += 40

        let rangeText = "\(dateFormatter.string(from: dateRange.lowerBound)) — \(dateFormatter.string(from: dateRange.upperBound))"
        let bodyAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.black]
        (rangeText as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: bodyAttrs)
        y += 30

        let generatedText = "Generated: \(dateFormatter.string(from: Date()))"
        (generatedText as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: bodyAttrs)
        y += 40

        let headerAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 16), .foregroundColor: UIColor.darkGray]
        ("Statistics Summary" as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: headerAttrs)
        y += 25

        if !readings.isEmpty {
            let avgSys = readings.map(\.systolic).reduce(0, +) / readings.count
            let avgDia = readings.map(\.diastolic).reduce(0, +) / readings.count
            let avgPulse = readings.map(\.pulse).reduce(0, +) / readings.count
            let maxSys = readings.map(\.systolic).max() ?? 0
            let minSys = readings.map(\.systolic).min() ?? 0
            let maxDia = readings.map(\.diastolic).max() ?? 0
            let minDia = readings.map(\.diastolic).min() ?? 0
            let map = Double(avgDia) + Double(avgSys - avgDia) / 3.0
            let pulsePressure = avgSys - avgDia

            let statsLines = [
                "Average: \(avgSys)/\(avgDia) mmHg · Pulse: \(avgPulse) BPM",
                "Systolic Range: \(minSys)–\(maxSys) mmHg",
                "Diastolic Range: \(minDia)–\(maxDia) mmHg",
                "MAP: \(String(format: "%.1f", map)) mmHg · Pulse Pressure: \(pulsePressure) mmHg",
                "Total Readings: \(readings.count)"
            ]
            for line in statsLines {
                (line as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: bodyAttrs)
                y += 20
            }
        } else {
            ("No readings in selected range." as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: bodyAttrs)
            y += 20
        }
        y += 20

        ("AHA Category Distribution" as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: headerAttrs)
        y += 25

        let categories: [BPCategory] = [.normal, .elevated, .highStage1, .highStage2, .crisis, .low]
        for cat in categories {
            let count = readings.filter { $0.category == cat }.count
            let pct = readings.isEmpty ? 0 : Double(count) / Double(readings.count) * 100
            let line = "\(cat.rawValue): \(count) (\(String(format: "%.0f", pct))%)"
            (line as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: bodyAttrs)
            y += 20
        }
        y += 20

        ("Readings" as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: headerAttrs)
        y += 25

        let smallBoldAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 11), .foregroundColor: UIColor.darkGray]
        ("Date                  SYS/DIA    Pulse    Category    Note" as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: smallBoldAttrs)
        y += 20

        let smallAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.black]
        let smallGrayAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.gray]
        let colX: [CGFloat] = [margin, margin + 120, margin + 220, margin + 310, margin + 390]

        let sortedReadings = readings.sorted { $0.timestamp > $1.timestamp }
        for reading in sortedReadings {
            if y > pageHeight - margin - 20 {
                context.endPage()
                beginPage()
            }

            let dateStr = dateFormatter.string(from: reading.timestamp)
            let valsStr = "\(reading.systolic)/\(reading.diastolic)"
            let pulseStr = "\(reading.pulse) BPM"
            let catStr = reading.category.rawValue
            let noteStr = reading.note.isEmpty ? "" : (reading.note.count > 20 ? String(reading.note.prefix(20)) + "…" : reading.note)

            (dateStr as NSString).draw(at: CGPoint(x: colX[0], y: pageHeight - y), withAttributes: smallAttrs)
            (valsStr as NSString).draw(at: CGPoint(x: colX[1], y: pageHeight - y), withAttributes: smallAttrs)
            (pulseStr as NSString).draw(at: CGPoint(x: colX[2], y: pageHeight - y), withAttributes: smallAttrs)
            (catStr as NSString).draw(at: CGPoint(x: colX[3], y: pageHeight - y), withAttributes: smallAttrs)
            (noteStr as NSString).draw(at: CGPoint(x: colX[4], y: pageHeight - y), withAttributes: smallGrayAttrs)
            y += 18
        }

        y += 30
        let disclaimer = "This report is for informational purposes only. Consult your healthcare provider for medical advice."
        let disclaimerAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.italicSystemFont(ofSize: 9), .foregroundColor: UIColor.gray]
        (disclaimer as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y), withAttributes: disclaimerAttrs)

        context.endPage()
        context.closePDF()

        return data as Data
    }
}
