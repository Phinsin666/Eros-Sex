import SwiftUI
import LocalAuthentication

struct PrivacyLockView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.colorScheme) private var colorScheme

    let onUnlock: () -> Void

    @State private var enteredPin = ""
    @State private var errorShake = false
    @State private var authMessage = "请输入 4 位隐私密码"

    private var theme: AphroditeTheme {
        AphroditeTheme(palette: store.settings.accentPalette, colorScheme: colorScheme)
    }

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(theme.accent.opacity(0.16))
                            .frame(width: 72, height: 72)
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 32))
                            .foregroundColor(theme.accent)
                    }

                    Text(store.settings.discreetMode ? "生活手账" : "Aphrodite")
                        .font(.system(size: 24, weight: .bold, design: .serif))
                        .foregroundColor(theme.primaryText)

                    Text(authMessage)
                        .font(.subheadline)
                        .foregroundColor(errorShake ? .red : theme.secondaryText)
                }

                // PIN Dots
                HStack(spacing: 18) {
                    ForEach(0..<4, id: \.self) { index in
                        Circle()
                            .fill(index < enteredPin.count ? theme.accent : theme.surfaceElevated)
                            .frame(width: 14, height: 14)
                            .overlay(Circle().stroke(theme.accent.opacity(0.5), lineWidth: 1))
                    }
                }
                .offset(x: errorShake ? -8 : 0)
                .animation(.default.repeatCount(3, autoreverses: true).speed(4), value: errorShake)

                // Keypad
                VStack(spacing: 14) {
                    ForEach([[1, 2, 3], [4, 5, 6], [7, 8, 9]], id: \.self) { row in
                        HStack(spacing: 22) {
                            ForEach(row, id: \.self) { num in
                                keypadButton("\(num)") {
                                    appendDigit("\(num)")
                                }
                            }
                        }
                    }

                    HStack(spacing: 22) {
                        if store.settings.useBiometrics {
                            Button {
                                authenticateBiometrics()
                            } label: {
                                Image(systemName: "faceid")
                                    .font(.title2)
                                    .foregroundColor(theme.accent)
                                    .frame(width: 72, height: 72)
                            }
                        } else {
                            Color.clear.frame(width: 72, height: 72)
                        }

                        keypadButton("0") {
                            appendDigit("0")
                        }

                        Button {
                            if !enteredPin.isEmpty {
                                enteredPin.removeLast()
                            }
                        } label: {
                            Image(systemName: "delete.left")
                                .font(.title3)
                                .foregroundColor(theme.secondaryText)
                                .frame(width: 72, height: 72)
                        }
                    }
                }

                Spacer()
            }
            .padding(24)
        }
        .onAppear {
            if store.settings.useBiometrics {
                authenticateBiometrics()
            }
        }
    }

    private func keypadButton(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 26, weight: .medium, design: .rounded))
                .foregroundColor(theme.primaryText)
                .frame(width: 72, height: 72)
                .background(theme.surface)
                .clipShape(Circle())
                .overlay(Circle().stroke(theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func appendDigit(_ digit: String) {
        guard enteredPin.count < 4 else { return }
        enteredPin.append(digit)
        if enteredPin.count == 4 {
            if enteredPin == store.settings.passcode {
                onUnlock()
            } else {
                errorShake = true
                authMessage = "密码错误，请重试"
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    enteredPin = ""
                    errorShake = false
                }
            }
        }
    }

    private func authenticateBiometrics() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "解锁 Aphrodite 私密日历") { success, _ in
                DispatchQueue.main.async {
                    if success {
                        onUnlock()
                    }
                }
            }
        }
    }
}
