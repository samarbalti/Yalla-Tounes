
import SwiftUI
import FirebaseFirestore

struct AdminCategoriesView: View {
    @State private var categories: [QueryDocumentSnapshot] = []
    @State private var newCategory = ""
    @State private var editingCategory: QueryDocumentSnapshot?
    @State private var editName = ""
    @State private var errorMessage = ""

    private let db = Firestore.firestore()

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.20, blue: 0.19)
                .ignoresSafeArea()

            VStack(spacing: 15) {
                HStack {
                    TextField("Nouvelle catégorie", text: $newCategory)
                        .textFieldStyle(.roundedBorder)

                    Button {
                        addCategory()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title)
                            .foregroundStyle(.yellow)
                    }
                }
                .padding()

                List {
                    ForEach(categories, id: \.documentID) { category in
                        HStack {
                            Text(category.data()["name"] as? String ?? "")

                            Spacer()

                            Button {
                                editingCategory = category
                                editName = category.data()["name"] as? String ?? ""
                            } label: {
                                Image(systemName: "pencil")
                                    .foregroundStyle(.orange)
                            }

                            Button(role: .destructive) {
                                deleteCategory(category)
                            } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("Catégories")
        .onAppear { loadCategories() }
        .alert("Modifier la catégorie", isPresented: Binding(
            get: { editingCategory != nil },
            set: { if !$0 { editingCategory = nil } }
        )) {
            TextField("Nom", text: $editName)

            Button("Enregistrer") {
                updateCategory()
            }

            Button("Annuler", role: .cancel) {
                editingCategory = nil
            }
        }
        .alert("Erreur", isPresented: .constant(!errorMessage.isEmpty)) {
            Button("OK") { errorMessage = "" }
        } message: {
            Text(errorMessage)
        }
    }

    private func loadCategories() {
        db.collection("categories").getDocuments { snapshot, error in
            if let error = error {
                errorMessage = error.localizedDescription
                return
            }

            DispatchQueue.main.async {
                categories = snapshot?.documents ?? []
            }
        }
    }

    private func addCategory() {
        let name = newCategory.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !name.isEmpty else { return }

        db.collection("categories").addDocument(data: [
            "name": name,
            "createdAt": FieldValue.serverTimestamp()
        ]) { error in
            if let error = error {
                errorMessage = error.localizedDescription
            } else {
                newCategory = ""
                loadCategories()
            }
        }
    }

    private func updateCategory() {
        guard let category = editingCategory else { return }

        let name = editName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }

        db.collection("categories")
            .document(category.documentID)
            .updateData(["name": name]) { error in
                if let error = error {
                    errorMessage = error.localizedDescription
                } else {
                    editingCategory = nil
                    loadCategories()
                }
            }
    }

    private func deleteCategory(_ category: QueryDocumentSnapshot) {
        db.collection("categories")
            .document(category.documentID)
            .delete { error in
                if let error = error {
                    errorMessage = error.localizedDescription
                } else {
                    loadCategories()
                }
            }
    }
}
