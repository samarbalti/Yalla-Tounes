import SwiftUI

struct RegisterView: View {

    @StateObject private var viewModel = RegisterViewModel()

    @State private var isVisible = false
    @State private var animateCard = false
    @State private var showPassword = false
    @State private var showConfirmPassword = false

    var body: some View {

        GeometryReader { geometry in

            ZStack {

                // MARK: - Background Image

                Image("RegisterBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )
                    .clipped()
                    .ignoresSafeArea()

                // Dark Overlay

                Color.black.opacity(0.12)
                    .ignoresSafeArea()

                // MARK: - Registration Content

                ScrollView(showsIndicators: false) {

                    VStack {

                        Spacer(minLength: 0)

                        registerCard
                            .frame(maxWidth: 350)
                            .padding(.horizontal, 8)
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

        // MARK: - Entry Animations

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

        // MARK: - Error Alert

        .alert(
            "Registration",
            isPresented: Binding(
                get: {
                    !viewModel.errorMessage.isEmpty
                },
                set: { isPresented in
                    if !isPresented {
                        viewModel.errorMessage = ""
                    }
                }
            )
        ) {

            Button("OK", role: .cancel) {
                viewModel.errorMessage = ""
            }

        } message: {

            Text(viewModel.errorMessage)
        }
    }

    // MARK: - Register Card

    private var registerCard: some View {

        VStack(spacing: 13) {

            // Icon

            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 35, weight: .medium))
                .foregroundStyle(
                    Color(
                        red: 0.02,
                        green: 0.42,
                        blue: 0.39
                    )
                )

            // Title

            Text("Create Account")
                .font(.system(size: 25, weight: .bold))
                .foregroundStyle(
                    Color(
                        red: 0.02,
                        green: 0.20,
                        blue: 0.19
                    )
                )

            Text("Join us and discover Tunisia")
                .font(.system(size: 12))
                .foregroundStyle(.gray)

            // MARK: - Input Fields

            VStack(spacing: 10) {

                inputField(
                    title: "First Name",
                    icon: "person",
                    text: $viewModel.firstName
                )

                inputField(
                    title: "Last Name",
                    icon: "person",
                    text: $viewModel.lastName
                )

                inputField(
                    title: "Email Address",
                    icon: "envelope",
                    text: $viewModel.email,
                    isEmail: true
                )

                passwordField(
                    title: "Password",
                    text: $viewModel.password,
                    isVisible: $showPassword
                )

                passwordField(
                    title: "Confirm Password",
                    text: $viewModel.confirmPassword,
                    isVisible: $showConfirmPassword
                )
            }

            // MARK: - Create Account Button

            Button {

                viewModel.register()

            } label: {

                HStack(spacing: 10) {

                    if viewModel.isLoading {

                        ProgressView()
                            .tint(.white)

                        Text("Creating account...")

                    } else {

                        Text("Create Account")

                        Image(systemName: "arrow.right")
                    }
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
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
                .clipShape(
                    RoundedRectangle(cornerRadius: 13)
                )
            }
            .disabled(viewModel.isLoading)
            .opacity(viewModel.isLoading ? 0.7 : 1)

            // MARK: - Login Navigation

            HStack(spacing: 4) {

                Text("Already have an account?")
                    .foregroundStyle(.gray)

                NavigationLink {
                    LoginView()
                } label: {

                    Text("Login")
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
        .padding(19)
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

    // MARK: - Normal Input Field

    private func inputField(
        title: String,
        icon: String,
        text: Binding<String>,
        isEmail: Bool = false
    ) -> some View {

        HStack(spacing: 10) {

            Image(systemName: icon)
                .foregroundStyle(
                    Color(
                        red: 0.02,
                        green: 0.42,
                        blue: 0.39
                    )
                )
                .frame(width: 18)

            TextField(title, text: text)
                .font(.system(size: 13))
                .foregroundStyle(.black)
                .textInputAutocapitalization(
                    isEmail ? .never : .words
                )
                .keyboardType(
                    isEmail ? .emailAddress : .default
                )
                .autocorrectionDisabled(isEmail)
        }
        .padding(.horizontal, 12)
        .frame(height: 43)
        .background(Color.gray.opacity(0.09))
        .clipShape(
            RoundedRectangle(cornerRadius: 11)
        )
        .overlay {

            RoundedRectangle(cornerRadius: 11)
                .stroke(
                    Color.gray.opacity(0.15),
                    lineWidth: 1
                )
        }
    }

    // MARK: - Password Field

    private func passwordField(
        title: String,
        text: Binding<String>,
        isVisible: Binding<Bool>
    ) -> some View {

        HStack(spacing: 10) {

            Image(systemName: "lock")
                .foregroundStyle(
                    Color(
                        red: 0.02,
                        green: 0.42,
                        blue: 0.39
                    )
                )
                .frame(width: 18)

            Group {

                if isVisible.wrappedValue {

                    TextField(title, text: text)

                } else {

                    SecureField(title, text: text)
                }
            }
            .font(.system(size: 13))
            .foregroundStyle(.black)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

            Button {

                isVisible.wrappedValue.toggle()

            } label: {

                Image(
                    systemName: isVisible.wrappedValue
                    ? "eye.slash"
                    : "eye"
                )
                .foregroundStyle(.gray)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .frame(height: 43)
        .background(Color.gray.opacity(0.09))
        .clipShape(
            RoundedRectangle(cornerRadius: 11)
        )
        .overlay {

            RoundedRectangle(cornerRadius: 11)
                .stroke(
                    Color.gray.opacity(0.15),
                    lineWidth: 1
                )
        }
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {
        RegisterView()
    }
}
