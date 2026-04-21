import SwiftUI

struct AmountText: View {
    let value: Double
    let show: Bool
    let font: Font
    @EnvironmentObject var currencyManager: CurrencyManager

    var body: some View {
        Text(show ? currencyManager.formatAmountWithoutSymbol(value) : "****")
            .font(font)
    }
}

struct IconBadge: View {
    let symbol: String
    let bg: Color
    let fg: Color
    let isEmoji: Bool

    init(symbol: String, bg: Color, fg: Color, isEmoji: Bool = false) {
        self.symbol = symbol
        self.bg = bg
        self.fg = fg
        self.isEmoji = isEmoji
    }

    var body: some View {
        Group {
            if isEmoji {
                Text(symbol)
                    .font(.system(size: 22))
            } else {
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .semibold))
            }
        }
        .frame(width: 40, height: 40)
        .background(bg)
        .foregroundColor(fg)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.replacingOccurrences(of: "#", with: "")
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xff) / 255.0
        let g = Double((rgb >> 8) & 0xff) / 255.0
        let b = Double(rgb & 0xff) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

func formatAmountString(_ value: Double, localeIdentifier: String = "zh_CN") -> String {
    let hasDecimal = abs(value.truncatingRemainder(dividingBy: 1)) > 0.000001
    let formatter = NumberFormatter()
    formatter.locale = Locale(identifier: localeIdentifier)
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = hasDecimal ? 2 : 0
    formatter.minimumFractionDigits = hasDecimal ? 2 : 0
    return formatter.string(from: NSNumber(value: value)) ?? "0"
}

func formatUnitHint(_ value: String) -> String {
    let num = abs(Double(value) ?? 0)
    if num >= 1e9 { return L10n.Unit.shiYi.localized }
    if num >= 1e8 { return L10n.Unit.yi.localized }
    if num >= 1e7 { return L10n.Unit.qianwan.localized }
    if num >= 1e6 { return L10n.Unit.baiwan.localized }
    if num >= 1e5 { return L10n.Unit.shiwan.localized }
    if num >= 1e4 { return L10n.Unit.wan.localized }
    return ""
}

func filterDigits(_ value: String) -> String {
    value.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
}
