
import SwiftUI
import MapKit

struct MapView: View {

    // MARK: - States

    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var selectedDestination: Destination?

    @State private var showPlacesSheet = true
    @State private var sheetDetent: PresentationDetent = .height(235)

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: 34.0,
                longitude: 9.5
            ),
            span: MKCoordinateSpan(
                latitudeDelta: 5.0,
                longitudeDelta: 5.0
            )
        )
    )

    // MARK: - Colors

    private let darkGreen = Color(
        red: 0.025, green: 0.20, blue: 0.19
    )

    private let turquoise = Color(
        red: 0.12, green: 0.68, blue: 0.62
    )

    private let gold = Color(
        red: 0.96, green: 0.78, blue: 0.43
    )

    // MARK: - Data

    private let destinations = Destination.samples

    // MARK: - Categories

    private var categories: [String] {
        ["All"] + Array(
            Set(destinations.map { $0.category })
        ).sorted()
    }

    // MARK: - Filtered Destinations

    private var filteredDestinations: [Destination] {

        destinations.filter { destination in

            let query = searchText.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            let matchesSearch = query.isEmpty ||
                destination.name.localizedCaseInsensitiveContains(query) ||
                destination.location.localizedCaseInsensitiveContains(query) ||
                destination.category.localizedCaseInsensitiveContains(query)

            let matchesCategory =
                selectedCategory == "All" ||
                destination.category == selectedCategory

            return matchesSearch && matchesCategory
        }
    }

    // MARK: - Body

    var body: some View {

        ZStack {

            mapBackground

            mapContent

            VStack(spacing: 14) {

                header

                searchBar

                categoryFilter

                Spacer()

                mapActions
            }
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .ignoresSafeArea(edges: .bottom)
        .toolbar(.hidden, for: .navigationBar)

        // MARK: Bottom Sheet

        .sheet(isPresented: $showPlacesSheet) {

            NavigationStack {

                placesSheet
                    .toolbar(.hidden, for: .navigationBar)
            }
            .presentationDetents(
                [.height(235), .medium, .large],
                selection: $sheetDetent
            )
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(30)
            .presentationBackground(.regularMaterial)
        }

        .onChange(of: selectedCategory) {
            selectedDestination = nil
        }
    }

    // MARK: - Map Background

    private var mapBackground: some View {

        darkGreen
            .ignoresSafeArea()
    }

    // MARK: - Map

    private var mapContent: some View {

        Map(position: $cameraPosition) {

            ForEach(filteredDestinations) { destination in

                Annotation(
                    destination.name,
                    coordinate: destination.coordinate,
                    anchor: .bottom
                ) {

                    Button {

                        withAnimation(.spring(response: 0.35)) {

                            selectedDestination = destination
                            showPlacesSheet = true
                            sheetDetent = .height(235)

                            cameraPosition = .region(
                                MKCoordinateRegion(
                                    center: destination.coordinate,
                                    span: MKCoordinateSpan(
                                        latitudeDelta: 0.7,
                                        longitudeDelta: 0.7
                                    )
                                )
                            )
                        }

                    } label: {

                        destinationPin(destination)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .mapStyle(
            .standard(
                elevation: .realistic,
                pointsOfInterest: .excludingAll
            )
        )
        .mapControls {
            MapCompass()
            MapScaleView()
            MapUserLocationButton()
        }
        .ignoresSafeArea()
    }

    // MARK: - Header

    private var header: some View {

        HStack {

            VStack(alignment: .leading, spacing: 5) {

                HStack(spacing: 6) {

                    Image(systemName: "location.fill")
                        .foregroundStyle(turquoise)

                    Text("YALLA TOUNES")
                        .tracking(2)
                        .foregroundStyle(turquoise)
                }
                .font(.system(size: 10, weight: .bold))

                Text("Explore Tunisia")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundStyle(darkGreen)

                Text("Find your next adventure")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {

                withAnimation {

                    selectedDestination = nil
                    selectedCategory = "All"
                    searchText = ""

                    cameraPosition = .region(
                        MKCoordinateRegion(
                            center: CLLocationCoordinate2D(
                                latitude: 34.0,
                                longitude: 9.5
                            ),
                            span: MKCoordinateSpan(
                                latitudeDelta: 5.0,
                                longitudeDelta: 5.0
                            )
                        )
                    )
                }

            } label: {

                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(darkGreen)
                    .frame(width: 43, height: 43)
                    .background(.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.08), radius: 8, y: 3)
            }
        }
        .padding(16)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 23))
        .padding(.horizontal, 16)
    }

    // MARK: - Search

    private var searchBar: some View {

        HStack(spacing: 12) {

            Image(systemName: "magnifyingglass")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(turquoise)

            TextField(
                "Where do you want to go?",
                text: $searchText
            )
            .font(.subheadline)
            .tint(darkGreen)

            if !searchText.isEmpty {

                Button {

                    searchText = ""
                    selectedDestination = nil

                } label: {

                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 17)
        .frame(height: 53)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 17))
        .shadow(color: .black.opacity(0.10), radius: 10, y: 4)
        .padding(.horizontal, 16)
    }

    // MARK: - Category Filter

    private var categoryFilter: some View {

        ScrollView(.horizontal, showsIndicators: false) {

            HStack(spacing: 9) {

                ForEach(categories, id: \.self) { category in

                    Button {

                        withAnimation(.spring(response: 0.3)) {
                            selectedCategory = category
                        }

                    } label: {

                        HStack(spacing: 7) {

                            Image(systemName: categoryIcon(category))

                            Text(category)
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(darkGreen)
                        .padding(.horizontal, 15)
                        .frame(height: 39)
                        .background(
                            selectedCategory == category
                            ? gold
                            : Color.white.opacity(0.95)
                        )
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Custom Destination Pin

    private func destinationPin(
        _ destination: Destination
    ) -> some View {

        VStack(spacing: 0) {

            ZStack {

                Circle()
                    .fill(
                        selectedDestination?.id == destination.id
                        ? gold
                        : darkGreen
                    )
                    .frame(
                        width: selectedDestination?.id == destination.id ? 53 : 43,
                        height: selectedDestination?.id == destination.id ? 53 : 43
                    )

                Image(systemName: categoryIcon(destination.category))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
            }
            .overlay {
                Circle()
                    .stroke(.white, lineWidth: 3)
            }
            .shadow(color: darkGreen.opacity(0.3), radius: 7, y: 4)

            Image(systemName: "triangle.fill")
                .font(.system(size: 10))
                .foregroundStyle(
                    selectedDestination?.id == destination.id
                    ? gold
                    : darkGreen
                )
                .rotationEffect(.degrees(180))
                .offset(y: -3)
        }
        .scaleEffect(
            selectedDestination?.id == destination.id ? 1.12 : 1
        )
        .animation(.spring(response: 0.3), value: selectedDestination?.id)
    }

    // MARK: - Map Actions

    private var mapActions: some View {

        HStack {

            Spacer()

            Button {

                showPlacesSheet = true
                sheetDetent = .medium

            } label: {

                HStack(spacing: 9) {

                    Image(systemName: "square.grid.2x2.fill")

                    Text("Explore places")

                    Image(systemName: "chevron.up")
                        .font(.caption.bold())
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(darkGreen)
                .padding(.horizontal, 19)
                .frame(height: 49)
                .background(gold)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
            }
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Places Bottom Sheet

    private var placesSheet: some View {

        VStack(alignment: .leading, spacing: 17) {

            HStack {

                VStack(alignment: .leading, spacing: 5) {

                    Text(
                        selectedDestination == nil
                        ? "Discover places"
                        : "Selected destination"
                    )
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(darkGreen)

                    Text(
                        "\(filteredDestinations.count) destinations to explore"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Spacer()

                Button {

                    selectedDestination = nil

                } label: {

                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(turquoise)
                        .frame(width: 42, height: 42)
                        .background(turquoise.opacity(0.12))
                        .clipShape(Circle())
                }
            }

            if let destination = selectedDestination {

                selectedPlaceCard(destination)

            } else {

                placesList
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 15)
    }

    // MARK: - Places List

    private var placesList: some View {

        Group {

            if filteredDestinations.isEmpty {

                VStack(spacing: 9) {

                    Image(systemName: "mappin.slash")
                        .font(.system(size: 27))
                        .foregroundStyle(turquoise)

                    Text("No destinations found")
                        .font(.headline)
                        .foregroundStyle(darkGreen)

                    Text("Try another search or category.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)

            } else {

                ScrollView(.horizontal, showsIndicators: false) {

                    HStack(spacing: 14) {

                        ForEach(filteredDestinations) { destination in

                            Button {

                                withAnimation(.spring()) {

                                    selectedDestination = destination
                                    sheetDetent = .height(235)

                                    cameraPosition = .region(
                                        MKCoordinateRegion(
                                            center: destination.coordinate,
                                            span: MKCoordinateSpan(
                                                latitudeDelta: 0.7,
                                                longitudeDelta: 0.7
                                            )
                                        )
                                    )
                                }

                            } label: {

                                placeCard(destination)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 5)
                }
            }
        }
    }

    // MARK: - Place Card

    private func placeCard(
        _ destination: Destination
    ) -> some View {

        VStack(alignment: .leading, spacing: 7) {

            AsyncImage(
                url: URL(string: destination.imageURL)
            ) { phase in

                if let image = phase.image {

                    image
                        .resizable()
                        .scaledToFill()

                } else {

                    ZStack {

                        LinearGradient(
                            colors: [darkGreen, turquoise],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                        Image(systemName: "photo")
                            .foregroundStyle(.white)
                    }
                }
            }
            .frame(width: 155, height: 95)
            .clipShape(RoundedRectangle(cornerRadius: 13))

            Text(destination.name)
                .font(.subheadline.bold())
                .foregroundStyle(darkGreen)
                .lineLimit(1)

            Label(
                destination.location,
                systemImage: "mappin.circle.fill"
            )
            .font(.system(size: 10))
            .foregroundStyle(.secondary)
            .lineLimit(1)
        }
        .frame(width: 155, alignment: .leading)
    }

    // MARK: - Selected Place Card

    private func selectedPlaceCard(
        _ destination: Destination
    ) -> some View {

        HStack(spacing: 13) {

            AsyncImage(
                url: URL(string: destination.imageURL)
            ) { phase in

                if let image = phase.image {

                    image
                        .resizable()
                        .scaledToFill()

                } else {

                    LinearGradient(
                        colors: [darkGreen, turquoise],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            }
            .frame(width: 95, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 15))

            VStack(alignment: .leading, spacing: 7) {

                Text(destination.category.uppercased())
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(turquoise)

                Text(destination.name)
                    .font(.headline)
                    .foregroundStyle(darkGreen)
                    .lineLimit(1)

                Text(destination.location)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                NavigationLink {

                    DestinationDetailView(
                        destination: destination
                    )

                } label: {

                    HStack(spacing: 6) {

                        Text("View details")

                        Image(systemName: "arrow.right")
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .background(darkGreen)
                    .clipShape(Capsule())
                }
            }

            Spacer(minLength: 0)

            Button {

                selectedDestination = nil

            } label: {

                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
                    .font(.title3)
            }
        }
        .padding(11)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 19))
    }

    // MARK: - Category Icons

    private func categoryIcon(_ category: String) -> String {

        switch category {

        case "Culture":
            return "building.columns.fill"

        case "Adventure":
            return "figure.hiking"

        case "Beach":
            return "beach.umbrella.fill"

        case "Relax":
            return "leaf.fill"

        case "History":
            return "building.columns"

        case "All":
            return "square.grid.2x2.fill"

        default:
            return "mappin.and.ellipse"
        }
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {
        MapView()
    }
}
