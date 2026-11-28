import SwiftUI

struct TimerSheetView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    let onFinish: (Date, Int) -> Void

    @State private var isRunning = false
    @State private var elapsedSeconds: Int = 0
    @State private var startedAt: Date? = nil
    @State private var pulseScale: CGFloat = 1.0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.background.ignoresSafeArea()

                VStack(spacing: 36) {
                    Spacer()

                    ZStack {
                        // Ambient breathing glow
                        Circle()
                            .fill(theme.accent.opacity(isRunning ? 0.18 : 0.08))
                            .frame(width: 260, height: 260)
                            .scaleEffect(isRunning ? pulseScale : 1.0)
                            .animation(
                                isRunning
                                    ? .easeInOut(duration: 2.0).repeatForever(autoreverses: true)
                                    : .easeOut(duration: 0.4),
                                value: pulseScale
                            )

                        Circle()
                            .stroke(theme.border, lineWidth: 6)
                            .frame(width: 220, height: 220)

                        Circle()
                            .trim(from: 0, to: CGFloat(elapsedSeconds % 60) / 60.0)
                            .stroke(theme.accentGradient, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .frame(width: 220, height: 220)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 0.9), value: elapsedSeconds)

                        VStack(spacing: 6) {
                            Text(formattedTime(elapsedSeconds))
                                .font(.system(size: 44, weight: .light, design: .rounded))
                                .monospacedDigit()
                                .foregroundColor(theme.primaryText)

                            Text(isRunning ? "正在计时..." : (elapsedSeconds > 0 ? "已暂停" : "准备就绪"))
                                .font(.caption)
                                .foregroundColor(theme.secondaryText)
                        }
                    }

                    HStack(spacing: 22) {
                        Button {
                            isRunning = false
                            elapsedSeconds = 0
                            startedAt = nil
                            pulseScale = 1.0
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.title3)
                                .foregroundColor(theme.secondaryText)
                                .frame(width: 56, height: 56)
                                .background(theme.surface)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(theme.border, lineWidth: 1))
                        }
                        .disabled(elapsedSeconds == 0 && !isRunning)

                        Button {
                            if isRunning {
                                isRunning = false
                                pulseScale = 1.0
                            } else {
                                if startedAt == nil { startedAt = Date() }
                                isRunning = true
                                pulseScale = 1.12
                            }
                        } label: {
                            Image(systemName: isRunning ? "pause.fill" : "play.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 78, height: 78)
                                .background(theme.accentGradient)
                                .clipShape(Circle())
                                .shadow(color: theme.accent.opacity(0.45), radius: 14, y: 6)
                        }

                        Button {
                            let mins = max(1, Int(round(Double(elapsedSeconds) / 60.0)))
                            let start = startedAt ?? Date()
                            isRunning = false
                            dismiss()
                            onFinish(start, mins)
                        } label: {
                            Image(systemName: "checkmark")
                                .font(.title3.weight(.semibold))
                                .foregroundColor(elapsedSeconds > 0 ? theme.accent : theme.secondaryText.opacity(0.4))
                                .frame(width: 56, height: 56)
                                .background(theme.surface)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(elapsedSeconds > 0 ? theme.accent.opacity(0.45) : theme.border, lineWidth: 1))
                        }
                        .disabled(elapsedSeconds == 0)
                    }

                    if elapsedSeconds > 0 {
                        Button {
                            let mins = max(1, Int(round(Double(elapsedSeconds) / 60.0)))
                            let start = startedAt ?? Date()
                            isRunning = false
                            dismiss()
                            onFinish(start, mins)
                        } label: {
                            Text("结束并记入日历")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 13)
                                .background(theme.accentGradient)
                                .clipShape(Capsule())
                        }
                    }

                    Spacer()
                }
                .padding(24)
            }
            .navigationTitle("亲密计时器")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                        .foregroundColor(theme.secondaryText)
                }
            }
            .onReceive(timer) { _ in
                if isRunning {
                    elapsedSeconds += 1
                }
            }
        }
    }

    private func formattedTime(_ total: Int) -> String {
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}
