
import SwiftUI

struct FavoritesView: View {

    @EnvironmentObject private var favorites: FavoritesViewModel

    private let darkGreen = Color(
        red: 0.025,
        green: 0.20,
        blue: 0.19
    )

    private let turquoise = Color(
        red: 0.12,
        green: 0.68,
        blue: 0.62
    )

    var body: some View {

        ZStack {

            Color(
                red: 0.965,
                green: 0.957,
                blue: 0.925
            )
            .ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 22) {

                    Text("My Favorites")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(darkGreen)
                        .padding(.top, 25)

                    Text("Your favorite places in Tunisia.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if favorites.favoritePlaces.isEmpty {

                        emptyFavorites

                    } else {

                        LazyVStack(spacing: 18) {

                            ForEach(favorites.favoritePlaces) { destination in

                                NavigationLink {
                                    DestinationDetailView(
                                        destination: destination
                                    )
                                } label: {
                                    favoriteCard(destination)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Empty Favorites

    private var emptyFavorites: some View {

        VStack(spacing: 15) {

            Image(systemName: "heart.circle.fill")
                .font(.system(size: 65))
                .foregroundStyle(turquoise)
                .symbolEffect(.pulse)

            Text("Your collection is empty")
                .font(.title3.bold())
                .foregroundStyle(darkGreen)

            Text("Add destinations to your favorites from Home.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 90)
    }

    // MARK: - Favorite Card

    private func favoriteCard(
        _ destination: Destination
    ) -> some View {

        VStack(alignment: .leading, spacing: 0) {

            AsyncImage(
                url: URL(string: destination.imageURL)
            ) { phase in

                if let image = phase.image {

                    image
                        .resizable()
                        .scaledToFill()

                } else {

                    ZStack {
                        Color.gray.opacity(0.15)

                        Image(systemName: "photo")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 190)
            .frame(maxWidth: .infinity)
            .clipped()

            HStack {

                VStack(alignment: .leading, spacing: 7) {

                    Text(destination.name)
                        .font(.headline)
                        .foregroundStyle(darkGreen)

                    Label(
                        destination.location,
                        systemImage: "mappin.and.ellipse"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    Text(destination.category)
                        .font(.caption.bold())
                        .foregroundStyle(turquoise)
                }

                Spacer()

                Button {

                    withAnimation {
                        favorites.toggle(destination)
                    }

                } label: {

                    Image(systemName: "heart.fill")
                        .font(.system(size: 21))
                        .foregroundStyle(.red)
                        .padding(12)
                        .background(Color.red.opacity(0.08))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(16)
            .background(.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: darkGreen.opacity(0.08), radius: 10, y: 4)
    }
}
