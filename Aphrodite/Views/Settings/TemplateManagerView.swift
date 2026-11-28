import SwiftUI

struct TemplateManagerView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()

            if store.templates.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "bookmark.slash")
                        .font(.largeTitle)
                        .foregroundColor(theme.secondaryText)
                    Text("暂无快捷模板")
                        .font(.headline)
                        .foregroundColor(theme.primaryText)
                    Text("可在新增记录页面点击右上角「存为模板」快速创建")
                        .font(.caption)
                        .foregroundColor(theme.secondaryText)
                }
                .padding()
            } else {
                List {
                    ForEach(store.templates) { tpl in
                        HStack(spacing: 12) {
                            Image(systemName: tpl.icon)
                                .foregroundColor(tpl.mode == .couple ? theme.coupleColor : theme.soloColor)
                                .frame(width: 36, height: 36)
                                .background((tpl.mode == .couple ? theme.coupleColor : theme.soloColor).opacity(0.16))
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 3) {
                                Text(tpl.name)
                                    .font(.headline)
                                    .foregroundColor(theme.primaryText)
                                Text("\(tpl.mode.title) · \(tpl.durationMinutes) 分钟 · \(tpl.location)")
                                    .font(.caption)
                                    .foregroundColor(theme.secondaryText)
                            }
                        }
                        .listRowBackground(theme.surface)
                    }
                    .onDelete { offsets in
                        for idx in offsets {
                            store.deleteTemplate(store.templates[idx])
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("快捷模板")
    }
}
