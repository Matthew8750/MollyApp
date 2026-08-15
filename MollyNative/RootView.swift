import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: MollyModel

    var body: some View {
        Group {
            if model.session == nil { OnboardingView() }
            else if model.family == nil { ProgressView("Finding your family…") }
            else { HomeView() }
        }
        .background(Color.mollyCream.ignoresSafeArea())
        .alert("Something went wrong", isPresented: Binding(get: { model.errorMessage != nil }, set: { if !$0 { model.errorMessage = nil } })) {
            Button("OK", role: .cancel) { model.errorMessage = nil }
        } message: { Text(model.errorMessage ?? "Please try again.") }
        .alert("Feed recorded", isPresented: Binding(get: { model.nfcFeedMessage != nil }, set: { if !$0 { model.nfcFeedMessage = nil } })) {
            Button("Done", role: .cancel) { model.nfcFeedMessage = nil }
        } message: {
            Text(model.nfcFeedMessage ?? "The family can now see the update.")
        }
    }
}
