import SwiftUI

struct NFCFeedConfirmationView: View {
    @EnvironmentObject private var model: MollyModel
    @Environment(\.dismiss) private var dismiss
    let dog: MollyDog
    @State private var completed = false

    var body: some View {
        VStack(spacing: 22) {
            Capsule().fill(Color.mollyWarm).frame(width: 48, height: 5).padding(.top, 10)
            MollyBrand().frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
            Text(dog.emoji).font(.system(size: 68)).frame(width: 122, height: 122).background(Color.mollyWarm, in: RoundedRectangle(cornerRadius: 40))
            Text(completed ? "All fed!" : "Feed \(dog.name)?").font(.system(size: 42, weight: .black, design: .rounded)).multilineTextAlignment(.center).foregroundStyle(Color.mollyInk)
            Text(completed ? "The family can see that \(dog.name) has been fed." : "This will tell everyone that \(model.session?.memberName ?? "You") fed \(dog.name) now.").foregroundStyle(Color.mollyMuted).multilineTextAlignment(.center).lineSpacing(4)
            Spacer()
            if completed {
                Button("Done") { dismiss() }.buttonStyle(MollyPrimaryButton())
            } else {
                Button(model.isWorking ? "Marking…" : "Yes, mark \(dog.name) as fed") { Task { await model.markFed(dog: dog); completed = true } }.buttonStyle(MollyPrimaryButton()).disabled(model.isWorking)
                Button("Cancel") { dismiss() }.buttonStyle(MollySecondaryButton())
            }
        }.padding(24).background(Color.mollyCream.ignoresSafeArea()).presentationDetents([.large])
    }
}
