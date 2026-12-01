
import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ProfileView: View {

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var showLogoutConfirmation = false

    var body: some View {
        ZStack {
            PhotoBackground(imageName: "AuthBackground")

            ScrollView {
                VStack(spacing: 25) {

                    Text("Mon profil")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 20)

                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 100))
                        .foregroundStyle(AppTheme.mint)

                    Text("\(firstName) \(lastName)")
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    Text(email)
                        .foregroundStyle(AppTheme.secondaryText)

                    Label("Compte Firebase", systemImage: "checkmark.seal.fill")
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.mint)

                    Button {
                        showLogoutConfirmation = true
                    } label: {
                        Label(
                            "Se déconnecter",
                            systemImage: "rectangle.portrait.and.arrow.right"
                        )
                        .font(.headline.bold())
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(25)
            }
        }
        .task {
            loadProfile()
        }
        .confirmationDialog(
            "Voulez-vous vous déconnecter ?",
            isPresented: $showLogoutConfirmation
        ) {
            Button("Se déconnecter", role: .destructive) {
                logout()
            }

            Button("Annuler", role: .cancel) {}
        }
    }

    private func loadProfile() {
        guard let user = Auth.auth().currentUser else { return }

        email = user.email ?? ""

        Firestore.firestore()
            .collection("users")
            .document(user.uid)
            .getDocument { document, error in

                guard error == nil,
                      let data = document?.data() else {
                    return
                }

                DispatchQueue.main.async {
                    firstName = data["firstName"] as? String ?? ""
                    lastName = data["lastName"] as? String ?? ""
                }
            }
    }

    private func logout() {
        do {
            try Auth.auth().signOut()

            NotificationCenter.default.post(
                name: NSNotification.Name("UserDidLogout"),
                object: nil
            )
        } catch {
            print("Logout error: \(error.localizedDescription)")
        }
    }
}
