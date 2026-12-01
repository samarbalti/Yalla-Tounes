import SwiftUI

struct LoginView: View {

    @StateObject private var viewModel = LoginViewModel()

    @State private var isVisible = false
    @State private var animateCard = false
    @State private var showPassword = false

    var body: some View {

        GeometryReader { geometry in

            ZStack {

                // Background

                Image("RegisterBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )
                    .clipped()
                    .ignoresSafeArea()

                Color.black.opacity(0.12)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {

                    VStack {

                        Spacer(minLength: 0)

                        loginCard
                            .frame(maxWidth: 350)
                            .padding(.horizontal, 2)
                            .opacity(isVisible ? 1 : 0)
                            .scaleEffect(isVisible ? 1 : 0.94)
                            .offset(y: animateCard ? -3 : 3)

                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: geometry.size.height)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .toolbar(.hidden, for: .navigationBar)

        // Entry Animation

        .onAppear {

            withAnimation(.easeOut(duration: 0.7)) {
                isVisible = true
            }

            withAnimation(
                .easeInOut(duration: 2)
                    .repeatForever(autoreverses: true)
            ) {
                animateCard = true
            }
        }

        // Error Alert

        .alert(
            "Yalla Tounes",
            isPresented: $viewModel.showAlert
        ) {

            Button("OK", role: .cancel) { }

        } message: {

            Text(viewModel.alertMessage)
        }
    }

    // MARK: - Login Card

    private var loginCard: some View {

        VStack(spacing: 15) {

            // Icon

            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 39))
                .foregroundStyle(
                    Color(
                        red: 0.02,
                        green: 0.42,
                        blue: 0.39
                    )
                )

            // Title

            Text("Welcome Back")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(
                    Color(
                        red: 0.02,
                        green: 0.20,
                        blue: 0.19
                    )
                )

            Text("Sign in to continue your journey")
                .font(.system(size: 12))
                .foregroundStyle(.gray)

            // MARK: - Email Field

            HStack(spacing: 10) {

                Image(systemName: "envelope")
                    .foregroundStyle(
                        Color(
                            red: 0.02,
                            green: 0.42,
                            blue: 0.39
                        )
                    )

                TextField(
                    "Email Address",
                    text: $viewModel.email
                )
                .font(.system(size: 13))
                .foregroundStyle(.black)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
            }
            .padding(.horizontal, 13)
            .frame(height: 46)
            .background(Color.gray.opacity(0.09))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // MARK: - Password Field

            HStack(spacing: 10) {

                Image(systemName: "lock")
                    .foregroundStyle(
                        Color(
                            red: 0.02,
                            green: 0.42,
                            blue: 0.39
                        )
                    )

                Group {

                    if showPassword {

                        TextField(
                            "Password",
                            text: $viewModel.password
                        )

                    } else {

                        SecureField(
                            "Password",
                            text: $viewModel.password
                        )
                    }
                }
                .font(.system(size: 13))
                .foregroundStyle(.black)

                Button {

                    showPassword.toggle()

                } label: {

                    Image(
                        systemName: showPassword
                        ? "eye.slash"
                        : "eye"
                    )
                    .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 13)
            .frame(height: 46)
            .background(Color.gray.opacity(0.09))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // MARK: - Forgot Password

            HStack {

                Spacer()

                Button {

                    viewModel.resetPassword()

                } label: {

                    Text("Forgot Password?")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(
                            Color(
                                red: 0.02,
                                green: 0.42,
                                blue: 0.39
                            )
                        )
                }
            }

            // MARK: - Login Button

            Button {

                viewModel.login()

            } label: {

                HStack {

                    if viewModel.isLoading {

                        ProgressView()
                            .tint(.white)

                    } else {

                        Text("Login")

                        Image(systemName: "arrow.right")
                    }
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [
                            Color(
                                red: 0.02,
                                green: 0.42,
                                blue: 0.39
                            ),
                            Color(
                                red: 0.08,
                                green: 0.62,
                                blue: 0.56
                            )
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 13))
            }
            .disabled(viewModel.isLoading)

            // MARK: - OR Divider

            HStack(spacing: 12) {

                Rectangle()
                    .fill(Color.gray.opacity(0.25))
                    .frame(height: 1)

                Text("OR")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.gray)

                Rectangle()
                    .fill(Color.gray.opacity(0.25))
                    .frame(height: 1)
            }
            .padding(.vertical, 2)

            // MARK: - Google Sign-In Button

            Button {

                viewModel.signInWithGoogle()

            } label: {

                HStack(spacing: 12) {

                    Text("G")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(
                            Color(red: 0.25, green: 0.48, blue: 0.85)
                        )

                    Text("Continue with Google")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.75))

                    Spacer()

                    Image(systemName: "arrow.right")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
                .padding(.horizontal, 15)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay {

                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            Color.gray.opacity(0.20),
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isLoading)

            // MARK: - Register Navigation

            HStack(spacing: 4) {

                Text("Don't have an account?")
                    .foregroundStyle(.gray)

                NavigationLink {

                    RegisterView()

                } label: {

                    Text("Register")
                        .fontWeight(.bold)
                        .foregroundStyle(
                            Color(
                                red: 0.02,
                                green: 0.42,
                                blue: 0.39
                            )
                        )
                }
            }
            .font(.system(size: 12))
            .padding(.top, 3)
        }
        .padding(22)
        .background {

            RoundedRectangle(cornerRadius: 25)
                .fill(Color.white.opacity(0.94))
        }
        .overlay {

            RoundedRectangle(cornerRadius: 25)
                .stroke(Color.white, lineWidth: 2)
        }
        .shadow(
            color: .black.opacity(0.20),
            radius: 18,
            x: 0,
            y: 10
        )
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {
        LoginView()
    }
}
