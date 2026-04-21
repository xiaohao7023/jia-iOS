import Foundation
import SwiftUI
import Combine

// MARK: - Currency Model
struct Currency: Identifiable, Codable, Equatable {
    let id: String  // ISO code: USD, CNY, etc.
    let symbol: String
    let name: String
    let nameLocalized: String
    let decimalPlaces: Int
    let localeIdentifier: String
    let isDefault: Bool
    
    // MARK: - Predefined Currencies
    static let usd = Currency(
        id: "USD",
        symbol: "$",
        name: "US Dollar",
        nameLocalized: "US Dollar",
        decimalPlaces: 2,
        localeIdentifier: "en_US",
        isDefault: true
    )
    
    static let gbp = Currency(
        id: "GBP",
        symbol: "£",
        name: "British Pound",
        nameLocalized: "British Pound",
        decimalPlaces: 2,
        localeIdentifier: "en_GB",
        isDefault: false
    )
    
    static let eur = Currency(
        id: "EUR",
        symbol: "€",
        name: "Euro",
        nameLocalized: "Euro",
        decimalPlaces: 2,
        localeIdentifier: "de_DE",
        isDefault: false
    )
    
    static let jpy = Currency(
        id: "JPY",
        symbol: "¥",
        name: "Japanese Yen",
        nameLocalized: "Japanese Yen",
        decimalPlaces: 0,
        localeIdentifier: "ja_JP",
        isDefault: false
    )
    
    static let krw = Currency(
        id: "KRW",
        symbol: "₩",
        name: "Korean Won",
        nameLocalized: "Korean Won",
        decimalPlaces: 0,
        localeIdentifier: "ko_KR",
        isDefault: false
    )
    
    static let cny = Currency(
        id: "CNY",
        symbol: "¥",
        name: "Chinese Yuan",
        nameLocalized: "Chinese Yuan",
        decimalPlaces: 2,
        localeIdentifier: "zh_CN",
        isDefault: false
    )
    
    static let allCurrencies: [Currency] = [.usd, .gbp, .eur, .jpy, .krw, .cny]
}

// MARK: - Currency Manager
class CurrencyManager: ObservableObject {
    static let shared = CurrencyManager()
    
    @Published var currentCurrency: Currency {
        didSet {
            saveCurrency()
        }
    }
    
    private let currencyKey = "selected_currency"
    
    private init() {
        // Load saved currency or default to USD
        if let savedId = UserDefaults.standard.string(forKey: currencyKey),
           let currency = Currency.allCurrencies.first(where: { $0.id == savedId }) {
            self.currentCurrency = currency
        } else {
            self.currentCurrency = .usd
        }
    }
    
    func setCurrency(_ currency: Currency) {
        currentCurrency = currency
    }
    
    private func saveCurrency() {
        UserDefaults.standard.set(currentCurrency.id, forKey: currencyKey)
    }
    
    // MARK: - Formatting
    func formatAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = currentCurrency.decimalPlaces
        formatter.minimumFractionDigits = currentCurrency.decimalPlaces
        formatter.locale = Locale(identifier: currentCurrency.localeIdentifier)
        
        guard let formatted = formatter.string(from: NSNumber(value: value)) else {
            return "\(value)"
        }
        
        return "\(currentCurrency.symbol) \(formatted)"
    }
    
    func formatAmountWithoutSymbol(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = currentCurrency.decimalPlaces
        formatter.minimumFractionDigits = currentCurrency.decimalPlaces
        formatter.locale = Locale(identifier: currentCurrency.localeIdentifier)
        
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

// MARK: - View Extension
extension View {
    func withCurrency() -> some View {
        self.environmentObject(CurrencyManager.shared)
    }
}
