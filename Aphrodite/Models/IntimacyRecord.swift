import Foundation
import SwiftUI

enum ActivityMode: String, Codable, CaseIterable, Identifiable {
    case couple = "couple"
    case solo = "solo"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .couple: return "伴侣亲密"
        case .solo: return "独处时光"
        }
    }

    var discreetTitle: String {
        switch self {
        case .couple: return "双人记录"
        case .solo: return "个人记录"
        }
    }

    var icon: String {
        switch self {
        case .couple: return "heart.fill"
        case .solo: return "sparkles"
        }
    }
}

enum Initiator: String, Codable, CaseIterable, Identifiable {
    case me = "me"
    case partner = "partner"
    case mutual = "mutual"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .me: return "我发起"
        case .partner: return "对方发起"
        case .mutual: return "自然默契"
        }
    }
}

enum MoodOption: String, Codable, CaseIterable, Identifiable {
    case blissful = "blissful"
    case relaxed = "relaxed"
    case passionate = "passionate"
    case tender = "tender"
    case calm = "calm"
    case tired = "tired"
    case shy = "shy"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .blissful: return "🥰"
        case .relaxed: return "😌"
        case .passionate: return "🔥"
        case .tender: return "🌙"
        case .calm: return "✨"
        case .tired: return "😴"
        case .shy: return "😳"
        }
    }

    var title: String {
        switch self {
        case .blissful: return "幸福满足"
        case .relaxed: return "微醺放松"
        case .passionate: return "意犹未尽"
        case .tender: return "温柔亲昵"
        case .calm: return "平静愉悦"
        case .tired: return "略感疲惫"
        case .shy: return "微醺羞涩"
        }
    }
}

struct Partner: Identifiable, Codable, Equatable, Hashable {
    var id: UUID = UUID()
    var name: String
    var emoji: String = "🌹"
    var colorHex: String = "#E58C9D"
    var note: String = ""
    var createdAt: Date = Date()
}

struct IntimacyRecord: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var mode: ActivityMode = .couple
    var date: Date = Date()
    var durationMinutes: Int = 25
    var partnerId: UUID? = nil

    // Details
    var location: String = "卧室"
    var protection: String = "避孕套"
    var positions: [String] = []
    var initiator: Initiator = .mutual
    var finishLocation: String = ""
    var accessories: [String] = []

    // Solo-specific details
    var soloMediaUsed: Bool = false

    // Experience
    var myOrgasmCount: Int = 1
    var partnerOrgasmCount: Int = 1
    var mood: MoodOption = .blissful
    var rating: Int = 5 // 1...5

    // Sweet moment
    var note: String = ""
    var photoFilename: String? = nil

    var hasMyOrgasm: Bool { myOrgasmCount > 0 }
    var hasPartnerOrgasm: Bool { partnerOrgasmCount > 0 }
}

struct RecordTemplate: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var icon: String = "bookmark.fill"
    var mode: ActivityMode = .couple
    var durationMinutes: Int = 25
    var partnerId: UUID? = nil
    var location: String = "卧室"
    var protection: String = "避孕套"
    var positions: [String] = []
    var initiator: Initiator = .mutual
    var finishLocation: String = ""
    var accessories: [String] = []
    var soloMediaUsed: Bool = false
    var mood: MoodOption = .blissful
    var rating: Int = 5

    func makeRecord(date: Date = Date()) -> IntimacyRecord {
        IntimacyRecord(
            mode: mode,
            date: date,
            durationMinutes: durationMinutes,
            partnerId: mode == .couple ? partnerId : nil,
            location: location,
            protection: protection,
            positions: positions,
            initiator: initiator,
            finishLocation: finishLocation,
            accessories: accessories,
            soloMediaUsed: soloMediaUsed,
            myOrgasmCount: 1,
            partnerOrgasmCount: mode == .couple ? 1 : 0,
            mood: mood,
            rating: rating
        )
    }
}

struct BackupPayload: Codable {
    var version: Int = 1
    var exportedAt: Date = Date()
    var records: [IntimacyRecord]
    var partners: [Partner]
    var templates: [RecordTemplate]
    var settings: AppSettings
}
