import SwiftUI
import Lottie

struct TravelAnimationView: View {

    var body: some View {
        LottieView(animation: .named("maps"))
            .playing(loopMode: .loop)
            .frame(width: 280, height: 280)
    }
}

#Preview {
    TravelAnimationView()
}
