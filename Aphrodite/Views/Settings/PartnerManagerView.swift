import SwiftUI

struct PartnerManagerView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme

    @State private var showAddSheet = false
    @State private var name = ""
    @State private var emoji = "🌹"
    @State private var note = ""
    @State private var colorHex = "#E58C9D"

    private let emojiChoices = ["🌹", "🌙", "✨", "🦋", "🍒", "🍷", "🦊", "🧸", "💫"]
    private let colorChoices = ["#E58C9D", "#9D7CD8", "#E8B87D", "#7AA2F7", "#73DACA", "#F7768E"]

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()

            List {
                ForEach(store.partners) { partner in
                    HStack(spacing: 14) {
                        Text(partner.emoji)
                            .font(.title2)
                            .frame(width: 44, height: 44)
                            .background(Color(hex: partner.colorHex).opacity(0.2))
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text(partner.name)
                                .font(.headline)
                                .foregroundColor(theme.primaryText)
                            if !partner.note.isEmpty {
                                Text(partner.note)
                                    .font(.caption)
                                    .foregroundColor(theme.secondaryText)
                            }
                        }
                        Spacer()
                        let count = store.records.filter { $0.partnerId == partner.id }.count
                        Text("\(count) 次")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(Color(hex: partner.colorHex))
                    }
                    .listRowBackground(theme.surface)
                }
                .onDelete { offsets in
                    for idx in offsets {
                        store.deletePartner(store.partners[idx])
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("伴侣管理")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddSheet = true
                } label: {
                    Image(systemName: "plus")
                        .foregroundColor(theme.accent)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            NavigationStack {
                Form {
                    Section("基本信息") {
                        TextField("昵称", text: $name)
                        TextField("备注（可选）", text: $note)
                    }
                    Section("专属图标") {
                        HStack(spacing: 12) {
                            ForEach(emojiChoices, id: \.self) { e in
                                Text(e)
                                    .font(.title2)
                                    .padding(6)
                                    .background(emoji == e ? theme.accent.opacity(0.25) : Color.clear)
                                    .clipShape(Circle())
                                    .onTapGesture { emoji = e }
                            }
                        }
                    }
                    Section("专属色") {
                        HStack(spacing: 14) {
                            ForEach(colorChoices, id: \.self) { hex in
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 30, height: 30)
                                    .overlay(
                                        Circle().stroke(Color.white, lineWidth: colorHex == hex ? 3 : 0)
                                    )
                                    .onTapGesture { colorHex = hex }
                            }
                        }
                    }
                }
                .navigationTitle("新增伴侣")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("取消") { showAddSheet = false }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Button("保存") {
                            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else { return }
                            store.upsertPartner(Partner(name: trimmed, emoji: emoji, colorHex: colorHex, note: note))
                            name = ""
                            note = ""
                            showAddSheet = false
                        }
                    }
                }
            }
        }
    }
}
