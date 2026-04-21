import StoreKit
import SwiftUI
import Combine

@MainActor
final class IAPManager: ObservableObject {
    static let shared = IAPManager()

    let productIDs: [String] = [
        "com.wealthkeeper.premium.yearly",
        "com.wealthkeeper.premium.monthly"
    ]

    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var purchaseSuccess = false

    @Published var isSubscribed: Bool = false
    @Published var isInTrial: Bool = false
    @Published var subscriptionEndDate: Date?

    private var updateListenerTask: Task<Void, Error>?

    private init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
            #if DEBUG
            // Force false for screenshot demo — avoid simulator StoreKit quirk
            await MainActor.run { self.isSubscribed = false }
            #else
            await updateSubscriptionStatus()
            #endif
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let fetched = try await Product.products(for: Set(productIDs))
            print("✅ [IAP] Products returned: \(fetched.count)")
            for p in fetched {
                print("   - \(p.id): \(p.displayPrice) / \(p.displayName)")
            }
            let invalidIDs = Set(productIDs).subtracting(Set(fetched.map { $0.id }))
            if !invalidIDs.isEmpty {
                print("❌ [IAP] Invalid IDs: \(Array(invalidIDs))")
            }
            self.products = fetched.sorted {
                productIDs.firstIndex(of: $0.id) ?? Int.max < productIDs.firstIndex(of: $1.id) ?? Int.max
            }
        } catch {
            print("❌ [IAP] Load failed: \(error.localizedDescription)")
            self.errorMessage = "Failed to load products: \(error.localizedDescription)"
        }
    }

    func purchase(_ product: Product) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await transaction.finish()
                    await updateSubscriptionStatus()
                    self.purchaseSuccess = true
                case .unverified(_, let error):
                    self.errorMessage = "Purchase verification failed: \(error.localizedDescription)"
                }
            case .userCancelled:
                break
            case .pending:
                self.errorMessage = "Purchase is pending approval."
            @unknown default:
                break
            }
        } catch {
            self.errorMessage = "Purchase failed: \(error.localizedDescription)"
        }
    }

    func restorePurchases() async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            try await AppStore.sync()
            await updateSubscriptionStatus()
            return true
        } catch {
            self.errorMessage = "Restore failed: \(error.localizedDescription)"
            return false
        }
    }

    func updateSubscriptionStatus() async {
        var active = false
        var inTrial = false
        var endDate: Date?

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }

            if transaction.productType == .autoRenewable {
                if transaction.revocationDate == nil {
                    active = true
                    endDate = transaction.expirationDate
                    if let offerType = transaction.offerType, offerType == .introductory {
                        let trialDuration: TimeInterval = 7 * 24 * 60 * 60
                        if Date().timeIntervalSince(transaction.purchaseDate) < trialDuration {
                            inTrial = true
                        }
                    }
                }
            }
        }

        self.isSubscribed = active
        self.isInTrial = inTrial
        self.subscriptionEndDate = endDate
    }

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                switch result {
                case .verified(let transaction):
                    await transaction.finish()
                    await self.updateSubscriptionStatus()
                case .unverified(_, _):
                    break
                }
            }
        }
    }
}
