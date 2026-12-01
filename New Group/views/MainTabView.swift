
import SwiftUI

struct MainTabView: View {

    @State private var selectedTab = 0
    @StateObject private var favorites = FavoritesViewModel()

    var body: some View {

        NavigationStack {

            VStack(spacing: 0) {

                // Current Page
                Group {
                    switch selectedTab {

                    case 0:
                        HomeView()

                    case 1:
                        MapView()

                    case 2:
                        FavoritesView()

                    case 3:
                        ProfileView()

                    default:
                        HomeView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Fixed Bottom Navigation
                HStack(spacing: 0) {

                    tabButton("house.fill", "Home", 0)

                    tabButton("map.fill", "Map", 1)

                    tabButton("heart.fill", "Favorites", 2)

                    tabButton("person.fill", "Profile", 3)
                }
                .padding(.top, 12)
                .padding(.bottom, 8)
                .background {
                    AppTheme.navy
                        .ignoresSafeArea(edges: .bottom)
                }
            }
            .background(AppTheme.navy.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .environmentObject(favorites)
    }

    // MARK: - Tab Button

    private func tabButton(
        _ icon: String,
        _ title: String,
        _ index: Int
    ) -> some View {

        Button {

            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = index
            }

        } label: {

            VStack(spacing: 6) {

                Image(systemName: icon)
                    .font(.system(size: 21, weight: .semibold))

                Text(title)
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundStyle(
                selectedTab == index
                ? AppTheme.mint
                : AppTheme.secondaryText
            )
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
