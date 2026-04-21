import SwiftUI

struct EditAssetModal: View {
    @EnvironmentObject var store: AssetStore
    @Binding var isPresented: Bool
    let asset: Asset

    @State private var name = ""
    @State private var updateAmount = ""
    @State private var note = ""
    @State private var showAlert = false
    @State private var showDeleteConfirm = false

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                HStack {
                    Button(L10n.Common.close.localized) { isPresented = false }
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                    Spacer()
                    Text(L10n.Asset.editTitle.localized)
                        .font(.system(size: 18, weight: .bold))
                    Spacer()
                    Button(L10n.Common.save.localized) { save() }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#3A7BFF"))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                Divider().background(Color.jiaDivider)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        IconBadge(
                            symbol: asset.type.emoji,
                            bg: Color(hex: asset.type.iconBackgroundHex),
                            fg: Color(hex: asset.type.colorHex),
                            isEmoji: true
                        )
                        VStack(alignment: .leading, spacing: 4) {
                            Text(L10n.Asset.type.localized)
                                .font(.system(size: 12))
                                .foregroundColor(Color.jiaTextMuted)
                            Text("\(asset.type.title) > \(store.subtypeLabel(type: asset.type, value: asset.subtype))")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color(hex: "#1F2A44"))
                        }
                        Spacer()
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Image(systemName: "trash")
                                .foregroundColor(Color(hex: "#CDCDCD"))
                                .font(.system(size: 18, weight: .medium))
                        }
                    }
                    .padding(14)
                    .background(Color.jiaInputBackground)
                    .cornerRadius(18)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.jiaDivider, lineWidth: 1)
                    )

                    formItem(title: L10n.Asset.name.localized) {
                        TextField(L10n.Asset.enterName.localized, text: $name)
                            .padding(12)
                            .background(Color.jiaInputBackground)
                            .cornerRadius(14)
                    }

                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.Asset.currentAmount.localized)
                                .font(.system(size: 13))
                                .foregroundColor(Color.jiaTextSecondary)
                            ZStack(alignment: .topTrailing) {
                                Text(store.currencyManager.formatAmount(abs(asset.amount)))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(14)
                                    .background(Color.jiaInputBackground)
                                    .cornerRadius(12)
                                Text(formatUnitHint(String(format: "%.0f", abs(asset.amount))))
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: asset.type.colorHex))
                                    .padding(.top, 8)
                                    .padding(.trailing, 12)
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.Asset.updateTo.localized)
                                .font(.system(size: 13))
                                .foregroundColor(Color.jiaTextSecondary)
                            ZStack(alignment: .topTrailing) {
                                TextField(L10n.Asset.enterAmount.localized, text: $updateAmount)
                                    .keyboardType(.numberPad)
                                    .padding(12)
                                    .background(Color.jiaInputBackground)
                                    .cornerRadius(14)
                                    .onChange(of: updateAmount) { newValue in
                                        updateAmount = filterDigits(newValue)
                                    }
                                Text(formatUnitHint(updateAmount))
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: asset.type.colorHex))
                                    .padding(.top, 8)
                                    .padding(.trailing, 12)
                            }
                        }
                    }

                    formItem(title: L10n.Asset.notes.localized) {
                        TextField(L10n.Asset.notes.localized, text: $note)
                            .onChange(of: note) { newValue in
                                if newValue.count > 30 {
                                    note = String(newValue.prefix(30))
                                }
                            }
                            .padding(12)
                            .background(Color.jiaInputBackground)
                            .cornerRadius(14)
                    }

                    Text(L10n.Asset.history.localized)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color(hex: "#1F2A44"))

                    if history().isEmpty {
                        Text(L10n.Asset.noHistory.localized)
                            .font(.system(size: 14))
                            .foregroundColor(Color.jiaTextMuted)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(history(), id: \.id) { item in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(item.title)
                                        .font(.system(size: 14))
                                        .foregroundColor(Color(hex: "#1F2A44"))
                                    Text(item.time)
                                        .font(.system(size: 12))
                                        .foregroundColor(Color.jiaTextMuted)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.jiaInputBackground)
                                .cornerRadius(14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color(hex: "#EDF2F7"), lineWidth: 1)
                                )
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .onAppear {
            name = asset.name
            updateAmount = String(format: "%.0f", abs(asset.amount))
        }
        .alert(L10n.Asset.enterAmount.localized, isPresented: $showAlert) {
            Button(L10n.Common.confirm.localized, role: .cancel) {}
        }
        .confirmationDialog(L10n.Asset.deleteConfirm.localized, isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button(L10n.Common.delete.localized, role: .destructive) {
                store.deleteAsset(asset.id)
                isPresented = false
            }
            Button(L10n.Common.cancel.localized, role: .cancel) {}
        } message: {
            Text(L10n.Asset.deleteConfirm.localized)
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

    private func formItem<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13))
                .foregroundColor(Color.jiaTextSecondary)
            content()
        }
    }

    private func history() -> [(id: String, title: String, time: String)] {
        let sorted = asset.history.sorted { $0.time > $1.time }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd HH:mm"
        return sorted.map { entry in
            let title: String
            if entry.type == "create" {
                title = "\(L10n.Asset.created.localized) \(formatAmountString(abs(entry.amount)))"
            } else {
                let noteText = entry.note.isEmpty ? "" : "  Note: \(entry.note)"
                title = "\(L10n.Asset.updated.localized) \(formatAmountString(abs(entry.amount)))\(noteText)"
            }
            return (entry.id, title, formatter.string(from: entry.time))
        }
    }

    private func save() {
        guard !updateAmount.isEmpty else {
            showAlert = true
            return
        }
        let rawAmount = Double(updateAmount) ?? abs(asset.amount)
        let nextAmount = asset.type == .debt ? -abs(rawAmount) : rawAmount
        let entry = HistoryEntry(
            id: UUID().uuidString,
            time: Date(),
            amount: nextAmount,
            prevAmount: asset.amount,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            type: "update"
        )

        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        var updated = asset
        updated.name = trimmedName.isEmpty ? store.subtypeLabel(type: asset.type, value: asset.subtype) : trimmedName
        updated.amount = nextAmount
        updated.updatedAt = Date()
        updated.history.append(entry)
        store.updateAsset(updated)
        isPresented = false
    }
}
