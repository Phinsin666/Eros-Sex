import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedTab = 0
    @State private var selectedDate = Date()

    @State private var showEditor = false
    @State private var editingRecord: IntimacyRecord? = nil
    @State private var editorInitialDate = Date()
    @State private var editorInitialDuration: Int? = nil

    @State private var showTimer = false

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            CalendarTabView(
                selectedDate: $selectedDate,
                onAddRecord: { date in
                    editingRecord = nil
                    editorInitialDate = combineDateWithCurrentTime(date)
                    editorInitialDuration = nil
                    showEditor = true
                },
                onOpenTimer: {
                    showTimer = true
                },
                onEditRecord: { record in
                    editingRecord = record
                    editorInitialDate = record.date
                    editorInitialDuration = nil
                    showEditor = true
                }
            )
            .tabItem {
                Label("日历", systemImage: "calendar")
            }
            .tag(0)

            StatsTabView()
                .tabItem {
                    Label("统计", systemImage: "chart.bar.fill")
                }
                .tag(1)

            SettingsTabView()
                .tabItem {
                    Label("设置", systemImage: "slider.horizontal.3")
                }
                .tag(2)
        }
        .tint(theme.accent)
        .sheet(isPresented: $showEditor) {
            RecordEditorSheet(
                record: editingRecord,
                initialDate: editorInitialDate,
                initialDuration: editorInitialDuration
            )
        }
        .sheet(isPresented: $showTimer) {
            TimerSheetView { startDate, durationMinutes in
                editingRecord = nil
                editorInitialDate = startDate
                editorInitialDuration = durationMinutes
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showEditor = true
                }
            }
        }
    }

    private func combineDateWithCurrentTime(_ date: Date) -> Date {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return Date() }
        let nowComponents = cal.dateComponents([.hour, .minute], from: Date())
        return cal.date(
            bySettingHour: nowComponents.hour ?? 22,
            minute: nowComponents.minute ?? 0,
            second: 0,
            of: date
        ) ?? date
    }
}
