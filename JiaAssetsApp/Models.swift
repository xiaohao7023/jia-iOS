import Foundation
import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let jiaBackup = UTType(exportedAs: "com.huangxiaohao.jia-backup", conformingTo: .json)
}

enum AssetType: String, Codable, CaseIterable {
    case cash
    case fixed
    case investment
    case debt

    var title: String {
        switch self {
        case .cash: return L10n.Category.cash.localized
        case .fixed: return L10n.Category.fixed.localized
        case .investment: return L10n.Category.investment.localized
        case .debt: return L10n.Category.debt.localized
        }
    }

    var colorHex: String {
        switch self {
        case .cash: return "#3A7BFF"
        case .fixed: return "#667EEA"
        case .investment: return "#37C8A9"
        case .debt: return "#FF8A65"
        }
    }

    var symbolName: String {
        switch self {
        case .cash: return "banknote"
        case .fixed: return "house"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .debt: return "doc.text"
        }
    }

    var emoji: String {
        switch self {
        case .cash: return "💵"
        case .fixed: return "🏠"
        case .investment: return "📈"
        case .debt: return "🧾"
        }
    }

    var iconBackgroundHex: String {
        switch self {
        case .debt: return "#FFF1EB"
        default: return "#F5F8FF"
        }
    }
}

enum ChartScope: String, CaseIterable, Identifiable {
    case all
    case cash
    case fixed
    case investment
    case debt

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return L10n.Chart.all.localized
        case .cash: return L10n.Category.cash.localized
        case .fixed: return L10n.Category.fixed.localized
        case .investment: return L10n.Category.investment.localized
        case .debt: return L10n.Category.debt.localized
        }
    }

    var color: Color {
        switch self {
        case .all, .cash: return Color(hex: "#3A7BFF")
        case .fixed: return Color(hex: "#667EEA")
        case .investment: return Color(hex: "#37C8A9")
        case .debt: return Color(hex: "#FF8A65")
        }
    }
}

struct SubtypeOption: Identifiable, Hashable, Codable {
    var id: String { value }
    let value: String
    let label: String
}

struct Asset: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var amount: Double
    var type: AssetType
    var subtype: String
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    var history: [HistoryEntry]
}

struct HistoryEntry: Codable, Hashable, Identifiable {
    let id: String
    let time: Date
    let amount: Double
    let prevAmount: Double
    let note: String
    let type: String
}

struct TrendPoint: Codable, Hashable {
    let time: Date
    let total: Double
    let cash: Double
    let fixed: Double
    let investment: Double
    let debt: Double

    init(time: Date, total: Double, cash: Double, fixed: Double, investment: Double, debt: Double) {
        self.time = time
        self.total = total
        self.cash = cash
        self.fixed = fixed
        self.investment = investment
        self.debt = debt
    }

    private enum CodingKeys: String, CodingKey {
        case time
        case total
        case cash
        case fixed
        case investment
        case debt
        case value
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        time = try container.decode(Date.self, forKey: .time)
        if let total = try container.decodeIfPresent(Double.self, forKey: .total) {
            self.total = total
            cash = try container.decodeIfPresent(Double.self, forKey: .cash) ?? 0
            fixed = try container.decodeIfPresent(Double.self, forKey: .fixed) ?? 0
            investment = try container.decodeIfPresent(Double.self, forKey: .investment) ?? 0
            debt = try container.decodeIfPresent(Double.self, forKey: .debt) ?? 0
        } else {
            let legacy = try container.decodeIfPresent(Double.self, forKey: .value) ?? 0
            total = legacy
            cash = legacy
            fixed = 0
            investment = 0
            debt = 0
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(time, forKey: .time)
        try container.encode(total, forKey: .total)
        try container.encode(cash, forKey: .cash)
        try container.encode(fixed, forKey: .fixed)
        try container.encode(investment, forKey: .investment)
        try container.encode(debt, forKey: .debt)
    }
}

struct BackupPayload: Codable {
    struct Meta: Codable {
        let showAmount: Bool
        let guideState: String
        let highlightedFAB: Bool
    }

    let version: String
    let app: String
    let exportedAt: Date
    let assets: [Asset]
    let trend: [TrendPoint]
    let meta: Meta
}

struct BackupFileDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json, .jiaBackup] }
    static var writableContentTypes: [UTType] { [.jiaBackup] }

    let data: Data

    init(data: Data) {
        self.data = data
    }

    @MainActor
    init(payload: BackupPayload) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        data = try encoder.encode(payload)
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

struct CheckupQuestion: Identifiable, Hashable {
    enum Mode {
        case slider
        case options
    }

    struct Anchor: Hashable {
        let ratio: Double
        let label: String
    }

    struct Option: Hashable {
        let label: String
        let value: Double
    }

    let key: String
    let mode: Mode
    let title: String
    let defaultSlider: Double
    let anchors: [Anchor]
    let options: [Option]

    var id: String { key }
}

struct CheckupMetric: Hashable {
    let label: String
    let value: String
}

struct CheckupSegment: Hashable {
    let label: String
    let value: Double
    let color: Color
    let percentText: String
}

struct CheckupStyle: Hashable {
    let key: String
    let label: String
    let desc: String
}

struct CheckupReport: Hashable {
    let estimateTip: String
    let assetStyle: CheckupStyle
    let summary: String
    let insight: String
    let metrics: [CheckupMetric]
    let segments: [CheckupSegment]
    let adviceList: [String]
    let completedAt: Date
}
