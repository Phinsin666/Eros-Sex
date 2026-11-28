import SwiftUI

@main
struct AphroditeApp: App {
    @StateObject private var store = DataStore()
    @Environment(\.scenePhase) private var scenePhase

    @State private var isUnlocked = false
    @State private var isObscured = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environmentObject(store)
                    .preferredColorScheme(store.settings.themeStyle.colorScheme)
                    .blur(radius: isObscured ? 22 : 0)

                if store.settings.passcodeEnabled && !store.settings.passcode.isEmpty && !isUnlocked {
                    PrivacyLockView {
                        withAnimation(.easeOut(duration: 0.25)) {
                            isUnlocked = true
                        }
                    }
                    .environmentObject(store)
                    .preferredColorScheme(store.settings.themeStyle.colorScheme)
                    .transition(.opacity)
                }

                if isObscured {
                    Color.black.opacity(0.35)
                        .ignoresSafeArea()
                        .overlay(
                            Image(systemName: "lock.fill")
                                .font(.largeTitle)
                                .foregroundColor(.white.opacity(0.75))
                        )
                }
            }
            .onChange(of: scenePhase) { phase in
                switch phase {
                case .active:
                    withAnimation(.easeOut(duration: 0.15)) {
                        isObscured = false
                    }
                case .inactive:
                    if store.settings.blurOnBackground {
                        isObscured = true
                    }
                case .background:
                    if store.settings.blurOnBackground {
                        isObscured = true
                    }
                    if store.settings.passcodeEnabled && !store.settings.passcode.isEmpty {
                        isUnlocked = false
                    }
                @unknown default:
                    break
                }
            }
        }
    }
}
