import SwiftUI

struct EditAssetSheet: View {
    @Environment(\.dismiss) private var dismiss
    let asset: Asset

    var body: some View {
        EditAssetModal(
            isPresented: Binding(
                get: { true },
                set: { newValue in
                    if !newValue { dismiss() }
                }
            ),
            asset: asset
        )
    }
}
