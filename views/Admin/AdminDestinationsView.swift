
import SwiftUI
import FirebaseFirestore
import FirebaseStorage
import PhotosUI
import UIKit

// MARK: - Destination Model

struct YallaAdminDestination: Identifiable {
    var id: String
    var name: String
    var governorate: String
    var category: String
    var description: String
    var imageURL: String
}

// MARK: - Sheet Mode

enum DestinationSheet: Identifiable {
    case add
    case edit(YallaAdminDestination)

    var id: String {
        switch self {
        case .add:
            return "add"
        case .edit(let destination):
            return destination.id
        }
    }
}

// MARK: - Admin Destinations View

struct AdminDestinationsView: View {

    @State private var destinations: [YallaAdminDestination] = []
    @State private var activeSheet: DestinationSheet?
    @State private var errorMessage = ""
    @State private var isLoading = false

    private let db = Firestore.firestore()

    var body: some View {

        List {

            if isLoading {
                ProgressView("Chargement...")
                    .frame(maxWidth: .infinity)
            }

            if destinations.isEmpty && !isLoading {
                ContentUnavailableView(
                    "Aucune destination",
                    systemImage: "map",
                    description: Text("Ajoutez votre première destination.")
                )
            }

            ForEach(destinations) { destination in

                HStack(spacing: 12) {

                    // Destination Image

                    AsyncImage(url: URL(string: destination.imageURL)) { phase in

                        switch phase {

                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()

                        case .failure:
                            imagePlaceholder

                        case .empty:
                            ProgressView()

                        @unknown default:
                            imagePlaceholder
                        }

                    }
                    .frame(width: 85, height: 85)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // Destination Information

                    VStack(alignment: .leading, spacing: 5) {

                        Text(destination.name)
                            .font(.headline)

                        Text(destination.governorate)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Text(destination.category)
                            .font(.caption)
                            .foregroundStyle(.green)

                    }

                    Spacer()

                    // Edit Button

                    Button {
                        activeSheet = .edit(destination)
                    } label: {
                        Image(systemName: "pencil")
                    }
                    .tint(.blue)

                    // Delete Button

                    Button(role: .destructive) {
                        deleteDestination(destination)
                    } label: {
                        Image(systemName: "trash")
                    }
                }
                .padding(.vertical, 5)
            }
        }
        .navigationTitle("Destinations")
        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {

                Button {
                    activeSheet = .add
                } label: {
                    Label("Ajouter", systemImage: "plus")
                }
            }
        }
        .onAppear {
            loadDestinations()
        }

        // One sheet for Add and Edit

        .sheet(item: $activeSheet) { sheet in

            NavigationStack {

                switch sheet {

                case .add:

                    AdminDestinationFormView { name, governorate, category, description, imageURL in

                        addDestination(
                            name: name,
                            governorate: governorate,
                            category: category,
                            description: description,
                            imageURL: imageURL
                        )
                    }

                case .edit(let destination):

                    AdminDestinationFormView(destination: destination) { name, governorate, category, description, imageURL in

                        updateDestination(
                            destination,
                            name: name,
                            governorate: governorate,
                            category: category,
                            description: description,
                            imageURL: imageURL
                        )
                    }
                }
            }
        }

        // Error Alert

        .alert("Erreur", isPresented: Binding(
            get: { !errorMessage.isEmpty },
            set: { if !$0 { errorMessage = "" } }
        )) {

            Button("OK", role: .cancel) {
                errorMessage = ""
            }

        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Image Placeholder

    private var imagePlaceholder: some View {

        RoundedRectangle(cornerRadius: 12)
            .fill(Color.gray.opacity(0.15))
            .overlay {

                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(.gray)
            }
    }

    // MARK: - Load Destinations

    private func loadDestinations() {

        isLoading = true

        db.collection("destinations").getDocuments { snapshot, error in

            isLoading = false

            if let error = error {
                errorMessage = error.localizedDescription
                return
            }

            destinations = snapshot?.documents.compactMap { document in

                let data = document.data()

                return YallaAdminDestination(
                    id: document.documentID,
                    name: data["name"] as? String ?? "",
                    governorate: data["governorate"] as? String ?? "",
                    category: data["category"] as? String ?? "",
                    description: data["description"] as? String ?? "",
                    imageURL: data["imageURL"] as? String ?? ""
                )

            } ?? []
        }
    }

    // MARK: - Add Destination

    private func addDestination(
        name: String,
        governorate: String,
        category: String,
        description: String,
        imageURL: String
    ) {

        let data: [String: Any] = [

            "name": name,
            "governorate": governorate,
            "category": category,
            "description": description,
            "imageURL": imageURL,
            "createdAt": FieldValue.serverTimestamp()
        ]

        db.collection("destinations").addDocument(data: data) { error in

            if let error = error {
                errorMessage = error.localizedDescription
            } else {
                loadDestinations()
            }
        }
    }

    // MARK: - Update Destination

    private func updateDestination(
        _ destination: YallaAdminDestination,
        name: String,
        governorate: String,
        category: String,
        description: String,
        imageURL: String
    ) {

        let data: [String: Any] = [

            "name": name,
            "governorate": governorate,
            "category": category,
            "description": description,
            "imageURL": imageURL
        ]

        db.collection("destinations")
            .document(destination.id)
            .updateData(data) { error in

                if let error = error {
                    errorMessage = error.localizedDescription
                } else {
                    loadDestinations()
                }
            }
    }

    // MARK: - Delete Destination

    private func deleteDestination(_ destination: YallaAdminDestination) {

        db.collection("destinations")
            .document(destination.id)
            .delete { error in

                if let error = error {
                    errorMessage = error.localizedDescription
                } else {
                    loadDestinations()
                }
            }
    }
}

// MARK: - Destination Form View

struct AdminDestinationFormView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var governorate = ""
    @State private var category = ""
    @State private var description = ""

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var existingImageURL = ""

    @State private var isUploading = false
    @State private var errorMessage = ""

    let destination: YallaAdminDestination?

    let onSave: (
        String,
        String,
        String,
        String,
        String
    ) -> Void

    init(
        destination: YallaAdminDestination? = nil,
        onSave: @escaping (
            String,
            String,
            String,
            String,
            String
        ) -> Void
    ) {

        self.destination = destination
        self.onSave = onSave

        _name = State(initialValue: destination?.name ?? "")
        _governorate = State(initialValue: destination?.governorate ?? "")
        _category = State(initialValue: destination?.category ?? "")
        _description = State(initialValue: destination?.description ?? "")
        _existingImageURL = State(initialValue: destination?.imageURL ?? "")
    }

    var body: some View {

        Form {

            // MARK: Informations

            Section("Informations") {

                TextField(
                    "Nom de la destination",
                    text: $name
                )

                TextField(
                    "Gouvernorat",
                    text: $governorate
                )

                TextField(
                    "Catégorie",
                    text: $category
                )

                TextField(
                    "Description",
                    text: $description,
                    axis: .vertical
                )
                .lineLimit(3...6)
            }

            // MARK: Image

            Section("Image de la destination") {

                Group {

                    if let selectedImage = selectedImage {

                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFill()

                    } else if !existingImageURL.isEmpty,
                              let url = URL(string: existingImageURL) {

                        AsyncImage(url: url) { phase in

                            if let image = phase.image {
                                image
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                imagePlaceholder
                            }
                        }

                    } else {

                        imagePlaceholder
                    }
                }
                .frame(height: 190)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 14))

                PhotosPicker(
                    selection: $selectedPhoto,
                    matching: .images,
                    photoLibrary: .shared()
                ) {

                    Label(
                        "Choisir une image",
                        systemImage: "photo.on.rectangle"
                    )
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: selectedPhoto) { _, newItem in

                    Task {
                        await loadSelectedImage(newItem)
                    }
                }

                if selectedImage != nil {

                    Text("Nouvelle image sélectionnée")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            // MARK: Error Message

            if !errorMessage.isEmpty {

                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }

            // MARK: Save Button

            Section {

                Button {
                    saveDestination()
                } label: {

                    HStack {

                        Spacer()

                        if isUploading {

                            ProgressView("Upload en cours...")

                        } else {

                            Text(
                                destination == nil
                                ? "Enregistrer"
                                : "Modifier"
                            )
                            .fontWeight(.semibold)
                        }

                        Spacer()
                    }
                }
                .disabled(
                    isUploading ||
                    name.trimmingCharacters(in: .whitespaces).isEmpty ||
                    governorate.trimmingCharacters(in: .whitespaces).isEmpty
                )
            }
        }
        .navigationTitle(
            destination == nil
            ? "Ajouter"
            : "Modifier"
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            ToolbarItem(placement: .topBarLeading) {

                Button("Annuler") {
                    dismiss()
                }
                .disabled(isUploading)
            }
        }
    }

    // MARK: - Image Placeholder

    private var imagePlaceholder: some View {

        RoundedRectangle(cornerRadius: 14)
            .fill(Color.gray.opacity(0.15))
            .overlay {

                VStack(spacing: 8) {

                    Image(systemName: "photo")
                        .font(.largeTitle)

                    Text("Aucune image")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
            }
    }

    // MARK: - Load Selected Image

    @MainActor
    private func loadSelectedImage(
        _ item: PhotosPickerItem?
    ) async {

        guard let item = item else { return }

        do {

            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {

                errorMessage = "Impossible de charger cette image."
                return
            }

            selectedImage = image
            errorMessage = ""

        } catch {

            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Save Destination

    private func saveDestination() {

        guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
              !governorate.trimmingCharacters(in: .whitespaces).isEmpty else {

            errorMessage = "Veuillez remplir le nom et le gouvernorat."
            return
        }

        // No new image: keep the existing image

        guard let image = selectedImage else {

            if existingImageURL.isEmpty {

                errorMessage = "Veuillez choisir une image."
                return
            }

            onSave(
                name,
                governorate,
                category,
                description,
                existingImageURL
            )

            dismiss()
            return
        }

        uploadImage(image)
    }

    // MARK: - Upload Image to Firebase Storage

    private func uploadImage(_ image: UIImage) {

        guard let imageData = image.jpegData(
            compressionQuality: 0.75
        ) else {

            errorMessage = "Impossible de préparer l'image."
            return
        }

        isUploading = true
        errorMessage = ""

        let fileName = UUID().uuidString + ".jpg"

        let imageReference = Storage.storage()
            .reference()
            .child("destinations/\(fileName)")

        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"

        imageReference.putData(
            imageData,
            metadata: metadata
        ) { _, error in

            if let error = error {

                DispatchQueue.main.async {

                    isUploading = false
                    errorMessage = error.localizedDescription
                }

                return
            }

            imageReference.downloadURL { url, error in

                DispatchQueue.main.async {

                    isUploading = false

                    if let error = error {

                        errorMessage = error.localizedDescription
                        return
                    }

                    guard let url = url else {

                        errorMessage = "Impossible de récupérer le lien de l'image."
                        return
                    }

                    let imageURL = url.absoluteString

                    onSave(
                        name,
                        governorate,
                        category,
                        description,
                        imageURL
                    )

                    dismiss()
                }
            }
        }
    }
}
