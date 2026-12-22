import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        TabView {
            ShelfHomeView()
                .tabItem {
                    Label(store.t("tab.home"), systemImage: "leaf.fill")
                }

            JournalView()
                .tabItem {
                    Label(store.t("tab.journal"), systemImage: "book.closed.fill")
                }

            SettingsView()
                .tabItem {
                    Label(store.t("tab.settings"), systemImage: "slider.horizontal.3")
                }
        }
        .tint(store.settings.textColor)
        .preferredColorScheme(store.settings.backgroundColor.relativeLuminance > 0.45 ? .light : .dark)
    }
}
