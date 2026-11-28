import SwiftUI
import UniformTypeIdentifiers

struct SettingsTabView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme

    @State private var showPasscodeSetup = false
    @State private var newPasscode = ""
    @State private var showExporter = false
    @State private var exportURL: URL? = nil
    @State private var showImporter = false
    @State private var showClearConfirm = false
    @State private var statusBanner: String? = nil

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.background.ignoresSafeArea()

                List {
                    // Header Info
                    Section {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(theme.accentGradient)
                                    .frame(width: 48, height: 48)
                                Image(systemName: "moon.stars.fill")
                                    .font(.title3)
                                    .foregroundColor(.white)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(store.settings.discreetMode ? "生活手账" : "Aphrodite")
                                    .font(.headline)
                                    .foregroundColor(theme.primaryText)
                                Text("纯本地隐私存储 · 共 \(store.records.count) 条记录")
                                    .font(.caption)
                                    .foregroundColor(theme.secondaryText)
                            }
                        }
                        .listRowBackground(theme.surface)
                    }

                    // Privacy & Security
                    Section("隐私与安全") {
                        Toggle(isOn: Binding(
                            get: { store.settings.passcodeEnabled },
                            set: { enabled in
                                if enabled {
                                    showPasscodeSetup = true
                                } else {
                                    store.settings.passcodeEnabled = false
                                    store.settings.passcode = ""
                                    store.saveSettings()
                                }
                            }
                        )) {
                            Label("应用密码锁", systemImage: "lock.fill")
                        }
                        .tint(theme.accent)

                        if store.settings.passcodeEnabled {
                            Toggle(isOn: Binding(
                                get: { store.settings.useBiometrics },
                                set: {
                                    store.settings.useBiometrics = $0
                                    store.saveSettings()
                                }
                            )) {
                                Label("面容 ID / 触控 ID 解锁", systemImage: "faceid")
                            }
                            .tint(theme.accent)

                            Button {
                                showPasscodeSetup = true
                            } label: {
                                Label("修改 4 位密码", systemImage: "key.fill")
                                    .foregroundColor(theme.accent)
                            }
                        }

                        Toggle(isOn: Binding(
                            get: { store.settings.blurOnBackground },
                            set: {
                                store.settings.blurOnBackground = $0
                                store.saveSettings()
                            }
                        )) {
                            Label("切后台自动模糊保护", systemImage: "eye.slash.fill")
                        }
                        .tint(theme.accent)

                        Toggle(isOn: Binding(
                            get: { store.settings.discreetMode },
                            set: {
                                store.settings.discreetMode = $0
                                store.saveSettings()
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 2) {
                                Label("低调伪装文案", systemImage: "theatermasks.fill")
                                Text("将敏感标题替换为「生活手账 / 达成率」")
                                    .font(.caption2)
                                    .foregroundColor(theme.secondaryText)
                            }
                        }
                        .tint(theme.accent)
                    }
                    .listRowBackground(theme.surface)

                    // Management
                    Section("个性化管理") {
                        NavigationLink {
                            PartnerManagerView()
                        } label: {
                            HStack {
                                Label("伴侣管理", systemImage: "person.2.fill")
                                Spacer()
                                Text("\(store.partners.count)")
                                    .foregroundColor(theme.secondaryText)
                            }
                        }

                        NavigationLink {
                            TemplateManagerView()
                        } label: {
                            HStack {
                                Label("快捷记录模板", systemImage: "bookmark.fill")
                                Spacer()
                                Text("\(store.templates.count)")
                                    .foregroundColor(theme.secondaryText)
                            }
                        }

                        NavigationLink {
                            TagManagerView()
                        } label: {
                            Label("自定义标签库", systemImage: "tag.fill")
                        }
                    }
                    .listRowBackground(theme.surface)

                    // Appearance
                    Section("外观风格") {
                        Picker(selection: Binding(
                            get: { store.settings.themeStyle },
                            set: {
                                store.settings.themeStyle = $0
                                store.saveSettings()
                            }
                        )) {
                            ForEach(AppThemeStyle.allCases) { style in
                                Text(style.title).tag(style)
                            }
                        } label: {
                            Label("显示模式", systemImage: "moon.fill")
                        }

                        Picker(selection: Binding(
                            get: { store.settings.accentPalette },
                            set: {
                                store.settings.accentPalette = $0
                                store.saveSettings()
                            }
                        )) {
                            ForEach(AccentPalette.allCases) { palette in
                                Text(palette.title).tag(palette)
                            }
                        } label: {
                            Label("主题配色", systemImage: "paintpalette.fill")
                        }
                    }
                    .listRowBackground(theme.surface)

                    // Data Backup & Demo
                    Section("数据备份与管理") {
                        Button {
                            if let url = store.exportBackupFile() {
                                exportURL = url
                                showExporter = true
                            }
                        } label: {
                            Label("导出 JSON 备份文件", systemImage: "square.and.arrow.up")
                                .foregroundColor(theme.primaryText)
                        }

                        Button {
                            showImporter = true
                        } label: {
                            Label("从 JSON 备份恢复", systemImage: "square.and.arrow.down")
                                .foregroundColor(theme.primaryText)
                        }

                        Button {
                            store.generateDemoData()
                            showBanner("已生成 12 条演示记录")
                        } label: {
                            Label("生成演示数据（体验图表）", systemImage: "wand.and.stars")
                                .foregroundColor(theme.accent)
                        }

                        Button(role: .destructive) {
                            showClearConfirm = true
                        } label: {
                            Label("清空全部数据", systemImage: "trash")
                        }
                    }
                    .listRowBackground(theme.surface)
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("设置")
            .alert("设置 4 位数字密码", isPresented: $showPasscodeSetup) {
                TextField("请输入 4 位数字", text: $newPasscode)
                    .keyboardType(.numberPad)
                Button("确定") {
                    let digits = newPasscode.filter(\.isNumber)
                    if digits.count == 4 {
                        store.settings.passcode = digits
                        store.settings.passcodeEnabled = true
                        store.saveSettings()
                        showBanner("密码锁已开启")
                    } else {
                        showBanner("请输入恰好 4 位数字")
                    }
                    newPasscode = ""
                }
                Button("取消", role: .cancel) {
                    newPasscode = ""
                }
            }
            .sheet(isPresented: $showExporter) {
                if let url = exportURL {
                    ActivityShareSheet(items: [url])
                }
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    do {
                        try store.importBackup(from: url)
                        showBanner("备份已成功恢复")
                    } catch {
                        showBanner("恢复失败：备份格式无效")
                    }
                case .failure:
                    showBanner("取消导入")
                }
            }
            .confirmationDialog("确定清空所有记录、伴侣与照片吗？此操作不可撤销。", isPresented: $showClearConfirm, titleVisibility: .visible) {
                Button("全部清空", role: .destructive) {
                    store.clearAllData()
                    showBanner("已清空全部数据")
                }
                Button("取消", role: .cancel) {}
            }
            .overlay(alignment: .bottom) {
                if let msg = statusBanner {
                    Text(msg)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(theme.accent)
                        .clipShape(Capsule())
                        .shadow(radius: 8)
                        .padding(.bottom, 20)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }

    private func showBanner(_ text: String) {
        withAnimation { statusBanner = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation { statusBanner = nil }
        }
    }
}

struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
