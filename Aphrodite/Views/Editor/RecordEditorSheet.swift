import SwiftUI
import PhotosUI

struct RecordEditorSheet: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var draft: IntimacyRecord
    private let isEditing: Bool

    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var previewImage: UIImage? = nil
    @State private var photoRemoved: Bool = false

    @State private var showSaveTemplateAlert = false
    @State private var templateName = ""
    @State private var showQuickPartnerAlert = false
    @State private var newPartnerName = ""

    init(record: IntimacyRecord? = nil, initialDate: Date = Date(), initialDuration: Int? = nil) {
        if let existing = record {
            _draft = State(initialValue: existing)
            isEditing = true
        } else {
            var newRecord = IntimacyRecord(date: initialDate)
            if let duration = initialDuration {
                newRecord.durationMinutes = max(1, duration)
            }
            _draft = State(initialValue: newRecord)
            isEditing = false
        }
    }

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        modePicker
                        if !store.templates.isEmpty {
                            templatesBar
                        }
                        basicInfoCard
                        if draft.mode == .couple {
                            partnerCard
                            locationCard
                            protectionCard
                            positionsCard
                            initiatorAndFinishCard
                            accessoriesCard(title: "氛围与道具", options: store.settings.accessories)
                        } else {
                            locationCard
                            soloOptionsCard
                            accessoriesCard(title: "方式与道具", options: store.settings.soloAccessories)
                        }
                        experienceCard
                        sweetMomentCard
                    }
                    .padding(16)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle(isEditing ? "编辑记录" : "新增记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundColor(theme.secondaryText)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("保存") {
                        saveRecord()
                    }
                    .font(.headline)
                    .foregroundColor(theme.accent)
                }
            }
            .onAppear {
                if !isEditing && draft.partnerId == nil {
                    draft.partnerId = store.partners.first?.id
                }
                if previewImage == nil, let existingPhoto = draft.photoFilename {
                    previewImage = store.loadPhoto(named: existingPhoto)
                }
            }
            .onChange(of: selectedPhotoItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await MainActor.run {
                            previewImage = image
                            photoRemoved = false
                        }
                    }
                }
            }
            .alert("存为快捷模板", isPresented: $showSaveTemplateAlert) {
                TextField("模板名称，如：周末浪漫", text: $templateName)
                Button("保存") {
                    let trimmed = templateName.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    let tpl = RecordTemplate(
                        name: trimmed,
                        icon: draft.mode == .couple ? "heart.fill" : "sparkles",
                        mode: draft.mode,
                        durationMinutes: draft.durationMinutes,
                        partnerId: draft.partnerId,
                        location: draft.location,
                        protection: draft.protection,
                        positions: draft.positions,
                        initiator: draft.initiator,
                        finishLocation: draft.finishLocation,
                        accessories: draft.accessories,
                        soloMediaUsed: draft.soloMediaUsed,
                        mood: draft.mood,
                        rating: draft.rating
                    )
                    store.upsertTemplate(tpl)
                    templateName = ""
                }
                Button("取消", role: .cancel) { templateName = "" }
            }
            .alert("快速添加伴侣", isPresented: $showQuickPartnerAlert) {
                TextField("昵称", text: $newPartnerName)
                Button("添加") {
                    let trimmed = newPartnerName.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    let p = Partner(name: trimmed, emoji: "🌹", colorHex: theme.palette.primaryHex)
                    store.upsertPartner(p)
                    draft.partnerId = p.id
                    newPartnerName = ""
                }
                Button("取消", role: .cancel) { newPartnerName = "" }
            }
        }
    }

    // MARK: - Mode Switch

    private var modePicker: some View {
        HStack(spacing: 8) {
            ForEach(ActivityMode.allCases) { mode in
                let selected = draft.mode == mode
                let activeColor = mode == .couple ? theme.coupleColor : theme.soloColor
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        draft.mode = mode
                        if mode == .solo {
                            draft.partnerOrgasmCount = 0
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: mode.icon)
                        Text(store.settings.discreetMode ? mode.discreetTitle : mode.title)
                            .fontWeight(.semibold)
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(selected ? activeColor.opacity(0.22) : theme.surface)
                    .foregroundColor(selected ? activeColor : theme.secondaryText)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(selected ? activeColor : theme.border, lineWidth: selected ? 1.3 : 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Quick Templates

    private var templatesBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("快捷模板")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(theme.secondaryText)
                Spacer()
                Button {
                    showSaveTemplateAlert = true
                } label: {
                    Label("存为模板", systemImage: "plus.circle")
                        .font(.caption)
                        .foregroundColor(theme.accent)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(store.templates) { tpl in
                        Button {
                            applyTemplate(tpl)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: tpl.icon)
                                    .font(.caption)
                                Text(tpl.name)
                                    .font(.caption.weight(.medium))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(theme.surface)
                            .foregroundColor(theme.primaryText)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(theme.border, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Basic Info (Date & Duration)

    private var basicInfoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            DatePicker("日期与时间", selection: $draft.date)
                .tint(theme.accent)
                .foregroundColor(theme.primaryText)

            Divider().background(theme.border)

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("持续时长")
                        .font(.subheadline)
                        .foregroundColor(theme.primaryText)
                    Spacer()
                    Text("\(draft.durationMinutes) 分钟")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(theme.accent)
                }

                Slider(
                    value: Binding(
                        get: { Double(draft.durationMinutes) },
                        set: { draft.durationMinutes = Int($0) }
                    ),
                    in: 1...120,
                    step: 1
                )
                .tint(theme.accent)

                HStack(spacing: 8) {
                    ForEach([5, 15, 25, 40, 60], id: \.self) { mins in
                        SelectableChip(
                            title: "\(mins)分",
                            isSelected: draft.durationMinutes == mins,
                            accent: theme.accent,
                            surface: theme.surfaceElevated,
                            textColor: theme.secondaryText
                        ) {
                            draft.durationMinutes = mins
                        }
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Partner Selection

    private var partnerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("伴侣")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.primaryText)
                Spacer()
                Button {
                    showQuickPartnerAlert = true
                } label: {
                    Label("新增", systemImage: "person.badge.plus")
                        .font(.caption)
                        .foregroundColor(theme.accent)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(store.partners) { partner in
                        let selected = draft.partnerId == partner.id
                        Button {
                            draft.partnerId = partner.id
                        } label: {
                            HStack(spacing: 6) {
                                Text(partner.emoji)
                                Text(partner.name)
                                    .font(.subheadline.weight(selected ? .semibold : .regular))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(selected ? Color(hex: partner.colorHex).opacity(0.22) : theme.surfaceElevated)
                            .foregroundColor(selected ? Color(hex: partner.colorHex) : theme.primaryText)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule().stroke(selected ? Color(hex: partner.colorHex) : .clear, lineWidth: 1.2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Location

    private var locationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("地点")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(theme.primaryText)

            FlowLayout(spacing: 8) {
                ForEach(store.settings.locations, id: \.self) { loc in
                    SelectableChip(
                        title: loc,
                        isSelected: draft.location == loc,
                        accent: theme.accent,
                        surface: theme.surfaceElevated,
                        textColor: theme.primaryText
                    ) {
                        draft.location = (draft.location == loc) ? "" : loc
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Protection

    private var protectionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("保护措施")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(theme.primaryText)

            FlowLayout(spacing: 8) {
                ForEach(store.settings.protections, id: \.self) { item in
                    SelectableChip(
                        title: item,
                        isSelected: draft.protection == item,
                        accent: theme.accent,
                        surface: theme.surfaceElevated,
                        textColor: theme.primaryText
                    ) {
                        draft.protection = (draft.protection == item) ? "" : item
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Positions (Multi-select)

    private var positionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("体位 / 姿势")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.primaryText)
                Spacer()
                Text("可多选")
                    .font(.caption)
                    .foregroundColor(theme.secondaryText)
            }

            FlowLayout(spacing: 8) {
                ForEach(store.settings.positions, id: \.self) { pos in
                    let isSelected = draft.positions.contains(pos)
                    SelectableChip(
                        title: pos,
                        isSelected: isSelected,
                        accent: theme.accent,
                        surface: theme.surfaceElevated,
                        textColor: theme.primaryText
                    ) {
                        if isSelected {
                            draft.positions.removeAll { $0 == pos }
                        } else {
                            draft.positions.append(pos)
                        }
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Initiator & Finish

    private var initiatorAndFinishCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Text("谁发起的")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.primaryText)
                HStack(spacing: 8) {
                    ForEach(Initiator.allCases) { item in
                        SelectableChip(
                            title: item.title,
                            isSelected: draft.initiator == item,
                            accent: theme.accent,
                            surface: theme.surfaceElevated,
                            textColor: theme.primaryText
                        ) {
                            draft.initiator = item
                        }
                    }
                }
            }

            Divider().background(theme.border)

            VStack(alignment: .leading, spacing: 10) {
                Text("结束位置 / 方式")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.primaryText)
                FlowLayout(spacing: 8) {
                    ForEach(store.settings.finishLocations, id: \.self) { item in
                        SelectableChip(
                            title: item,
                            isSelected: draft.finishLocation == item,
                            accent: theme.soloColor,
                            surface: theme.surfaceElevated,
                            textColor: theme.primaryText
                        ) {
                            draft.finishLocation = (draft.finishLocation == item) ? "" : item
                        }
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Solo Options

    private var soloOptionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $draft.soloMediaUsed) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("辅助内容 / 影片")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(theme.primaryText)
                    Text("是否观看了视频、音频或文字内容")
                        .font(.caption)
                        .foregroundColor(theme.secondaryText)
                }
            }
            .tint(theme.soloColor)
        }
        .aphroditeCard(theme)
    }

    // MARK: - Accessories

    private func accessoriesCard(title: String, options: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.primaryText)
                Spacer()
                Text("可多选")
                    .font(.caption)
                    .foregroundColor(theme.secondaryText)
            }

            FlowLayout(spacing: 8) {
                ForEach(options, id: \.self) { item in
                    let isSelected = draft.accessories.contains(item)
                    SelectableChip(
                        title: item,
                        isSelected: isSelected,
                        accent: theme.soloColor,
                        surface: theme.surfaceElevated,
                        textColor: theme.primaryText
                    ) {
                        if isSelected {
                            draft.accessories.removeAll { $0 == item }
                        } else {
                            draft.accessories.append(item)
                        }
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Experience (Orgasm, Mood, Rating)

    private var experienceCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("体验与感受")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(theme.primaryText)

            Stepper(value: $draft.myOrgasmCount, in: 0...10) {
                HStack {
                    Text(store.settings.discreetMode ? "我的达成次数" : "我的高潮次数")
                        .font(.subheadline)
                        .foregroundColor(theme.primaryText)
                    Spacer()
                    Text("\(draft.myOrgasmCount) 次")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(theme.accent)
                }
            }

            if draft.mode == .couple {
                Stepper(value: $draft.partnerOrgasmCount, in: 0...10) {
                    HStack {
                        Text(store.settings.discreetMode ? "对方达成次数" : "伴侣高潮次数")
                            .font(.subheadline)
                            .foregroundColor(theme.primaryText)
                        Spacer()
                        Text("\(draft.partnerOrgasmCount) 次")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(theme.soloColor)
                    }
                }
            }

            Divider().background(theme.border)

            VStack(alignment: .leading, spacing: 10) {
                Text("事后心情")
                    .font(.caption)
                    .foregroundColor(theme.secondaryText)
                FlowLayout(spacing: 8) {
                    ForEach(MoodOption.allCases) { mood in
                        SelectableChip(
                            title: "\(mood.emoji) \(mood.title)",
                            isSelected: draft.mood == mood,
                            accent: theme.accent,
                            surface: theme.surfaceElevated,
                            textColor: theme.primaryText
                        ) {
                            draft.mood = mood
                        }
                    }
                }
            }

            Divider().background(theme.border)

            HStack {
                Text("综合评分")
                    .font(.subheadline)
                    .foregroundColor(theme.primaryText)
                Spacer()
                HStack(spacing: 8) {
                    ForEach(1...5, id: \.self) { star in
                        Button {
                            draft.rating = star
                        } label: {
                            Image(systemName: star <= draft.rating ? "star.fill" : "star")
                                .font(.title3)
                                .foregroundColor(star <= draft.rating ? theme.goldColor : theme.secondaryText.opacity(0.35))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Sweet Moment (Note + Photo)

    private var sweetMomentCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("甜蜜时刻", systemImage: "sparkles")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.primaryText)
                Spacer()
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Label(previewImage == nil ? "添加私密照片" : "更换照片", systemImage: "photo.badge.plus")
                        .font(.caption.weight(.medium))
                        .foregroundColor(theme.accent)
                }
            }

            TextField("写下这一刻的心情或小秘密...", text: $draft.note, axis: .vertical)
                .lineLimit(3...6)
                .font(.subheadline)
                .padding(12)
                .background(theme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .foregroundColor(theme.primaryText)

            if let image = previewImage {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    Button {
                        previewImage = nil
                        selectedPhotoItem = nil
                        photoRemoved = true
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                            .shadow(radius: 4)
                            .padding(8)
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Actions

    private func applyTemplate(_ tpl: RecordTemplate) {
        withAnimation(.easeInOut(duration: 0.2)) {
            draft.mode = tpl.mode
            draft.durationMinutes = tpl.durationMinutes
            draft.partnerId = tpl.partnerId ?? store.partners.first?.id
            draft.location = tpl.location
            draft.protection = tpl.protection
            draft.positions = tpl.positions
            draft.initiator = tpl.initiator
            draft.finishLocation = tpl.finishLocation
            draft.accessories = tpl.accessories
            draft.soloMediaUsed = tpl.soloMediaUsed
            draft.mood = tpl.mood
            draft.rating = tpl.rating
        }
    }

    private func saveRecord() {
        if photoRemoved, let oldFile = draft.photoFilename {
            store.deletePhoto(named: oldFile)
            draft.photoFilename = nil
        } else if let image = previewImage, selectedPhotoItem != nil {
            if let oldFile = draft.photoFilename {
                store.deletePhoto(named: oldFile)
            }
            draft.photoFilename = store.savePhoto(image)
        }
        store.upsertRecord(draft)
        dismiss()
    }
}
