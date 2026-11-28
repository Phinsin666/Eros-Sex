import SwiftUI

struct RecordDetailSheet: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    let record: IntimacyRecord
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var showDeleteConfirm = false

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        heroCard
                        metricsGrid
                        if record.mode == .couple {
                            coupleDetailsCard
                        } else {
                            soloDetailsCard
                        }
                        if !record.note.isEmpty || record.photoFilename != nil {
                            sweetMomentCard
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("记录详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                        .foregroundColor(theme.secondaryText)
                }
                ToolbarItemGroup(placement: .primaryAction) {
                    Button(action: onEdit) {
                        Image(systemName: "pencil")
                            .foregroundColor(theme.accent)
                    }
                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        Image(systemName: "trash")
                            .foregroundColor(.red.opacity(0.85))
                    }
                }
            }
            .confirmationDialog("确定删除这条记录吗？", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("删除记录", role: .destructive) { onDelete() }
                Button("取消", role: .cancel) {}
            }
        }
    }

    private var heroCard: some View {
        let partner = store.partner(for: record.partnerId)
        let accent = record.mode == .couple ? theme.coupleColor : theme.soloColor

        return VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.2))
                    .frame(width: 68, height: 68)
                if record.mode == .couple, let partner {
                    Text(partner.emoji).font(.system(size: 32))
                } else {
                    Image(systemName: record.mode.icon)
                        .font(.system(size: 28))
                        .foregroundColor(accent)
                }
            }

            Text(record.mode == .couple ? (partner?.name ?? "伴侣亲密") : (store.settings.discreetMode ? "个人记录" : "独处时光"))
                .font(.title3.weight(.bold))
                .foregroundColor(theme.primaryText)

            Text(formattedFullDate(record.date))
                .font(.caption)
                .foregroundColor(theme.secondaryText)

            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= record.rating ? "star.fill" : "star")
                        .foregroundColor(star <= record.rating ? theme.goldColor : theme.secondaryText.opacity(0.25))
                }
            }
        }
        .frame(maxWidth: .infinity)
        .aphroditeCard(theme, cornerRadius: 24, padding: 20)
    }

    private var metricsGrid: some View {
        HStack(spacing: 12) {
            metricBox(title: "持续时长", value: "\(record.durationMinutes) 分钟", icon: "clock.fill", color: theme.soloColor)
            metricBox(title: "事后心情", value: "\(record.mood.emoji) \(record.mood.title)", icon: "heart.text.square", color: theme.accent)
        }
    }

    private func metricBox(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundColor(theme.secondaryText)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(theme.primaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .aphroditeCard(theme, cornerRadius: 18, padding: 14)
    }

    private var coupleDetailsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("亲密细节")
                .font(.headline)
                .foregroundColor(theme.primaryText)

            detailRow(label: "地点", value: record.location.isEmpty ? "未填写" : record.location)
            detailRow(label: "保护措施", value: record.protection.isEmpty ? "未填写" : record.protection)
            detailRow(label: "发起方", value: record.initiator.title)
            if !record.finishLocation.isEmpty {
                detailRow(label: "结束方式", value: record.finishLocation)
            }
            detailRow(
                label: store.settings.discreetMode ? "我的达成" : "我的高潮",
                value: record.myOrgasmCount > 0 ? "是（\(record.myOrgasmCount) 次）" : "否"
            )
            detailRow(
                label: store.settings.discreetMode ? "对方达成" : "伴侣高潮",
                value: record.partnerOrgasmCount > 0 ? "是（\(record.partnerOrgasmCount) 次）" : "否"
            )

            if !record.positions.isEmpty {
                tagSection(title: "体位 / 姿势", tags: record.positions, color: theme.accent)
            }
            if !record.accessories.isEmpty {
                tagSection(title: "氛围与道具", tags: record.accessories, color: theme.soloColor)
            }
        }
        .aphroditeCard(theme, cornerRadius: 20, padding: 16)
    }

    private var soloDetailsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("独处细节")
                .font(.headline)
                .foregroundColor(theme.primaryText)

            detailRow(label: "地点", value: record.location.isEmpty ? "未填写" : record.location)
            detailRow(label: "辅助内容/影片", value: record.soloMediaUsed ? "有使用" : "未使用")
            detailRow(
                label: store.settings.discreetMode ? "达成次数" : "高潮次数",
                value: record.myOrgasmCount > 0 ? "\(record.myOrgasmCount) 次" : "未高潮"
            )

            if !record.accessories.isEmpty {
                tagSection(title: "方式与道具", tags: record.accessories, color: theme.soloColor)
            }
        }
        .aphroditeCard(theme, cornerRadius: 20, padding: 16)
    }

    private var sweetMomentCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("甜蜜时刻", systemImage: "sparkles")
                .font(.headline)
                .foregroundColor(theme.primaryText)

            if !record.note.isEmpty {
                Text(record.note)
                    .font(.subheadline)
                    .foregroundColor(theme.primaryText.opacity(0.9))
                    .lineSpacing(4)
            }

            if let image = store.loadPhoto(named: record.photoFilename) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .aphroditeCard(theme, cornerRadius: 20, padding: 16)
    }

    private func detailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(theme.secondaryText)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundColor(theme.primaryText)
        }
    }

    private func tagSection(title: String, tags: [String], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(theme.secondaryText)
            FlowLayout(spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption.weight(.medium))
                        .foregroundColor(color)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(color.opacity(0.15))
                        .clipShape(Capsule())
                }
            }
        }
    }

    private func formattedFullDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy年M月d日 EEEE HH:mm"
        return f.string(from: date)
    }
}
