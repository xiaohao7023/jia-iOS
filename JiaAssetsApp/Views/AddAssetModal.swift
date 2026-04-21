import SwiftUI

struct AddAssetModal: View {
    @EnvironmentObject var store: AssetStore
    @Binding var isPresented: Bool
    var initialType: AssetType = .cash

    @State private var typeIndex = 0
    @State private var subtypeIndex = 0
    @State private var amount = ""
    @State private var name = ""
    @State private var showAlert = false

    private var typeOptions: [AssetType] { AssetType.allCases }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Text(L10n.Asset.addTitle.localized)
                    .font(.system(size: 18, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .overlay(alignment: .trailing) {
                        Button(L10n.Common.close.localized) { isPresented = false }
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .padding(.trailing, 16)
                    }
                Divider().background(Color.jiaDivider)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    formItem(title: L10n.Asset.type.localized) {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(Array(typeOptions.enumerated()), id: \.offset) { index, type in
                                typeButton(index: index, type: type)
                            }
                        }
                    }

                    formItem(title: L10n.Asset.subtype.localized) {
                        Menu {
                            ForEach(Array(subtypes().enumerated()), id: \.offset) { index, item in
                                Button(item.label) { subtypeIndex = index }
                            }
                        } label: {
                            HStack {
                                Text(subtypes()[safe: subtypeIndex]?.label ?? "--")
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(hex: "#8A8A8A"))
                            }
                            .padding(12)
                            .background(Color.jiaInputBackground)
                            .cornerRadius(14)
                        }
                    }

                    formItem(title: currentType == .debt ? L10n.Asset.amount.localized : L10n.Asset.currentAmount.localized) {
                        ZStack(alignment: .topTrailing) {
                            TextField(L10n.Asset.enterAmount.localized, text: $amount)
                                .keyboardType(.numberPad)
                                .padding(12)
                                .background(Color.jiaInputBackground)
                                .cornerRadius(14)
                                .onChange(of: amount) { newValue in
                                    amount = filterDigits(newValue)
                                }
                            Text(formatUnitHint(amount))
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: currentType.colorHex))
                                .padding(.top, 8)
                                .padding(.trailing, 12)
                        }
                    }

                    formItem(title: L10n.Asset.name.localized) {
                        TextField(L10n.Asset.enterName.localized, text: $name)
                            .padding(12)
                            .background(Color.jiaInputBackground)
                            .cornerRadius(14)
                    }

                    Button(action: save) {
                        Text(L10n.Common.save.localized)
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(hex: "#3A7BFF"))
                            .foregroundColor(.white)
                            .cornerRadius(24)
                            .shadow(color: Color(hex: "#3A7BFF").opacity(0.25), radius: 12, x: 0, y: 6)
                    }
                    .padding(.top, 4)
                }
                .padding(20)
            }
        }
        .onAppear(perform: reset)
        .alert(L10n.Asset.enterAmount.localized, isPresented: $showAlert) {
            Button(L10n.Common.confirm.localized, role: .cancel) {}
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(L10n.Common.done.localized) {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
    }

    private var currentType: AssetType {
        typeOptions[typeIndex]
    }

    private func formItem<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13))
                .foregroundColor(Color.jiaTextSecondary)
            content()
        }
    }

    private func typeButton(index: Int, type: AssetType) -> some View {
        let isActive = typeIndex == index
        return Button {
            typeIndex = index
            subtypeIndex = 0
        } label: {
            HStack(spacing: 8) {
                IconBadge(
                    symbol: type.emoji,
                    bg: Color(hex: type.iconBackgroundHex),
                    fg: Color(hex: type.colorHex),
                    isEmoji: true
                )
                Text(type.title)
                    .font(.system(size: 13, weight: isActive ? .semibold : .medium))
                    .foregroundColor(isActive ? Color(hex: "#3A7BFF") : Color(hex: "#1F2A44"))
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 12)
            .background(isActive ? Color(hex: "#EAF2FF") : Color(hex: "#F8FAFC"))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isActive ? Color(hex: "#3A7BFF") : Color(hex: "#E2E8F0"), lineWidth: isActive ? 1.5 : 1)
            )
            .cornerRadius(14)
        }
        .buttonStyle(.plain)
    }

    private func subtypes() -> [SubtypeOption] {
        store.subtypes(for: currentType)
    }

    private func save() {
        guard !amount.isEmpty else {
            showAlert = true
            return
        }
        let numeric = Double(amount) ?? 0
        let storedAmount = currentType == .debt ? -abs(numeric) : numeric
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmedName.isEmpty ? (subtypes()[safe: subtypeIndex]?.label ?? L10n.Asset.unnamed.localized) : trimmedName
        let timestamp = Date()
        let asset = Asset(
            id: UUID().uuidString,
            name: finalName,
            amount: storedAmount,
            type: currentType,
            subtype: subtypes()[safe: subtypeIndex]?.value ?? "other",
            notes: "",
            createdAt: timestamp,
            updatedAt: timestamp,
            history: [
                HistoryEntry(
                    id: UUID().uuidString,
                    time: timestamp,
                    amount: storedAmount,
                    prevAmount: 0,
                    note: L10n.Asset.created.localized,
                    type: "create"
                )
            ]
        )
        store.addAsset(asset)
        isPresented = false
    }

    private func reset() {
        typeIndex = max(typeOptions.firstIndex(of: initialType) ?? 0, 0)
        subtypeIndex = 0
        amount = ""
        name = ""
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else { return nil }
        return self[index]
    }
}
