import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ExperienceHubView()
                .tabItem { Label("Experiences", systemImage: "sparkles") }

            MessagesListView()
                .tabItem { Label("Messages", systemImage: "bubble.left.and.bubble.right.fill") }

            BookingsView()
                .tabItem { Label("Bookings", systemImage: "calendar.badge.clock") }

            ProfileView()
                .tabItem { Label("Table for 2+", systemImage: "crown.fill") }
        }
    }
}
