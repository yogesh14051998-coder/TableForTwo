import SwiftUI

@main
struct TableForTwoApp: App {
    @State private var appState = AppState()

    init() {
        Self.configureChrome()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.hasCompletedOnboarding {
                    RootTabView()
                } else {
                    OnboardingFlowView()
                }
            }
            .environment(appState)
            .preferredColorScheme(.dark)
            .tint(T42.gold)
        }
    }

    private static func configureChrome() {
        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = UIColor(T42.surface)
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab

        let nav = UINavigationBarAppearance()
        nav.configureWithTransparentBackground()
        nav.titleTextAttributes = [.foregroundColor: UIColor(T42.textPrimary)]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor(T42.textPrimary)]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
    }
}
