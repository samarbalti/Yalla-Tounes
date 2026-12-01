
import SwiftUI
import GoogleMobileAds

@MainActor
final class InterstitialAdManager: NSObject,
                                   ObservableObject,
                                   FullScreenContentDelegate {

    // MARK: - Google Official Test Ad ID

    private let adUnitID =
        "ca-app-pub-3940256099942544/4411468910"

    // MARK: - Properties

    @Published private(set) var isAdReady = false

    private var interstitialAd: InterstitialAd?
    private var isLoading = false

    private var pendingAction: (() -> Void)?

    // Avoid showing ads too frequently
    private var lastShownAt: Date?

    private let minimumInterval: TimeInterval = 120

    // MARK: - Load Advertisement

    func loadAd() async {

        guard !isLoading,
              interstitialAd == nil else {
            return
        }

        isLoading = true
        defer {
            isLoading = false
        }

        do {

            let ad = try await InterstitialAd.load(
                with: adUnitID,
                request: Request()
            )

            ad.fullScreenContentDelegate = self

            interstitialAd = ad
            isAdReady = true

            print("✅ Interstitial test ad loaded successfully")

        } catch {

            interstitialAd = nil
            isAdReady = false

            print(
                "❌ Interstitial loading error:",
                error.localizedDescription
            )
        }
    }

    // MARK: - Show Advertisement

    func showAdIfReady(
        then action: @escaping () -> Void
    ) {

        // If the advertisement is not ready,
        // continue normally without blocking navigation.

        guard let ad = interstitialAd else {

            action()

            Task {
                await loadAd()
            }

            return
        }

        // Frequency control

        if let lastShownAt,
           Date().timeIntervalSince(lastShownAt) < minimumInterval {

            action()
            return
        }

        // Save the action to execute after dismissal

        pendingAction = action
        lastShownAt = Date()

        // Interstitial ads are one-time-use objects

        interstitialAd = nil
        isAdReady = false

        // Present the advertisement

        ad.present(from: nil)
    }

    // MARK: - Advertisement Dismissed

    func adDidDismissFullScreenContent(
        _ ad: FullScreenPresentingAd
    ) {

        continueAfterAdvertisement()
    }

    // MARK: - Advertisement Presentation Failed

    func ad(
        _ ad: FullScreenPresentingAd,
        didFailToPresentFullScreenContentWithError error: Error
    ) {

        print(
            "❌ Interstitial presentation error:",
            error.localizedDescription
        )

        continueAfterAdvertisement()
    }

    // MARK: - Continue After Advertisement

    private func continueAfterAdvertisement() {

        let action = pendingAction
        pendingAction = nil

        // Continue the user's navigation

        action?()

        // Load the next advertisement

        Task {
            await loadAd()
        }
    }
}
