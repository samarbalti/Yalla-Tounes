import SwiftUI

struct HomeView: View {

    @StateObject private var viewModel = HomeViewModel()

    // MARK: - Colors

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

    private let gold = Color(
        red: 0.96,
        green: 0.78,
        blue: 0.43
    )

    private let backgroundColor = Color(
        red: 0.965,
        green: 0.957,
        blue: 0.925
    )

    // MARK: - Grid Layout

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    // MARK: - Body

    var body: some View {

        ZStack(alignment: .bottomTrailing) {

            backgroundColor
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 25) {

                    header

                    searchBar

                    categoryFilter

                    destinationsSection

                    footer
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 110)
            }

            // Floating Groq AI Chat Button

            chatButton
                .padding(.trailing, 20)
                .padding(.bottom, 24)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Header

    private var header: some View {

        HStack(alignment: .center) {

            VStack(alignment: .leading, spacing: 6) {

                HStack(spacing: 6) {

                    Image(systemName: "location.fill")
                        .foregroundStyle(turquoise)

                    Text("TUNISIA 🇹🇳")
                        .font(.caption.bold())
                        .tracking(2)
                        .foregroundStyle(turquoise)
                }

                Text("Discover Tunisia")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(darkGreen)

                Text("Find your next beautiful destination.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "sun.max.fill")
                .font(.system(size: 25))
                .foregroundStyle(gold)
                .frame(width: 53, height: 53)
                .background(darkGreen)
                .clipShape(Circle())
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {

        HStack(spacing: 12) {

            Image(systemName: "magnifyingglass")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(turquoise)

            TextField(
                "Search cafés, restaurants, places...",
                text: $viewModel.searchText
            )
            .font(.subheadline)
            .foregroundStyle(darkGreen)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.words)
            .submitLabel(.search)

            if !viewModel.searchText.isEmpty {

                Button {
                    viewModel.searchText = ""
                } label: {

                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 17)
        .frame(height: 56)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {

            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    turquoise.opacity(0.18),
                    lineWidth: 1
                )
        }
        .shadow(
            color: darkGreen.opacity(0.05),
            radius: 10,
            x: 0,
            y: 4
        )
    }

    // MARK: - Category Filter

    private var categoryFilter: some View {

        VStack(alignment: .leading, spacing: 13) {

            HStack {

                Text("Explore by category")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(darkGreen)

                Spacer()

                Text(viewModel.selectedCategory)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(turquoise)
            }

            ScrollView(
                .horizontal,
                showsIndicators: false
            ) {

                HStack(spacing: 10) {

                    ForEach(
                        viewModel.categories,
                        id: \.self
                    ) { category in

                        let isSelected =
                            viewModel.selectedCategory == category

                        Button {

                            withAnimation(.spring(response: 0.3)) {

                                viewModel.selectedCategory = category
                            }

                        } label: {

                            HStack(spacing: 7) {

                                Image(
                                    systemName: categoryIcon(category)
                                )

                                Text(category)
                                    .font(
                                        .system(
                                            size: 12,
                                            weight: .semibold
                                        )
                                    )
                            }
                            .foregroundStyle(
                                isSelected ? .white : darkGreen
                            )
                            .padding(.horizontal, 15)
                            .frame(height: 43)
                            .background(
                                isSelected ? darkGreen : Color.white
                            )
                            .clipShape(Capsule())
                            .overlay {

                                Capsule()
                                    .stroke(
                                        isSelected
                                        ? darkGreen
                                        : turquoise.opacity(0.20),
                                        lineWidth: 1
                                    )
                            }
                            .shadow(
                                color: isSelected
                                ? darkGreen.opacity(0.13)
                                : .clear,
                                radius: 7,
                                x: 0,
                                y: 3
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Category Icons

    private func categoryIcon(_ category: String) -> String {

        switch category {

        case "Cafés":
            return "cup.and.saucer.fill"

        case "Restaurants":
            return "fork.knife"

        case "Hotels":
            return "bed.double.fill"

        case "Beaches":
            return "beach.umbrella.fill"

        case "Culture":
            return "building.columns.fill"

        default:
            return "square.grid.2x2.fill"
        }
    }

    // MARK: - Destinations Section

    private var destinationsSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack {

                VStack(alignment: .leading, spacing: 5) {

                    Text(
                        viewModel.searchText.isEmpty &&
                        viewModel.selectedCategory == "All"
                        ? "Popular destinations"
                        : "Search results"
                    )
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(darkGreen)

                    Text("Places worth discovering")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("\(viewModel.filteredDestinations.count) places")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(turquoise)
            }

            if viewModel.filteredDestinations.isEmpty {

                emptyState

            } else {

                LazyVGrid(
                    columns: columns,
                    spacing: 16
                ) {

                    ForEach(
                        viewModel.filteredDestinations
                    ) { destination in

                        // Each card opens its detail page

                        NavigationLink {

                            DestinationDetailView(
                                destination: destination
                            )

                        } label: {

                            destinationCard(destination)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Destination Card

    private func destinationCard(
        _ destination: Destination
    ) -> some View {

        VStack(alignment: .leading, spacing: 0) {

            // Destination Image

            ZStack(alignment: .topLeading) {

                AsyncImage(
                    url: URL(string: destination.imageURL)
                ) { phase in

                    switch phase {

                    case .success(let image):

                        image
                            .resizable()
                            .scaledToFill()

                    case .empty:

                        ZStack {

                            Color.gray.opacity(0.12)

                            ProgressView()
                                .tint(turquoise)
                        }

                    case .failure:

                        ZStack {

                            LinearGradient(
                                colors: [
                                    darkGreen,
                                    turquoise
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )

                            Image(systemName: "photo")
                                .font(.system(size: 30))
                                .foregroundStyle(.white)
                        }

                    @unknown default:

                        Color.gray.opacity(0.12)
                    }
                }
                .frame(height: 145)
                .frame(maxWidth: .infinity)
                .clipped()

                // Category Badge

                Text(destination.category.uppercased())
                    .font(.system(size: 9, weight: .bold))
                    .tracking(0.7)
                    .foregroundStyle(darkGreen)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 7)
                    .background(gold)
                    .clipShape(Capsule())
                    .padding(9)
            }

            // Destination Information

            VStack(alignment: .leading, spacing: 7) {

                Text(destination.name)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(darkGreen)
                    .lineLimit(1)

                HStack(spacing: 5) {

                    Image(systemName: "mappin.and.ellipse")
                        .foregroundStyle(turquoise)

                    Text(destination.location)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .font(.system(size: 11))

                HStack(spacing: 5) {

                    Text("View details")

                    Image(systemName: "arrow.up.right")
                }
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(turquoise)
                .padding(.top, 3)
            }
            .padding(11)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .background(.white)
        }
        .frame(maxWidth: .infinity)
        .clipShape(
            RoundedRectangle(cornerRadius: 18)
        )
        .overlay {

            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    darkGreen.opacity(0.06),
                    lineWidth: 1
                )
        }
        .shadow(
            color: darkGreen.opacity(0.07),
            radius: 8,
            x: 0,
            y: 4
        )
    }

    // MARK: - Empty Search Result

    private var emptyState: some View {

        VStack(spacing: 14) {

            Image(systemName: "map")
                .font(.system(size: 42))
                .foregroundStyle(turquoise)

            Text("No destination found")
                .font(.headline)
                .foregroundStyle(darkGreen)

            Text(
                "Try another city, café or destination name."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)

            Button {

                withAnimation {
                    viewModel.resetFilters()
                }

            } label: {

                Text("Show all destinations")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(darkGreen)
                    .clipShape(Capsule())
            }
            .padding(.top, 5)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 55)
    }

    // MARK: - Floating Groq AI Chat Button

    private var chatButton: some View {

        NavigationLink {

            AIChatView()

        } label: {

            HStack(spacing: 9) {

                Image(systemName: "sparkles")
                    .font(.system(size: 19, weight: .bold))

                Text("Yalla AI")
                    .font(.caption.bold())
            }
            .foregroundStyle(darkGreen)
            .padding(.horizontal, 19)
            .frame(height: 55)
            .background(
                LinearGradient(
                    colors: [
                        gold,
                        turquoise
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(Capsule())
            .overlay {

                Capsule()
                    .stroke(
                        .white.opacity(0.8),
                        lineWidth: 2
                    )
            }
            .shadow(
                color: darkGreen.opacity(0.25),
                radius: 12,
                x: 0,
                y: 6
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open Groq AI Chat")
    }

    // MARK: - Footer

    private var footer: some View {

        Text("Made with love in Tunisia 🇹🇳")
            .font(.caption)
            .foregroundStyle(darkGreen.opacity(0.55))
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {
        HomeView()
    }
}
