import SwiftUI
import Charts

enum StatsRange: String, CaseIterable, Identifiable {
    case week = "本周"
    case month = "本月"
    case year = "本年"
    case all = "全部"

    var id: String { rawValue }
}

private struct TrendPoint: Identifiable {
    let id = UUID()
    let label: String
    let coupleCount: Int
    let soloCount: Int
}

private struct RankedStat: Identifiable {
    let id = UUID()
    let name: String
    let count: Int
    let ratio: Double
}

struct StatsTabView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedRange: StatsRange = .month

    private let calendar = Calendar.current

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    private var filteredRecords: [IntimacyRecord] {
        let now = Date()
        switch selectedRange {
        case .week:
            guard let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) else { return store.records }
            return store.records.filter { $0.date >= start }
        case .month:
            return store.records.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
        case .year:
            return store.records.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .year) }
        case .all:
            return store.records
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        headerSection
                        rangePicker

                        if filteredRecords.isEmpty {
                            emptyStatsView
                        } else {
                            kpiGrid
                            trendChartCard
                            timeOfDayCard
                            breakdownCard(title: "最常地点", items: topCounts(from: filteredRecords.map(\.location).filter { !$0.isEmpty }), color: theme.accent)
                            let posItems = topCounts(from: filteredRecords.flatMap(\.positions))
                            if !posItems.isEmpty {
                                breakdownCard(title: "偏爱体位", items: posItems, color: theme.soloColor)
                            }
                            let protItems = topCounts(from: filteredRecords.filter { $0.mode == .couple }.map(\.protection).filter { !$0.isEmpty })
                            if !protItems.isEmpty {
                                breakdownCard(title: "保护措施分布", items: protItems, color: theme.goldColor)
                            }
                            partnerStatsCard
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarHidden(true)
        }
    }

    // MARK: - Header & Range Picker

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("数据洞察")
                    .font(.system(size: 26, weight: .bold, design: .serif))
                    .foregroundColor(theme.primaryText)
                Text("了解你的亲密节奏与偏好")
                    .font(.subheadline)
                    .foregroundColor(theme.secondaryText)
            }
            Spacer()
        }
        .padding(.top, 4)
    }

    private var rangePicker: some View {
        HStack(spacing: 6) {
            ForEach(StatsRange.allCases) { range in
                let selected = selectedRange == range
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                        selectedRange = range
                    }
                } label: {
                    Text(range.rawValue)
                        .font(.subheadline.weight(selected ? .semibold : .regular))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(selected ? theme.accent.opacity(0.22) : theme.surface)
                        .foregroundColor(selected ? theme.accent : theme.secondaryText)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(selected ? theme.accent.opacity(0.6) : theme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - KPI Grid

    private var kpiGrid: some View {
        let count = filteredRecords.count
        let totalMins = filteredRecords.map(\.durationMinutes).reduce(0, +)
        let avgMins = count > 0 ? totalMins / count : 0
        let avgRating = count > 0 ? Double(filteredRecords.map(\.rating).reduce(0, +)) / Double(count) : 0
        let orgasmRate = count > 0 ? Int(Double(filteredRecords.filter(\.hasMyOrgasm).count) / Double(count) * 100) : 0
        let coupleCount = filteredRecords.filter { $0.mode == .couple }.count
        let soloCount = filteredRecords.filter { $0.mode == .solo }.count

        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: columns, spacing: 12) {
            kpiCard(title: "总次数", value: "\(count)", subtitle: "伴侣 \(coupleCount) · 独处 \(soloCount)", icon: "heart.fill", color: theme.coupleColor)
            kpiCard(title: "平均时长", value: "\(avgMins) 分钟", subtitle: "累计 \(totalMins) 分钟", icon: "clock.fill", color: theme.soloColor)
            kpiCard(title: "平均评分", value: String(format: "%.1f ★", avgRating), subtitle: "满分 5.0", icon: "star.fill", color: theme.goldColor)
            kpiCard(title: store.settings.discreetMode ? "达成率" : "高潮率", value: "\(orgasmRate)%", subtitle: "共 \(filteredRecords.map(\.myOrgasmCount).reduce(0, +)) 次", icon: "sparkles", color: theme.accent)
        }
    }

    private func kpiCard(title: String, value: String, subtitle: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundColor(theme.secondaryText)
                Spacer()
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(color)
            }
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(theme.primaryText)
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(theme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .aphroditeCard(theme, cornerRadius: 18, padding: 14)
    }

    // MARK: - Trend Chart

    private var trendChartCard: some View {
        let points = buildTrendPoints()
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("频率趋势")
                    .font(.headline)
                    .foregroundColor(theme.primaryText)
                Spacer()
                HStack(spacing: 12) {
                    Label("伴侣", systemImage: "circle.fill")
                        .font(.caption2)
                        .foregroundColor(theme.coupleColor)
                    Label("独处", systemImage: "circle.fill")
                        .font(.caption2)
                        .foregroundColor(theme.soloColor)
                }
            }

            Chart {
                ForEach(points) { point in
                    BarMark(
                        x: .value("时间", point.label),
                        y: .value("次数", point.coupleCount)
                    )
                    .foregroundStyle(theme.coupleColor.gradient)
                    .cornerRadius(5)

                    BarMark(
                        x: .value("时间", point.label),
                        y: .value("次数", point.soloCount)
                    )
                    .foregroundStyle(theme.soloColor.gradient)
                    .cornerRadius(5)
                }
            }
            .frame(height: 180)
            .chartYAxis {
                AxisMarks(position: .leading) {
                    AxisGridLine().foregroundStyle(theme.border)
                    AxisValueLabel().foregroundStyle(theme.secondaryText)
                }
            }
            .chartXAxis {
                AxisMarks {
                    AxisValueLabel().foregroundStyle(theme.secondaryText)
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Time of Day Distribution

    private var timeOfDayCard: some View {
        let slots: [(String, Int)] = [
            ("清晨 (6-11)", filteredRecords.filter { (6...11).contains(calendar.component(.hour, from: $0.date)) }.count),
            ("午后 (12-17)", filteredRecords.filter { (12...17).contains(calendar.component(.hour, from: $0.date)) }.count),
            ("傍晚 (18-21)", filteredRecords.filter { (18...21).contains(calendar.component(.hour, from: $0.date)) }.count),
            ("深夜 (22-5)", filteredRecords.filter {
                let h = calendar.component(.hour, from: $0.date)
                return h >= 22 || h <= 5
            }.count)
        ]
        let maxCount = max(1, slots.map(\.1).max() ?? 1)

        return VStack(alignment: .leading, spacing: 14) {
            Text("活跃时段分布")
                .font(.headline)
                .foregroundColor(theme.primaryText)

            VStack(spacing: 10) {
                ForEach(slots, id: \.0) { label, count in
                    HStack(spacing: 10) {
                        Text(label)
                            .font(.caption)
                            .foregroundColor(theme.secondaryText)
                            .frame(width: 82, alignment: .leading)

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(theme.surfaceElevated)
                                Capsule()
                                    .fill(theme.accentGradient)
                                    .frame(width: max(count > 0 ? 12 : 0, geo.size.width * CGFloat(count) / CGFloat(maxCount)))
                            }
                        }
                        .frame(height: 10)

                        Text("\(count)")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(theme.primaryText)
                            .frame(width: 24, alignment: .trailing)
                    }
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Ranked Breakdown Card

    private func breakdownCard(title: String, items: [RankedStat], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(theme.primaryText)

            ForEach(items.prefix(5)) { item in
                VStack(spacing: 5) {
                    HStack {
                        Text(item.name)
                            .font(.subheadline)
                            .foregroundColor(theme.primaryText)
                        Spacer()
                        Text("\(item.count) 次 (\(Int(item.ratio * 100))%)")
                            .font(.caption)
                            .foregroundColor(theme.secondaryText)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(theme.surfaceElevated)
                            Capsule()
                                .fill(color.opacity(0.85))
                                .frame(width: max(8, geo.size.width * item.ratio))
                        }
                    }
                    .frame(height: 7)
                }
            }
        }
        .aphroditeCard(theme)
    }

    // MARK: - Partner Stats

    private var partnerStatsCard: some View {
        let coupleRecords = filteredRecords.filter { $0.mode == .couple }
        let grouped = Dictionary(grouping: coupleRecords) { $0.partnerId }
        let rows: [(Partner, Int, Double)] = store.partners.compactMap { p in
            let list = grouped[p.id] ?? []
            guard !list.isEmpty else { return nil }
            let avg = Double(list.map(\.rating).reduce(0, +)) / Double(list.count)
            return (p, list.count, avg)
        }.sorted { $0.1 > $1.1 }

        return Group {
            if !rows.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("伴侣互动")
                        .font(.headline)
                        .foregroundColor(theme.primaryText)

                    ForEach(rows, id: \.0.id) { partner, count, avg in
                        HStack(spacing: 12) {
                            Text(partner.emoji)
                                .font(.title3)
                                .frame(width: 38, height: 38)
                                .background(Color(hex: partner.colorHex).opacity(0.18))
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text(partner.name)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(theme.primaryText)
                                Text("平均评分 \(String(format: "%.1f", avg)) ★")
                                    .font(.caption)
                                    .foregroundColor(theme.secondaryText)
                            }
                            Spacer()
                            Text("\(count) 次")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(Color(hex: partner.colorHex))
                        }
                    }
                }
                .aphroditeCard(theme)
            }
        }
    }

    // MARK: - Empty View

    private var emptyStatsView: some View {
        VStack(spacing: 14) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 38))
                .foregroundColor(theme.accent.opacity(0.6))
            Text("当前时间范围内暂无记录")
                .font(.headline)
                .foregroundColor(theme.primaryText)
            Text("在日历页添加记录，或在「设置」中生成演示数据即可预览统计图表")
                .font(.caption)
                .foregroundColor(theme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
        .aphroditeCard(theme)
    }

    // MARK: - Helpers

    private func topCounts(from values: [String]) -> [RankedStat] {
        guard !values.isEmpty else { return [] }
        let counts = Dictionary(grouping: values, by: { $0 }).mapValues(\.count)
        let total = Double(values.count)
        return counts.map { RankedStat(name: $0.key, count: $0.value, ratio: Double($0.value) / total) }
            .sorted { $0.count > $1.count }
    }

    private func buildTrendPoints() -> [TrendPoint] {
        let now = Date()
        switch selectedRange {
        case .week:
            let f = DateFormatter()
            f.locale = Locale(identifier: "zh_CN")
            f.dateFormat = "E"
            return (0..<7).reversed().compactMap { offset in
                guard let day = calendar.date(byAdding: .day, value: -offset, to: now) else { return nil }
                let dayRecs = filteredRecords.filter { calendar.isDate($0.date, inSameDayAs: day) }
                return TrendPoint(
                    label: f.string(from: day),
                    coupleCount: dayRecs.filter { $0.mode == .couple }.count,
                    soloCount: dayRecs.filter { $0.mode == .solo }.count
                )
            }
        case .month:
            // Group into 4-5 weeks of the current month
            var buckets: [Int: [IntimacyRecord]] = [:]
            for rec in filteredRecords {
                let weekOfMonth = calendar.component(.weekOfMonth, from: rec.date)
                buckets[weekOfMonth, default: []].append(rec)
            }
            return (1...5).map { w in
                let recs = buckets[w] ?? []
                return TrendPoint(
                    label: "第\(w)周",
                    coupleCount: recs.filter { $0.mode == .couple }.count,
                    soloCount: recs.filter { $0.mode == .solo }.count
                )
            }
        case .year, .all:
            let currentYear = calendar.component(.year, from: now)
            return (1...12).map { month in
                let recs = filteredRecords.filter {
                    calendar.component(.month, from: $0.date) == month &&
                    (selectedRange == .all || calendar.component(.year, from: $0.date) == currentYear)
                }
                return TrendPoint(
                    label: "\(month)月",
                    coupleCount: recs.filter { $0.mode == .couple }.count,
                    soloCount: recs.filter { $0.mode == .solo }.count
                )
            }
        }
    }
}
