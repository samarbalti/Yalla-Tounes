
import SwiftUI
import FirebaseFirestore

struct AdminBookingsView: View {
    @State private var bookings: [QueryDocumentSnapshot] = []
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
                        ForEach(bookings, id: \.documentID) { booking in
                            let data = booking.data()

                            VStack(alignment: .leading, spacing: 8) {
                                Text(data["destinationName"] as? String
                                     ?? "Destination")
                                    .font(.headline)

                                Text("Utilisateur: \(data["userEmail"] as? String ?? "Inconnu")")
                                    .font(.caption)

                                Text("Date: \(data["date"] as? String ?? "Non spécifiée")")
                                    .font(.caption)

                                Text("Statut: \(data["status"] as? String ?? "En attente")")
                                    .font(.subheadline)
                                    .foregroundStyle(.orange)

                                Menu("Modifier le statut") {
                                    Button("En attente") {
                                        updateStatus(booking, status: "En attente")
                                    }

                                    Button("Confirmée") {
                                        updateStatus(booking, status: "Confirmée")
                                    }

                                    Button("Annulée") {
                                        updateStatus(booking, status: "Annulée")
                                    }
                                }
                                .buttonStyle(.bordered)
                            }
                            .padding(.vertical, 8)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .navigationTitle("Réservations")
        .onAppear { loadBookings() }
        .alert("Erreur", isPresented: .constant(!errorMessage.isEmpty)) {
            Button("OK") { errorMessage = "" }
        } message: {
            Text(errorMessage)
        }
    }

    private func loadBookings() {
        isLoading = true

        db.collection("bookings").getDocuments { snapshot, error in
            DispatchQueue.main.async {
                isLoading = false

                if let error = error {
                    errorMessage = error.localizedDescription
                    return
                }

                bookings = snapshot?.documents ?? []
            }
        }
    }

    private func updateStatus(
        _ booking: QueryDocumentSnapshot,
        status: String
    ) {
        db.collection("bookings")
            .document(booking.documentID)
            .updateData(["status": status]) { error in
                if let error = error {
                    errorMessage = error.localizedDescription
                } else {
                    loadBookings()
                }
            }
    }
}
