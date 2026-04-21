import SwiftUI

struct AddAssetSheet: View {
    @State private var isPresented = true

    var body: some View {
        AddAssetModal(isPresented: $isPresented)
    }
}
