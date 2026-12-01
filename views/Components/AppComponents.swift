
import SwiftUI

// MARK: - APP THEME

enum AppTheme {

    static let navy = Color(
        red: 0.025,
        green: 0.075,
        blue: 0.13
    )

    static let mint = Color(
        red: 0.35,
        green: 0.94,
        blue: 0.78
    )

    static let turquoise = Color(
        red: 0.12,
        green: 0.68,
        blue: 0.62
    )

    static let gold = Color(
        red: 0.96,
        green: 0.78,
        blue: 0.43
    )

    static let secondaryText = Color.white.opacity(0.72)
}


// MARK: - IMAGE BACKGROUND

struct PhotoBackground: View {

    var imageName: String

    var body: some View {

        GeometryReader { geometry in

            ZStack {

                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )
                    .clipped()

                LinearGradient(
                    stops: [
                        .init(
                            color: AppTheme.navy.opacity(0.35),
                            location: 0
                        ),
                        .init(
                            color: AppTheme.navy.opacity(0.60),
                            location: 0.45
                        ),
                        .init(
                            color: AppTheme.navy,
                            location: 1
                        )
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .clipped()
        }
        .ignoresSafeArea()
    }
}


// MARK: - BRAND LOGO

struct BrandLogo: View {

    var body: some View {

        HStack(spacing: 10) {

            Image(systemName: "location.north.circle.fill")
                .font(.system(size: 38))
                .foregroundStyle(AppTheme.mint)

            VStack(alignment: .leading, spacing: 3) {

                Text("Yalla Tounes")
                    .font(.title2.bold())
                    .foregroundStyle(.white)

                Text("L'âme de la Tunisie")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
    }
}


// MARK: - PRIMARY ACTION BUTTON

struct PrimaryActionButton: View {

    let title: String
    var isLoading = false
    var action: () -> Void

    var body: some View {

        Button(action: action) {

            HStack(spacing: 10) {

                if isLoading {

                    ProgressView()
                        .tint(AppTheme.navy)

                } else {

                    Text(title)
                        .font(.headline.bold())

                    Image(systemName: "arrow.right")
                }
            }
            .foregroundStyle(AppTheme.navy)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [
                        AppTheme.mint,
                        AppTheme.turquoise
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 17)
            )
        }
        .buttonStyle(AnimatedButtonStyle())
        .disabled(isLoading)
    }
}


// MARK: - ANIMATED BUTTON STYLE

struct AnimatedButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {

        configuration.label
            .scaleEffect(
                configuration.isPressed ? 0.96 : 1
            )
            .opacity(
                configuration.isPressed ? 0.85 : 1
            )
            .animation(
                .spring(response: 0.25),
                value: configuration.isPressed
            )
    }
}


// MARK: - TEXT INPUT

struct AppTextField: View {

    let title: String
    let placeholder: String
    let icon: String

    @Binding var text: String

    var isEmail = false

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)

            HStack(spacing: 12) {

                Image(systemName: icon)
                    .foregroundStyle(AppTheme.mint)

                TextField(placeholder, text: $text)
                    .textInputAutocapitalization(
                        isEmail ? .never : .words
                    )
                    .autocorrectionDisabled()
                    .keyboardType(
                        isEmail ? .emailAddress : .default
                    )
                    .foregroundStyle(.white)
                    .tint(AppTheme.mint)
            }
            .padding(16)
            .background(.white.opacity(0.09))
            .clipShape(
                RoundedRectangle(cornerRadius: 15)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 15)
                    .stroke(
                        .white.opacity(0.15),
                        lineWidth: 1
                    )
            }
        }
    }
}


// MARK: - PASSWORD INPUT

struct AppPasswordField: View {

    let title: String

    @Binding var password: String
    @Binding var showPassword: Bool

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)

            HStack(spacing: 12) {

                Image(systemName: "lock.fill")
                    .foregroundStyle(AppTheme.mint)

                Group {

                    if showPassword {

                        TextField(
                            "6 caractères minimum",
                            text: $password
                        )

                    } else {

                        SecureField(
                            "6 caractères minimum",
                            text: $password
                        )
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(.white)

                Button {

                    withAnimation(.spring(response: 0.3)) {
                        showPassword.toggle()
                    }

                } label: {

                    Image(
                        systemName: showPassword
                            ? "eye.slash.fill"
                            : "eye.fill"
                    )
                    .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .padding(16)
            .background(.white.opacity(0.09))
            .clipShape(
                RoundedRectangle(cornerRadius: 15)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 15)
                    .stroke(
                        .white.opacity(0.15),
                        lineWidth: 1
                    )
            }
        }
    }
}


// MARK: - DESTINATION CARD

struct DestinationCard: View {

    let destination: Destination
    let isFavorite: Bool
    let toggleFavorite: () -> Void

    private var rating: Double {
        destination.averageRating ?? 0.0
    }

    var body: some View {

        ZStack(alignment: .bottomLeading) {

            // Destination image

            GeometryReader { geometry in

                AsyncImage(
                    url: URL(string: destination.imageURL)
                ) { phase in

                    switch phase {

                    case .success(let image):

                        image
                            .resizable()
                            .scaledToFill()

                    case .failure:

                        Rectangle()
                            .fill(AppTheme.navy)
                            .overlay {

                                Image(systemName: "photo")
                                    .font(.largeTitle)
                                    .foregroundStyle(
                                        AppTheme.secondaryText
                                    )
                            }

                    case .empty:

                        Rectangle()
                            .fill(AppTheme.navy)
                            .overlay {

                                ProgressView()
                                    .tint(AppTheme.mint)
                            }

                    @unknown default:

                        Rectangle()
                            .fill(AppTheme.navy)
                    }
                }
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .clipped()
            }

            // Gradient overlay

            LinearGradient(
                colors: [
                    .clear,
                    .black.opacity(0.85)
                ],
                startPoint: .center,
                endPoint: .bottom
            )

            // Destination information

            VStack(alignment: .leading, spacing: 9) {

                HStack {

                    Label(
                        destination.category,
                        systemImage: "sparkles"
                    )
                    .font(.caption.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())

                    Spacer()

                    // Favorite button

                    Button(action: toggleFavorite) {

                        Image(
                            systemName: isFavorite
                                ? "heart.fill"
                                : "heart"
                        )
                        .font(.title3.bold())
                        .foregroundStyle(
                            isFavorite
                                ? AppTheme.gold
                                : .white
                        )
                        .frame(width: 43, height: 43)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .symbolEffect(
                        .bounce,
                        value: isFavorite
                    )
                }

                Spacer()

                // Name

                Text(destination.name)
                    .font(.title2.bold())
                    .foregroundStyle(.white)

                // Location

                Label(
                    destination.location,
                    systemImage: "mappin.and.ellipse"
                )
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))

                // Description

                Text(destination.description)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                    .lineLimit(2)

                // Rating

                if rating > 0 {

                    Label(
                        String(format: "%.1f", rating),
                        systemImage: "star.fill"
                    )
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.gold)
                }
            }
            .padding(18)
        }
        .frame(height: 280)
        .clipShape(
            RoundedRectangle(cornerRadius: 25)
        )
        .overlay {

            RoundedRectangle(cornerRadius: 25)
                .stroke(
                    .white.opacity(0.16),
                    lineWidth: 1
                )
        }
        .shadow(
            color: .black.opacity(0.2),
            radius: 15,
            y: 8
        )
    }
}
