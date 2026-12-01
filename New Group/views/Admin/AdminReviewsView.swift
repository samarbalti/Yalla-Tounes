
import SwiftUI
import FirebaseFirestore

struct AdminReviewsView: View {
    @State private var reviews: [QueryDocumentSnapshot] = []
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var reviewToDelete: QueryDocumentSnapshot?
    @State private var showDeleteConfirmation = false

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
                        ForEach(reviews, id: \.documentID) { review in
                            let data = review.data()

                            VStack(alignment: .leading, spacing: 8) {
                                Text(data["userName"] as? String ?? "Utilisateur")
                                    .font(.headline)

                                Text(data["destinationName"] as? String ?? "Destination")
                                    .font(.subheadline)

                                Text("Note: \(data["rating"] as? Int ?? 0)/5 ⭐")
                                    .foregroundStyle(.orange)

                                Text(data["comment"] as? String ?? "")
                                    .font(.body)

                                Button(role: .destructive) {
                                    reviewToDelete = review
                                    showDeleteConfirmation = true
                                } label: {
                                    Label("Supprimer l'avis", systemImage: "trash")
                                }
                            }
                            .padding(.vertical, 8)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .navigationTitle("Avis")
        .onAppear { loadReviews() }
        .confirmationDialog(
            "Supprimer cet avis ?",
            isPresented: $showDeleteConfirmation
        ) {
            Button("Supprimer", role: .destructive) {
                if let review = reviewToDelete {
                    deleteReview(review)
                }
            }
            Button("Annuler", role: .cancel) {}
        }
        .alert("Erreur", isPresented: .constant(!errorMessage.isEmpty)) {
            Button("OK") { errorMessage = "" }
        } message: {
            Text(errorMessage)
        }
    }

    private func loadReviews() {
        isLoading = true

        db.collection("reviews").getDocuments { snapshot, error in
            DispatchQueue.main.async {
                isLoading = false

                if let error = error {
                    errorMessage = error.localizedDescription
                    return
                }

                reviews = snapshot?.documents ?? []
            }
        }
    }

    private func deleteReview(_ review: QueryDocumentSnapshot) {
        db.collection("reviews")
            .document(review.documentID)
            .delete { error in
                if let error = error {
                    errorMessage = error.localizedDescription
                } else {
                    loadReviews()
                }
            }
    }
}
