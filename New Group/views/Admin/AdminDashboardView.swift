
import SwiftUI
import FirebaseAuth
import FirebaseFirestore

// MARK: - Admin Section

enum AdminSection: String, Identifiable, Hashable {

    case destinations = "Destinations"
    case users = "Utilisateurs"
    case reviews = "Avis"
    case categories = "Catégories"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .destinations: return "map.fill"
        case .users: return "person.2.fill"
        case .reviews: return "star.bubble.fill"
        case .categories: return "square.grid.2x2.fill"
        }
    }

    var subtitle: String {
        switch self {
        case .destinations: return "Gérer les lieux touristiques"
        case .users: return "Gérer les comptes utilisateurs"
        case .reviews: return "Consulter les avis"
        case .categories: return "Organiser les catégories"
        }
    }

    var color: Color {
        switch self {
        case .destinations:
            return Color(red: 0.12, green: 0.68, blue: 0.62)
        case .users:
            return Color(red: 0.35, green: 0.55, blue: 0.90)
        case .reviews:
            return Color(red: 0.96, green: 0.68, blue: 0.30)
        case .categories:
            return Color(red: 0.62, green: 0.48, blue: 0.85)
        }
    }
}

// MARK: - Admin Dashboard

struct AdminDashboardView: View {

    @State private var selectedSection: AdminSection?

    @State private var showLogoutConfirmation = false
    @State private var logoutError = ""

    // Statistics

    @State private var usersCount = 0
    @State private var destinationsCount = 0
    @State private var reviewsCount = 0
    @State private var categoriesCount = 0

    @State private var isLoadingStatistics = false

    private let db = Firestore.firestore()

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

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {

        NavigationStack {

            ZStack {

                Color(red: 0.96, green: 0.97, blue: 0.96)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {

                    VStack(alignment: .leading, spacing: 25) {

                        headerSection

                        welcomeSection

                        statisticsSection

                        managementSection

                        footerSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 15)
                    .padding(.bottom, 35)
                }
                .refreshable {
                    loadStatistics()
                }
            }

            .toolbar(.hidden, for: .navigationBar)

            // MARK: Navigation

            .navigationDestination(item: $selectedSection) { section in

                switch section {

                case .destinations:
                    AdminDestinationsView()

                case .users:
                    AdminUsersView()

                case .reviews:
                    AdminReviewsView()

                case .categories:
                    AdminCategoriesView()
                }
            }

            // MARK: Logout Confirmation

            .confirmationDialog(
                "Déconnexion",
                isPresented: $showLogoutConfirmation,
                titleVisibility: .visible
            ) {

                Button("Se déconnecter", role: .destructive) {
                    logout()
                }

                Button("Annuler", role: .cancel) { }

            } message: {

                Text(
                    "Voulez-vous vraiment quitter votre session administrateur ?"
                )
            }

            // MARK: Logout Error

            .alert(
                "Erreur de déconnexion",
                isPresented: Binding(
                    get: { !logoutError.isEmpty },
                    set: { if !$0 { logoutError = "" } }
                )
            ) {

                Button("OK", role: .cancel) {
                    logoutError = ""
                }

            } message: {

                Text(logoutError)
            }
        }
        .tint(darkGreen)
        .onAppear {
            loadStatistics()
        }
    }

    // MARK: - Header

    private var headerSection: some View {

        HStack {

            VStack(alignment: .leading, spacing: 5) {

                HStack(spacing: 7) {

                    Image(systemName: "location.north.circle.fill")
                        .foregroundStyle(turquoise)
                        .font(.title2)

                    Text("YALLA TOUNES")
                        .font(.system(size: 19, weight: .black))
                        .tracking(2)
                        .foregroundStyle(darkGreen)
                }

                Text("ADMINISTRATION")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(3)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                showLogoutConfirmation = true
            } label: {

                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.red)
                    .frame(width: 45, height: 45)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(
                        color: .black.opacity(0.06),
                        radius: 8,
                        x: 0,
                        y: 4
                    )
            }
            .accessibilityLabel("Se déconnecter")
        }
        .padding(.vertical, 8)
    }

    // MARK: - Welcome

    private var welcomeSection: some View {

        ZStack(alignment: .bottomTrailing) {

            RoundedRectangle(cornerRadius: 25)
                .fill(
                    LinearGradient(
                        colors: [
                            darkGreen,
                            Color(red: 0.04, green: 0.35, blue: 0.32),
                            turquoise.opacity(0.85)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(.white.opacity(0.08))
                .frame(width: 170, height: 170)
                .offset(x: 45, y: 55)

            Circle()
                .stroke(.white.opacity(0.13), lineWidth: 1)
                .frame(width: 125, height: 125)
                .offset(x: -35, y: -35)

            VStack(alignment: .leading, spacing: 13) {

                HStack(spacing: 7) {

                    Image(systemName: "shield.lefthalf.filled")
                        .foregroundStyle(gold)

                    Text("ESPACE ADMINISTRATEUR")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.5)
                        .foregroundStyle(.white.opacity(0.8))
                }

                Text("Bienvenue,\nAdministrateur")
                    .font(.system(size: 27, weight: .bold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Gérez votre plateforme Yalla Tounes en toute simplicité.")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.8))
                    .lineSpacing(3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(23)

            Image(systemName: "sparkles")
                .font(.system(size: 35))
                .foregroundStyle(gold.opacity(0.9))
                .padding(22)
        }
        .frame(height: 205)
        .clipShape(RoundedRectangle(cornerRadius: 25))
        .shadow(
            color: darkGreen.opacity(0.18),
            radius: 15,
            x: 0,
            y: 8
        )
    }

    // MARK: - Statistics

    private var statisticsSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            HStack {

                VStack(alignment: .leading, spacing: 5) {

                    Text("Vue d'ensemble")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(darkGreen)

                    Text("Statistiques de votre plateforme")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isLoadingStatistics {

                    ProgressView()
                        .tint(turquoise)

                } else {

                    Button {
                        loadStatistics()
                    } label: {

                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(turquoise)
                            .frame(width: 38, height: 38)
                            .background(turquoise.opacity(0.10))
                            .clipShape(Circle())
                    }
                    .accessibilityLabel("Actualiser les statistiques")
                }
            }

            LazyVGrid(columns: columns, spacing: 14) {

                statisticCard(
                    title: "Utilisateurs",
                    value: usersCount,
                    icon: "person.2.fill",
                    color: turquoise
                )

                statisticCard(
                    title: "Destinations",
                    value: destinationsCount,
                    icon: "map.fill",
                    color: .blue
                )

                statisticCard(
                    title: "Avis",
                    value: reviewsCount,
                    icon: "star.fill",
                    color: gold
                )

                statisticCard(
                    title: "Catégories",
                    value: categoriesCount,
                    icon: "square.grid.2x2.fill",
                    color: .purple
                )
            }
        }
    }

    // MARK: - Statistic Card

    private func statisticCard(
        title: String,
        value: Int,
        icon: String,
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 15) {

            HStack {

                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 40, height: 40)
                    .background(color.opacity(0.13))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Spacer()

                Image(systemName: "chart.bar.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary.opacity(0.6))
            }

            Text(value, format: .number)
                .font(.system(size: 27, weight: .bold))
                .foregroundStyle(darkGreen)
                .contentTransition(.numericText())

            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(
            color: .black.opacity(0.04),
            radius: 10,
            x: 0,
            y: 5
        )
        .animation(.spring(response: 0.4), value: value)
    }

    // MARK: - Load Statistics from Firestore

    private func loadStatistics() {

        guard !isLoadingStatistics else { return }

        isLoadingStatistics = true

        let collections = [
            "users",
            "destinations",
            "reviews",
            "categories"
        ]

        let group = DispatchGroup()

        var newUsersCount = 0
        var newDestinationsCount = 0
        var newReviewsCount = 0
        var newCategoriesCount = 0

        var errors: [String] = []

        for collectionName in collections {

            group.enter()

            db.collection(collectionName).getDocuments { snapshot, error in

                defer {
                    group.leave()
                }

                if let error = error {

                    errors.append(
                        "\(collectionName): \(error.localizedDescription)"
                    )

                    return
                }

                let count = snapshot?.documents.count ?? 0

                switch collectionName {

                case "users":
                    newUsersCount = count

                case "destinations":
                    newDestinationsCount = count

                case "reviews":
                    newReviewsCount = count

                case "categories":
                    newCategoriesCount = count

                default:
                    break
                }
            }
        }

        group.notify(queue: .main) {

            withAnimation(.spring(response: 0.45)) {

                usersCount = newUsersCount
                destinationsCount = newDestinationsCount
                reviewsCount = newReviewsCount
                categoriesCount = newCategoriesCount
            }

            isLoadingStatistics = false

            if !errors.isEmpty {
                print("STATISTICS ERRORS:")
                errors.forEach { print($0) }
            }
        }
    }

    // MARK: - Management

    private var managementSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            VStack(alignment: .leading, spacing: 5) {

                Text("Gestion de la plateforme")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(darkGreen)

                Text("Choisissez une section à gérer")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {

                ForEach(
                    [
                        AdminSection.destinations,
                        AdminSection.users,
                        AdminSection.reviews,
                        AdminSection.categories
                    ]
                ) { section in

                    managementCard(section)
                }
            }
        }
    }

    // MARK: - Management Card

    private func managementCard(
        _ section: AdminSection
    ) -> some View {

        Button {

            withAnimation(.spring(response: 0.35)) {
                selectedSection = section
            }

        } label: {

            HStack(spacing: 15) {

                Image(systemName: section.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(section.color)
                    .frame(width: 52, height: 52)
                    .background(section.color.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                VStack(alignment: .leading, spacing: 5) {

                    Text(section.rawValue)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(darkGreen)

                    Text(section.subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .padding(15)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 19))
            .shadow(
                color: .black.opacity(0.035),
                radius: 8,
                x: 0,
                y: 4
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(ManagementButtonStyle())
    }

    // MARK: - Footer

    private var footerSection: some View {

        HStack(spacing: 7) {

            Image(systemName: "heart.fill")
                .foregroundStyle(turquoise)

            Text("Made with care for Tunisia")
                .foregroundStyle(.secondary)

            Text("🇹🇳")
        }
        .font(.caption)
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: - Logout

    private func logout() {

        do {

            try Auth.auth().signOut()

            NotificationCenter.default.post(
                name: Notification.Name("UserDidLogout"),
                object: nil
            )

        } catch {

            logoutError = error.localizedDescription
        }
    }
}

// MARK: - Management Button Animation

struct ManagementButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {

        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(
                .spring(response: 0.25, dampingFraction: 0.7),
                value: configuration.isPressed
            )
    }
}
