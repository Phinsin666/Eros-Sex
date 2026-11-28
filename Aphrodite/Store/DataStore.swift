import Foundation
import SwiftUI
import UIKit

@MainActor
final class DataStore: ObservableObject {
    @Published var records: [IntimacyRecord] = []
    @Published var partners: [Partner] = []
    @Published var templates: [RecordTemplate] = []
    @Published var settings: AppSettings = AppSettings()

    private let fileManager = FileManager.default
    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        e.dateEncodingStrategy = .iso8601
        return e
    }()
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private var dataDirectory: URL {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("AphroditeData", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private var photosDirectory: URL {
        let dir = dataDirectory.appendingPathComponent("Photos", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private var recordsURL: URL { dataDirectory.appendingPathComponent("records.json") }
    private var partnersURL: URL { dataDirectory.appendingPathComponent("partners.json") }
    private var templatesURL: URL { dataDirectory.appendingPathComponent("templates.json") }
    private var settingsURL: URL { dataDirectory.appendingPathComponent("settings.json") }

    init() {
        loadAll()
        if partners.isEmpty && records.isEmpty && templates.isEmpty {
            seedInitialPresets()
        }
    }

    // MARK: - Persistence

    func loadAll() {
        if let data = try? Data(contentsOf: recordsURL),
           let decoded = try? decoder.decode([IntimacyRecord].self, from: data) {
            records = decoded.sorted { $0.date > $1.date }
        }
        if let data = try? Data(contentsOf: partnersURL),
           let decoded = try? decoder.decode([Partner].self, from: data) {
            partners = decoded
        }
        if let data = try? Data(contentsOf: templatesURL),
           let decoded = try? decoder.decode([RecordTemplate].self, from: data) {
            templates = decoded
        }
        if let data = try? Data(contentsOf: settingsURL),
           let decoded = try? decoder.decode(AppSettings.self, from: data) {
            settings = decoded
        }
    }

    func saveRecords() {
        records.sort { $0.date > $1.date }
        if let data = try? encoder.encode(records) {
            try? data.write(to: recordsURL, options: .atomic)
        }
    }

    func savePartners() {
        if let data = try? encoder.encode(partners) {
            try? data.write(to: partnersURL, options: .atomic)
        }
    }

    func saveTemplates() {
        if let data = try? encoder.encode(templates) {
            try? data.write(to: templatesURL, options: .atomic)
        }
    }

    func saveSettings() {
        if let data = try? encoder.encode(settings) {
            try? data.write(to: settingsURL, options: .atomic)
        }
    }

    // MARK: - Record CRUD

    func upsertRecord(_ record: IntimacyRecord) {
        if let idx = records.firstIndex(where: { $0.id == record.id }) {
            records[idx] = record
        } else {
            records.insert(record, at: 0)
        }
        saveRecords()
    }

    func deleteRecord(_ record: IntimacyRecord) {
        if let photo = record.photoFilename {
            deletePhoto(named: photo)
        }
        records.removeAll { $0.id == record.id }
        saveRecords()
    }

    func records(on day: Date, calendar: Calendar = .current) -> [IntimacyRecord] {
        records.filter { calendar.isDate($0.date, inSameDayAs: day) }
            .sorted { $0.date > $1.date }
    }

    func records(inMonth monthDate: Date, calendar: Calendar = .current) -> [IntimacyRecord] {
        records.filter { calendar.isDate($0.date, equalTo: monthDate, toGranularity: .month) }
    }

    // MARK: - Partner CRUD

    func partner(for id: UUID?) -> Partner? {
        guard let id else { return nil }
        return partners.first { $0.id == id }
    }

    func upsertPartner(_ partner: Partner) {
        if let idx = partners.firstIndex(where: { $0.id == partner.id }) {
            partners[idx] = partner
        } else {
            partners.append(partner)
        }
        savePartners()
    }

    func deletePartner(_ partner: Partner) {
        partners.removeAll { $0.id == partner.id }
        savePartners()
    }

    // MARK: - Template CRUD

    func upsertTemplate(_ template: RecordTemplate) {
        if let idx = templates.firstIndex(where: { $0.id == template.id }) {
            templates[idx] = template
        } else {
            templates.append(template)
        }
        saveTemplates()
    }

    func deleteTemplate(_ template: RecordTemplate) {
        templates.removeAll { $0.id == template.id }
        saveTemplates()
    }

    // MARK: - Photo Storage (Local Sandbox Only)

    func savePhoto(_ image: UIImage) -> String? {
        let filename = "\(UUID().uuidString).jpg"
        let url = photosDirectory.appendingPathComponent(filename)
        guard let data = image.jpegData(compressionQuality: 0.82) else { return nil }
        do {
            try data.write(to: url, options: .atomic)
            return filename
        } catch {
            return nil
        }
    }

    func loadPhoto(named filename: String?) -> UIImage? {
        guard let filename else { return nil }
        let url = photosDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    func deletePhoto(named filename: String) {
        let url = photosDirectory.appendingPathComponent(filename)
        try? fileManager.removeItem(at: url)
    }

    // MARK: - Backup & Restore

    func exportBackupFile() -> URL? {
        let payload = BackupPayload(
            records: records,
            partners: partners,
            templates: templates,
            settings: settings
        )
        guard let data = try? encoder.encode(payload) else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmm"
        let fileName = "Aphrodite_Backup_\(formatter.string(from: Date())).json"
        let tempURL = fileManager.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: tempURL, options: .atomic)
            return tempURL
        } catch {
            return nil
        }
    }

    func importBackup(from url: URL) throws {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        let data = try Data(contentsOf: url)
        let payload = try decoder.decode(BackupPayload.self, from: data)
        records = payload.records.sorted { $0.date > $1.date }
        partners = payload.partners
        templates = payload.templates
        settings = payload.settings
        saveRecords()
        savePartners()
        saveTemplates()
        saveSettings()
    }

    func clearAllData() {
        records = []
        partners = []
        templates = []
        try? fileManager.removeItem(at: photosDirectory)
        saveRecords()
        savePartners()
        saveTemplates()
    }

    // MARK: - Initial Presets & Demo Data

    private func seedInitialPresets() {
        let defaultPartner = Partner(name: "TA", emoji: "🌹", colorHex: "#E58C9D", note: "我的专属伴侣")
        partners = [defaultPartner]
        templates = [
            RecordTemplate(
                name: "浪漫夜晚",
                icon: "moon.stars.fill",
                mode: .couple,
                durationMinutes: 30,
                partnerId: defaultPartner.id,
                location: "卧室",
                protection: "避孕套",
                positions: ["传教士", "侧卧"],
                initiator: .mutual,
                finishLocation: "避孕套内",
                accessories: ["香薰/音乐"],
                mood: .blissful,
                rating: 5
            ),
            RecordTemplate(
                name: "独处放松",
                icon: "sparkles",
                mode: .solo,
                durationMinutes: 15,
                location: "卧室",
                protection: "",
                accessories: ["徒手"],
                soloMediaUsed: false,
                mood: .relaxed,
                rating: 4
            )
        ]
        savePartners()
        saveTemplates()
    }

    func generateDemoData() {
        if partners.isEmpty {
            seedInitialPresets()
        }
        let mainPartner = partners.first
        let calendar = Calendar.current
        let now = Date()
        let sampleOffsets: [(daysAgo: Int, hour: Int, mode: ActivityMode, duration: Int, location: String, positions: [String], mood: MoodOption, rating: Int)] = [
            (0, 22, .couple, 32, "卧室", ["传教士", "后入"], .blissful, 5),
            (2, 23, .solo, 15, "卧室", [], .relaxed, 4),
            (4, 21, .couple, 25, "浴室", ["站立"], .passionate, 5),
            (7, 14, .couple, 40, "酒店", ["女上位", "后入"], .blissful, 5),
            (10, 23, .couple, 22, "客厅", ["坐姿"], .tender, 4),
            (13, 1, .solo, 12, "卧室", [], .calm, 4),
            (16, 22, .couple, 35, "卧室", ["传教士", "侧卧"], .blissful, 5),
            (20, 20, .couple, 28, "卧室", ["女上位"], .passionate, 4),
            (25, 22, .couple, 30, "酒店", ["后入", "前戏口爱"], .blissful, 5),
            (32, 23, .couple, 20, "卧室", ["侧卧"], .tender, 4),
            (38, 22, .solo, 18, "浴室", [], .relaxed, 4),
            (45, 21, .couple, 35, "卧室", ["传教士", "女上位"], .blissful, 5)
        ]

        var generated: [IntimacyRecord] = []
        for item in sampleOffsets {
            if let baseDate = calendar.date(byAdding: .day, value: -item.daysAgo, to: now),
               let fullDate = calendar.date(bySettingHour: item.hour, minute: Int.random(in: 5...50), second: 0, of: baseDate) {
                generated.append(
                    IntimacyRecord(
                        mode: item.mode,
                        date: fullDate,
                        durationMinutes: item.duration,
                        partnerId: item.mode == .couple ? mainPartner?.id : nil,
                        location: item.location,
                        protection: item.mode == .couple ? "避孕套" : "",
                        positions: item.positions,
                        initiator: [.me, .partner, .mutual].randomElement() ?? .mutual,
                        finishLocation: item.mode == .couple ? "避孕套内" : "",
                        accessories: item.mode == .couple ? ["香薰/音乐"] : ["徒手"],
                        soloMediaUsed: item.mode == .solo ? Bool.random() : false,
                        myOrgasmCount: 1,
                        partnerOrgasmCount: item.mode == .couple ? 1 : 0,
                        mood: item.mood,
                        rating: item.rating,
                        note: item.mode == .couple ? "很温柔的一个夜晚 ✨" : "放松一下"
                    )
                )
            }
        }
        records.append(contentsOf: generated)
        saveRecords()
    }
}
