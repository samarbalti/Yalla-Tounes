import SwiftUI
import MapKit

struct DestinationDetailView: View {
    let destination: Destination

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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                destinationImage

                VStack(alignment: .leading, spacing: 12) {
                    Text(destination.name)
                        .font(.largeTitle.bold())
                        .foregroundStyle(darkGreen)

                    Label(
                        destination.location,
                        systemImage: "mappin.and.ellipse"
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    Text(destination.category.uppercased())
                        .font(.caption.bold())
                        .foregroundStyle(darkGreen)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(turquoise.opacity(0.15))
                        .clipShape(Capsule())

                    Text(destination.description)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 8) {
                        Label("Location coordinates", systemImage: "location")
                            .font(.headline)

                        Text(
                            String(
                                format: "%.5f, %.5f",
                                destination.latitude,
                                destination.longitude
                            )
                        )
                        .font(.subheadline.monospaced())
                        .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.gray.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    Button(action: openInAppleMaps) {
                        Label(
                            "Open in Apple Maps",
                            systemImage: "map.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(darkGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    Button(action: openDirections) {
                        Label(
                            "Get directions",
                            systemImage: "arrow.triangle.turn.up.right.diamond.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(darkGreen)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(turquoise.opacity(0.18))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var destinationImage: some View {
        AsyncImage(url: URL(string: destination.imageURL)) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()

            case .failure:
                ZStack {
                    Color.gray.opacity(0.2)
                    Image(systemName: "photo")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                }

            case .empty:
                ZStack {
                    Color.gray.opacity(0.15)
                    ProgressView()
                }

            @unknown default:
                Color.gray.opacity(0.15)
            }
        }
        .frame(height: 300)
        .frame(maxWidth: .infinity)
        .clipped()
    }

    private func openInAppleMaps() {
        let coordinate = destination.coordinate

        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)

        mapItem.name = destination.name
        mapItem.openInMaps()
    }

    private func openDirections() {
        let coordinate = destination.coordinate

        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)

        mapItem.name = destination.name

        mapItem.openInMaps(
            launchOptions: [
                MKLaunchOptionsDirectionsModeKey:
                    MKLaunchOptionsDirectionsModeDriving
            ]
        )
    }
}

#Preview {
    NavigationStack {
        DestinationDetailView(
            destination: Destination.samples[0]
        )
    }
}
