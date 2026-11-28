import SwiftUI

struct CalendarTabView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme

    @Binding var selectedDate: Date
    let onAddRecord: (Date) -> Void
    let onOpenTimer: () -> Void
    let onEditRecord: (IntimacyRecord) -> Void

    @State private var displayedMonth: Date = Date()
    @State private var viewingRecord: IntimacyRecord? = nil

    private let calendar: Calendar = {
        var cal = Calendar.current
        cal.firstWeekday = 2 // Monday first
        return cal
    }()

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    private var weekdaySymbols: [String] {
        ["一", "二", "三", "四", "五", "六", "日"]
    }

    private var monthRecords: [IntimacyRecord] {
        store.records(inMonth: displayedMonth, calendar: calendar)
    }

    private var selectedDayRecords: [IntimacyRecord] {
        store.records(on: selectedDate, calendar: calendar)
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                theme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        headerSection
                        monthSummaryStrip
                        calendarCard
                        selectedDaySection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }

                // Floating Action Cluster (Timer + Quick Add)
                HStack(spacing: 12) {
                    Button(action: onOpenTimer) {
                        Image(systemName: "timer")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(theme.accent)
                            .frame(width: 48, height: 48)
                            .background(theme.surface)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(theme.accent.opacity(0.35), lineWidth: 1))
                            .shadow(color: Color.black.opacity(0.22), radius: 10, y: 5)
                    }

                    Button {
                        onAddRecord(selectedDate)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .bold))
                            Text("记录")
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .frame(height: 50)
                        .background(theme.accentGradient)
                        .clipShape(Capsule())
                        .shadow(color: theme.accent.opacity(0.4), radius: 12, y: 6)
                    }
                }
                .padding(.trailing, 20)
                .padding(.bottom, 18)
            }
            .navigationBarHidden(true)
            .sheet(item: $viewingRecord) { record in
                RecordDetailSheet(
                    record: record,
                    onEdit: {
                        viewingRecord = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            onEditRecord(record)
                        }
                    },
                    onDelete: {
                        viewingRecord = nil
                        store.deleteRecord(record)
                    }
                )
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.settings.discreetMode ? "生活手账" : "Aphrodite")
                    .font(.system(size: 26, weight: .bold, design: .serif))
                    .foregroundColor(theme.primaryText)
                Text(monthTitle(displayedMonth))
                    .font(.subheadline)
                    .foregroundColor(theme.secondaryText)
            }

            Spacer()

            HStack(spacing: 8) {
                if !calendar.isDate(displayedMonth, equalTo: Date(), toGranularity: .month)
                    || !calendar.isDateInToday(selectedDate) {
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            displayedMonth = Date()
                            selectedDate = Date()
                        }
                    } label: {
                        Text("今天")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(theme.accent)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(theme.accent.opacity(0.15))
                            .clipShape(Capsule())
                    }
                }

                Button { shiftMonth(-1) } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.primaryText)
                        .frame(width: 34, height: 34)
                        .background(theme.surface)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(theme.border, lineWidth: 1))
                }

                Button { shiftMonth(1) } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.primaryText)
                        .frame(width: 34, height: 34)
                        .background(theme.surface)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(theme.border, lineWidth: 1))
                }
            }
        }
        .padding(.top, 4)
    }

    // MARK: - Month Summary Strip

    private var monthSummaryStrip: some View {
        let totalCount = monthRecords.count
        let avgDuration = totalCount > 0 ? monthRecords.map(\.durationMinutes).reduce(0, +) / totalCount : 0
        let avgRating = totalCount > 0 ? Double(monthRecords.map(\.rating).reduce(0, +)) / Double(totalCount) : 0
        let orgasmRate = totalCount > 0 ? Int((Double(monthRecords.filter(\.hasMyOrgasm).count) / Double(totalCount)) * 100) : 0

        return HStack(spacing: 10) {
            summaryPill(value: "\(totalCount)", label: "本月次数", color: theme.coupleColor)
            summaryPill(value: "\(avgDuration)m", label: "平均时长", color: theme.soloColor)
            summaryPill(value: totalCount > 0 ? String(format: "%.1f", avgRating) : "-", label: "平均评分", color: theme.goldColor)
            summaryPill(value: totalCount > 0 ? "\(orgasmRate)%" : "-", label: store.settings.discreetMode ? "达成率" : "高潮率", color: theme.accent)
        }
    }

    private func summaryPill(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.caption2)
                .foregroundColor(theme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(theme.border, lineWidth: 1)
                )
        )
    }

    // MARK: - Calendar Grid Card

    private var calendarCard: some View {
        let days = makeMonthGridDays(for: displayedMonth)
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

        return VStack(spacing: 14) {
            // Weekday headers
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption.weight(.medium))
                        .foregroundColor(theme.secondaryText)
                        .frame(maxWidth: .infinity)
                }
            }

            // Day cells
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(days.enumerated()), id: \.offset) { _, dateOpt in
                    if let date = dateOpt {
                        dayCell(for: date)
                    } else {
                        Color.clear.frame(height: 46)
                    }
                }
            }

            // Legend
            HStack(spacing: 16) {
                HStack(spacing: 5) {
                    Circle().fill(theme.coupleColor).frame(width: 6, height: 6)
                    Text(store.settings.discreetMode ? "双人" : "伴侣亲密")
                        .font(.caption2)
                        .foregroundColor(theme.secondaryText)
                }
                HStack(spacing: 5) {
                    Circle().fill(theme.soloColor).frame(width: 6, height: 6)
                    Text(store.settings.discreetMode ? "个人" : "独处时光")
                        .font(.caption2)
                        .foregroundColor(theme.secondaryText)
                }
                Spacer()
            }
            .padding(.top, 2)
        }
        .aphroditeCard(theme, cornerRadius: 24, padding: 16)
    }

    private func dayCell(for date: Date) -> some View {
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        let isToday = calendar.isDateInToday(date)
        let dayEntries = store.records(on: date, calendar: calendar)
        let hasCouple = dayEntries.contains { $0.mode == .couple }
        let hasSolo = dayEntries.contains { $0.mode == .solo }
        let dayNum = calendar.component(.day, from: date)

        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                selectedDate = date
            }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(theme.accentGradient)
                            .frame(width: 34, height: 34)
                    } else if !dayEntries.isEmpty {
                        Circle()
                            .fill((hasCouple ? theme.coupleColor : theme.soloColor).opacity(0.16))
                            .frame(width: 34, height: 34)
                    } else if isToday {
                        Circle()
                            .stroke(theme.accent.opacity(0.6), lineWidth: 1.2)
                            .frame(width: 34, height: 34)
                    }

                    Text("\(dayNum)")
                        .font(.system(size: 14, weight: isSelected || isToday ? .bold : .medium, design: .rounded))
                        .foregroundColor(isSelected ? .white : (isToday ? theme.accent : theme.primaryText))
                }

                HStack(spacing: 3) {
                    if hasCouple {
                        Circle()
                            .fill(theme.coupleColor)
                            .frame(width: 5, height: 5)
                    }
                    if hasSolo {
                        Circle()
                            .fill(theme.soloColor)
                            .frame(width: 5, height: 5)
                    }
                    if dayEntries.count > 2 {
                        Text("+\(dayEntries.count - 2)")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(theme.secondaryText)
                    }
                }
                .frame(height: 6)
            }
            .frame(height: 46)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Selected Day Records

    private var selectedDaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(selectedDayTitle(selectedDate))
                    .font(.headline)
                    .foregroundColor(theme.primaryText)
                Spacer()
                Text("\(selectedDayRecords.count) 条记录")
                    .font(.caption)
                    .foregroundColor(theme.secondaryText)
            }

            if selectedDayRecords.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "moon.stars")
                        .font(.system(size: 28))
                        .foregroundColor(theme.accent.opacity(0.6))
                    Text("这一天还没有留下印记")
                        .font(.subheadline)
                        .foregroundColor(theme.secondaryText)
                    Button {
                        onAddRecord(selectedDate)
                    } label: {
                        Text("添加一条记录")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(theme.accent)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(theme.accent.opacity(0.14))
                            .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 26)
                .aphroditeCard(theme, cornerRadius: 20, padding: 16)
            } else {
                ForEach(selectedDayRecords) { record in
                    recordRowCard(record)
                        .onTapGesture {
                            viewingRecord = record
                        }
                }
            }
        }
    }

    private func recordRowCard(_ record: IntimacyRecord) -> some View {
        let partner = store.partner(for: record.partnerId)
        let badgeColor = record.mode == .couple ? theme.coupleColor : theme.soloColor

        return HStack(spacing: 14) {
            // Left icon badge
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(badgeColor.opacity(0.18))
                    .frame(width: 48, height: 48)
                if record.mode == .couple, let partner {
                    Text(partner.emoji)
                        .font(.system(size: 22))
                } else {
                    Image(systemName: record.mode.icon)
                        .font(.system(size: 20))
                        .foregroundColor(badgeColor)
                }
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(record.mode == .couple ? (partner?.name ?? "伴侣亲密") : (store.settings.discreetMode ? "个人记录" : "独处时光"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(theme.primaryText)

                    Text(record.mood.emoji)
                        .font(.caption)

                    Spacer()

                    Text(timeString(record.date))
                        .font(.caption)
                        .foregroundColor(theme.secondaryText)
                }

                HStack(spacing: 8) {
                    Label("\(record.durationMinutes) 分钟", systemImage: "clock")
                    if !record.location.isEmpty {
                        Label(record.location, systemImage: "mappin.and.ellipse")
                    }
                    if record.mode == .couple && !record.protection.isEmpty {
                        Text(record.protection)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(theme.surfaceElevated)
                            .clipShape(Capsule())
                    }
                }
                .font(.caption)
                .foregroundColor(theme.secondaryText)

                HStack(spacing: 3) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= record.rating ? "star.fill" : "star")
                            .font(.system(size: 10))
                            .foregroundColor(star <= record.rating ? theme.goldColor : theme.secondaryText.opacity(0.3))
                    }
                    if record.photoFilename != nil {
                        Spacer()
                        Image(systemName: "photo.fill")
                            .font(.caption2)
                            .foregroundColor(theme.accent)
                    }
                }
            }
        }
        .aphroditeCard(theme, cornerRadius: 18, padding: 14)
        .contextMenu {
            Button {
                onEditRecord(record)
            } label: {
                Label("编辑记录", systemImage: "pencil")
            }
            Button(role: .destructive) {
                store.deleteRecord(record)
            } label: {
                Label("删除", systemImage: "trash")
            }
        }
    }

    // MARK: - Helpers

    private func shiftMonth(_ delta: Int) {
        if let next = calendar.date(byAdding: .month, value: delta, to: displayedMonth) {
            withAnimation(.easeInOut(duration: 0.2)) {
                displayedMonth = next
            }
        }
    }

    private func monthTitle(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy年 M月"
        return f.string(from: date)
    }

    private func selectedDayTitle(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 EEEE"
        return f.string(from: date)
    }

    private func timeString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    private func makeMonthGridDays(for monthDate: Date) -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: monthDate),
              let dayRange = calendar.range(of: .day, in: .month, for: monthDate) else {
            return []
        }

        let firstDay = monthInterval.start
        // Convert weekday to Monday=0...Sunday=6
        let weekday = calendar.component(.weekday, from: firstDay)
        let leadingEmpty = (weekday + 5) % 7

        var result: [Date?] = Array(repeating: nil, count: leadingEmpty)
        for day in dayRange {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                result.append(date)
            }
        }
        return result
    }
}
