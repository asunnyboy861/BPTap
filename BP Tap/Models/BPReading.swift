import Foundation
import SwiftData

enum BPPosition: String, Codable, CaseIterable {
    case sitting = "Sitting"
    case standing = "Standing"
    case lying = "Lying"
}

enum BPCategory: String, CaseIterable {
    case normal = "Normal"
    case elevated = "Elevated"
    case highStage1 = "High Stage 1"
    case highStage2 = "High Stage 2"
    case crisis = "Crisis"
    case low = "Low"

    var colorHex: String {
        switch self {
        case .normal: return "#34C759"
        case .elevated: return "#FFCC00"
        case .highStage1: return "#FF9500"
        case .highStage2: return "#FF3B30"
        case .crisis: return "#D32F2F"
        case .low: return "#007AFF"
        }
    }

    var advice: String {
        switch self {
        case .normal: return "Your BP is in a healthy range."
        case .elevated: return "Consider lifestyle changes."
        case .highStage1: return "Talk to your doctor."
        case .highStage2: return "Seek medical attention."
        case .crisis: return "Seek emergency care immediately!"
        case .low: return "BP may be too low. Consult doctor."
        }
    }

    static func classify(systolic: Int, diastolic: Int) -> BPCategory {
        if systolic > 180 || diastolic > 120 { return .crisis }
        if systolic >= 140 || diastolic >= 90 { return .highStage2 }
        if systolic >= 130 || diastolic >= 80 { return .highStage1 }
        if systolic >= 120 && diastolic < 80 { return .elevated }
        if systolic < 90 || diastolic < 60 { return .low }
        return .normal
    }
}

@Model
final class BPReading {
    var id: UUID
    var systolic: Int
    var diastolic: Int
    var pulse: Int
    var timestamp: Date
    var note: String
    var position: BPPosition

    var category: BPCategory {
        BPCategory.classify(systolic: systolic, diastolic: diastolic)
    }

    init(systolic: Int, diastolic: Int, pulse: Int, timestamp: Date = Date(), note: String = "", position: BPPosition = .sitting) {
        self.id = UUID()
        self.systolic = systolic
        self.diastolic = diastolic
        self.pulse = pulse
        self.timestamp = timestamp
        self.note = note
        self.position = position
    }
}
