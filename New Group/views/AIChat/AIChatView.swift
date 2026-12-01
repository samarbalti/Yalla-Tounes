import SwiftUI

struct AIChatView: View {

    @StateObject private var viewModel = AIChatViewModel()
    @FocusState private var isInputFocused: Bool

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

    private let suggestions: [String] = [
        "Les beaux endroits en Tunisie 🇹🇳",
        "Un café sympa à Sidi Bou Said ☕",
        "Les meilleures plages 🏖️"
    ]

    var body: some View {

        VStack(spacing: 0) {

            header

            Divider()
                .overlay(Color.white.opacity(0.12))

            messagesSection

            if viewModel.messages.count <= 1 {
                suggestionsSection
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
            }

            inputSection
        }
        .background(darkGreen.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var header: some View {

        HStack(spacing: 12) {

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [turquoise, darkGreen],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)

                Image(systemName: "sparkles")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {

                Text("Yalla AI")
                    .font(.title3.bold())
                    .foregroundStyle(.white)

                HStack(spacing: 5) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 7, height: 7)

                    Text("Ton assistant touristique")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }

            Spacer()

            Button {
                withAnimation(.spring(response: 0.35)) {
                    viewModel.clearConversation()
                }
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(gold)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.08))
                    .clipShape(Circle())
            }
            .accessibilityLabel("Nouvelle conversation")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(darkGreen)
    }

    // MARK: - Messages

    private var messagesSection: some View {

        ScrollViewReader { proxy in

            ScrollView {

                LazyVStack(spacing: 18) {

                    Text("DÉCOUVRE LA TUNISIE AUTREMENT")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(2)
                        .foregroundStyle(gold.opacity(0.9))
                        .padding(.top, 22)

                    ForEach(viewModel.messages) { message in
                        ChatBubbleView(
                            message: message,
                            turquoise: turquoise,
                            gold: gold
                        )
                        .id(message.id)
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .bottom)
                                    .combined(with: .opacity),
                                removal: .opacity
                            )
                        )
                    }

                    if viewModel.isLoading {
                        typingIndicator
                            .id("typingIndicator")
                            .transition(.opacity)
                    }

                    Color.clear
                        .frame(height: 1)
                        .id("bottom")
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: viewModel.messages.count) { _, _ in
                withAnimation(.easeOut(duration: 0.25)) {
                    proxy.scrollTo("bottom", anchor: .bottom)
                }
            }
            .onChange(of: viewModel.isLoading) { _, loading in
                if loading {
                    withAnimation {
                        proxy.scrollTo("typingIndicator", anchor: .bottom)
                    }
                }
            }
        }
    }

    // MARK: - Typing Indicator

    private var typingIndicator: some View {

        HStack(spacing: 10) {

            Image(systemName: "sparkles")
                .foregroundStyle(gold)

            ProgressView()
                .tint(turquoise)

            Text("Yalla AI prépare sa réponse...")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            Spacer()
        }
        .padding(14)
        .background(.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Suggestions

    private var suggestionsSection: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text("ESSAYE DE DEMANDER")
                .font(.system(size: 10, weight: .bold))
                .tracking(1.5)
                .foregroundStyle(.white.opacity(0.55))

            ForEach(suggestions, id: \.self) { suggestion in

                Button {
                    viewModel.inputText = suggestion
                    isInputFocused = true
                } label: {

                    HStack(spacing: 10) {

                        Image(systemName: "sparkle")
                            .foregroundStyle(gold)

                        Text(suggestion)
                            .font(.subheadline)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)

                        Spacer()

                        Image(systemName: "arrow.up.left")
                            .font(.caption)
                            .foregroundStyle(turquoise)
                    }
                    .padding(12)
                    .background(.white.opacity(0.055))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                .white.opacity(0.08),
                                lineWidth: 1
                            )
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Input

    private var inputSection: some View {

        HStack(alignment: .bottom, spacing: 10) {

            TextField(
                "Écris ton message...",
                text: $viewModel.inputText,
                axis: .vertical
            )
            .font(.body)
            .foregroundStyle(.white)
            .lineLimit(1...4)
            .focused($isInputFocused)
            .textInputAutocapitalization(.sentences)
            .autocorrectionDisabled(false)
            .submitLabel(.send)
            .onSubmit {
                Task {
                    await viewModel.sendMessage()
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 12)

            Button {
                Task {
                    await viewModel.sendMessage()
                }
            } label: {

                Image(
                    systemName: viewModel.isLoading
                    ? "hourglass"
                    : "arrow.up"
                )
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(darkGreen)
                .frame(width: 46, height: 46)
                .background(
                    LinearGradient(
                        colors: [gold, turquoise],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
            }
            .disabled(
                viewModel.inputText
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .isEmpty || viewModel.isLoading
            )
            .opacity(
                viewModel.inputText
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .isEmpty || viewModel.isLoading
                    ? 0.5 : 1
            )
            .padding(.trailing, 7)
            .padding(.bottom, 5)
        }
        .background(.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 25))
        .overlay {
            RoundedRectangle(cornerRadius: 25)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(darkGreen)
    }
}

// MARK: - Chat Bubble

private struct ChatBubbleView: View {

    let message: ChatMessage
    let turquoise: Color
    let gold: Color

    var body: some View {

        HStack(alignment: .top, spacing: 9) {

            if message.isFromUser {
                Spacer(minLength: 35)
            } else {
                Image(systemName: "sparkles")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(gold)
                    .frame(width: 32, height: 32)
                    .background(turquoise.opacity(0.16))
                    .clipShape(Circle())
            }

            VStack(alignment: .leading, spacing: 7) {

                Text(message.isFromUser ? "Toi" : "Yalla AI")
                    .font(.caption2.bold())
                    .foregroundStyle(
                        message.isFromUser
                        ? turquoise
                        : gold
                    )

                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
            .padding(14)
            .background(
                message.isFromUser
                ? turquoise.opacity(0.20)
                : Color.white.opacity(0.075)
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 20)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        message.isFromUser
                        ? turquoise.opacity(0.25)
                        : .white.opacity(0.07),
                        lineWidth: 1
                    )
            }

            if !message.isFromUser {
                Spacer(minLength: 20)
            }
        }
    }
}

#Preview {
    NavigationStack {
        AIChatView()
    }
}
