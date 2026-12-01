
import SwiftUI
import FirebaseFirestore

struct AdminUsersView: View {
    @State private var users: [[String: Any]] = []
    @State private var isLoading = false
    @State private var errorMessage = ""

    private let db = Firestore.firestore()

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.20, blue: 0.19)
                .ignoresSafeArea()

            VStack {
                if isLoading {
                    ProgressView("Chargement...")
                        .tint(.white)
                } else {
                    List {
                        ForEach(users.indices, id: \.self) { index in
                            let user = users[index]

                            VStack(alignment: .leading, spacing: 10) {
                                Text(user["name"] as? String ?? "Utilisateur")
                                    .font(.headline)

                                Text(user["email"] as? String ?? "")
                                    .font(.caption)

                                Text("Role: \(user["role"] as? String ?? "user")")
                                    .font(.caption)

                                HStack {
                                    Text((user["isActive"] as? Bool ?? false)
                                         ? "Actif" : "Désactivé")
                                        .foregroundStyle(
                                            (user["isActive"] as? Bool ?? false)
                                            ? .green : .red
                                        )

                                    Spacer()

                                    Button(
                                        (user["isActive"] as? Bool ?? false)
                                        ? "Désactiver" : "Activer"
                                    ) {
                                        toggleUser(user)
                                    }
                                    .buttonStyle(.borderedProminent)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .navigationTitle("Utilisateurs")
        .onAppear { loadUsers() }
        .alert("Erreur", isPresented: .constant(!errorMessage.isEmpty)) {
            Button("OK") { errorMessage = "" }
        } message: {
            Text(errorMessage)
        }
    }

    private func loadUsers() {
        isLoading = true

        db.collection("users").getDocuments { snapshot, error in
            DispatchQueue.main.async {
                isLoading = false

                if let error = error {
                    errorMessage = error.localizedDescription
                    return
                }

                users = snapshot?.documents.map { document in
                    var data = document.data()
                    data["id"] = document.documentID
                    return data
                } ?? []
            }
        }
    }

    private func toggleUser(_ user: [String: Any]) {
        guard let id = user["id"] as? String else { return }

        let currentStatus = user["isActive"] as? Bool ?? false

        db.collection("users").document(id).updateData([
            "isActive": !currentStatus
        ]) { error in
            if let error = error {
                errorMessage = error.localizedDescription
            } else {
                loadUsers()
            }
        }
    }
}
