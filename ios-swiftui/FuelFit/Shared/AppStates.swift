import SwiftUI

struct FuelFitErrorState: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Unable to load FuelFit", systemImage: "icloud.slash")
        } description: {
            Text(message)
        } actions: {
            Button("Try again", systemImage: "arrow.clockwise", action: retry)
                .buttonStyle(.glassProminent)
                .tint(FuelFitTheme.accent)
        }
    }
}

struct FuelFitImageFullScreen: View {
    let imageURL: URL?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            if let imageURL {
                AsyncImage(url: imageURL) { image in image.resizable().scaledToFit() } placeholder: { ProgressView().tint(.white) }
            } else {
                Image(systemName: "photo").font(.largeTitle).foregroundStyle(.white)
            }
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .padding()
        }
    }
}
