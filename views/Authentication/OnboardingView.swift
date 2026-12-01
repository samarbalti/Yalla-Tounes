import SwiftUI
import Lottie

// MARK: - Onboarding View

struct OnboardingView: View {

    @State private var showAuthOptions = false

    // MARK: - Load Maps Animation

    private var mapsAnimation: LottieAnimation? {

        // First: Search inside Resources folder
        if let animation = LottieAnimation.named(
            "Maps",
            bundle: .main,
            subdirectory: "Resources"
        ) {
            print("✅ Maps animation found in Resources")
            return animation
        }

        // Second: Search in the main application bundle
        if let animation = LottieAnimation.named(
            "Maps",
            bundle: .main
        ) {
            print("✅ Maps animation found in Main Bundle")
            return animation
        }

        print("❌ Maps.json NOT FOUND")
        return nil
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            GeometryReader { geometry in

                ZStack {

                    // Background
                    Color(
                        red: 0.96,
                        green: 0.95,
                        blue: 0.91
                    )
                    .ignoresSafeArea()

                    // Tunisia Animation
                    if let animation = mapsAnimation {

                        LottieView(animation: animation)
                            .playing(
                                .fromProgress(
                                    0,
                                    toProgress: 1,
                                    loopMode: .loop
                                )
                            )
                            .configure { animationView in
                                animationView.contentMode = .scaleAspectFit
                            }
                            .frame(
                                width: geometry.size.width,
                                height: geometry.size.height
                            )

                    } else {

                        // Fallback if animation is not found
                        VStack(spacing: 18) {

                            Image(
                                systemName: "exclamationmark.triangle.fill"
                            )
                            .font(.system(size: 45))
                            .foregroundStyle(.orange)

                            Text("Animation introuvable")
                                .font(.title3.bold())
                                .foregroundStyle(.primary)

                            Text(
                                "Vérifiez que Maps.json est ajouté au projet Yalla Tounes."
                            )
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 25)

                            Button {
                                showAuthOptions = true
                            } label: {
                                Text("Continuer")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 30)
                                    .padding(.vertical, 13)
                                    .background(darkGreen)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(30)
                    }
                }
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .contentShape(Rectangle())
                .onTapGesture {

                    withAnimation(.easeInOut(duration: 0.35)) {
                        showAuthOptions = true
                    }
                }
            }
            .ignoresSafeArea()

            // Navigation to authentication options
            .navigationDestination(
                isPresented: $showAuthOptions
            ) {
                AuthOptionsView()
            }

            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: - Colors

    private var darkGreen: Color {
        Color(
            red: 0.025,
            green: 0.20,
            blue: 0.19
        )
    }
}

// MARK: - Authentication Options

struct AuthOptionsView: View {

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

    var body: some View {

        VStack(spacing: 22) {

            Spacer()

            // Welcome Icon
            ZStack {

                Circle()
                    .fill(turquoise.opacity(0.12))
                    .frame(width: 115, height: 115)

                Image(systemName: "globe.europe.africa.fill")
                    .font(.system(size: 58))
                    .foregroundStyle(darkGreen)
            }

            // Welcome Text
            VStack(spacing: 10) {

                Text("Bienvenue sur")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                Text("Yalla Tounes 🇹🇳")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(darkGreen)

                Text(
                    "Découvrez les plus beaux endroits de la Tunisie."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 15)
            }

            Spacer()

            // Register Button
            NavigationLink {
                RegisterView()
            } label: {

                HStack(spacing: 12) {

                    Image(
                        systemName: "person.crop.circle.badge.plus"
                    )

                    Text("Créer un compte")
                        .fontWeight(.bold)

                    Spacer()

                    Image(systemName: "arrow.right")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [
                            darkGreen,
                            turquoise
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )
            }
            .buttonStyle(.plain)

            // Login Button
            NavigationLink {
                LoginView()
            } label: {

                HStack(spacing: 12) {

                    Image(systemName: "person.fill")

                    Text("Se connecter")
                        .fontWeight(.bold)

                    Spacer()

                    Image(systemName: "arrow.right")
                }
                .font(.headline)
                .foregroundStyle(darkGreen)
                .padding(.horizontal, 20)
                .frame(height: 56)
                .background(turquoise.opacity(0.13))
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            turquoise.opacity(0.3),
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)

            Spacer()

            // Footer
            Text("Made with love in Tunisia 🇹🇳")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.bottom, 15)
        }
        .padding(25)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            Color(
                red: 0.965,
                green: 0.957,
                blue: 0.925
            )
            .ignoresSafeArea()
        )
        .navigationTitle("Bienvenue")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview

#Preview {
    OnboardingView()
}
