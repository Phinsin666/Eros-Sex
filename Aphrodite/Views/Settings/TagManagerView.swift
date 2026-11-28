import SwiftUI

struct TagManagerView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedCategory = 0
    @State private var newTagText = ""

    private let categories = ["地点", "体位", "保护措施", "道具/氛围", "独处方式"]

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    private var currentTags: [String] {
        switch selectedCategory {
        case 0: return store.settings.locations
        case 1: return store.settings.positions
        case 2: return store.settings.protections
        case 3: return store.settings.accessories
        default: return store.settings.soloAccessories
        }
    }

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()

            VStack(spacing: 14) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(0..<categories.count, id: \.self) { idx in
                            SelectableChip(
                                title: categories[idx],
                                isSelected: selectedCategory == idx,
                                accent: theme.accent,
                                surface: theme.surface,
                                textColor: theme.secondaryText
                            ) {
                                selectedCategory = idx
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.top, 8)

                HStack(spacing: 10) {
                    TextField("输入新标签名称...", text: $newTagText)
                        .padding(12)
                        .background(theme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .foregroundColor(theme.primaryText)

                    Button("添加") {
                        addTag()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(theme.accentGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .padding(.horizontal, 16)

                List {
                    ForEach(currentTags, id: \.self) { tag in
                        Text(tag)
                            .foregroundColor(theme.primaryText)
                            .listRowBackground(theme.surface)
                    }
                    .onDelete(perform: deleteTags)
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("自定义标签库")
    }

    private func addTag() {
        let trimmed = newTagText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !currentTags.contains(trimmed) else { return }
        switch selectedCategory {
        case 0: store.settings.locations.append(trimmed)
        case 1: store.settings.positions.append(trimmed)
        case 2: store.settings.protections.append(trimmed)
        case 3: store.settings.accessories.append(trimmed)
        default: store.settings.soloAccessories.append(trimmed)
        }
        store.saveSettings()
        newTagText = ""
    }

    private func deleteTags(at offsets: IndexSet) {
        switch selectedCategory {
        case 0: store.settings.locations.remove(atOffsets: offsets)
        case 1: store.settings.positions.remove(atOffsets: offsets)
        case 2: store.settings.protections.remove(atOffsets: offsets)
        case 3: store.settings.accessories.remove(atOffsets: offsets)
        default: store.settings.soloAccessories.remove(atOffsets: offsets)
        }
        store.saveSettings()
    }
}
