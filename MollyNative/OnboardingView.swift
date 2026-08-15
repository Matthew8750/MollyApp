import SwiftUI

struct OnboardingView: View {
    enum Mode { case welcome, create, join }
    @EnvironmentObject private var model: MollyModel
    @State private var mode: Mode = .welcome
    @State private var memberName = ""
    @State private var dogName = "Molly"
    @State private var emoji = "🐶"
    @State private var familyCode = ""
    private let emojis = ["🐶", "🐕", "🐕‍🦺", "🦮", "🐩"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                MollyBrand().padding(.bottom, 30)
                switch mode {
                case .welcome: welcome
                case .create: form(isCreating: true)
                case .join: form(isCreating: false)
                }
            }
            .padding(24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }

    private var welcome: some View {
        VStack(spacing: 20) {
            Text("🐶").font(.system(size: 68)).frame(width: 122, height: 122).background(Color.mollyWarm, in: RoundedRectangle(cornerRadius: 40)).rotationEffect(.degrees(3)).padding(.top, 20)
            Text("Has the dog\nbeen fed?").font(.system(size: 44, weight: .black, design: .rounded)).multilineTextAlignment(.center).foregroundStyle(Color.mollyInk)
            Text("One tap tells the whole family. No double dinners, no group-chat detective work.").font(.body).foregroundStyle(Color.mollyMuted).multilineTextAlignment(.center).lineSpacing(4).padding(.horizontal, 8).padding(.bottom, 8)
            Button("Create a family") { mode = .create }.buttonStyle(MollyPrimaryButton())
            Button("Join with a code") { mode = .join }.buttonStyle(MollySecondaryButton())
        }
    }

    private func form(isCreating: Bool) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Button("← Back") { mode = .welcome }.fontWeight(.bold).foregroundStyle(Color.mollyMuted)
            Text(isCreating ? "Meet your family" : "Join the family").font(.system(size: 34, weight: .black, design: .rounded)).foregroundStyle(Color.mollyInk)
            Text(isCreating ? "You’ll be the host and can manage members." : "Ask the host for their Molly family code.").foregroundStyle(Color.mollyMuted)
            MollyTextField(title: "Your name", placeholder: "Matthew", text: $memberName)
            if isCreating {
                MollyTextField(title: "Dog’s name", placeholder: "Molly", text: $dogName)
                Text("Choose an icon").font(.subheadline.weight(.bold)).foregroundStyle(Color.mollyMuted)
                HStack { ForEach(emojis, id: \.self) { item in Button { emoji = item } label: { Text(item).font(.title).frame(width: 50, height: 50).background(emoji == item ? Color.mollyCoral.opacity(0.14) : .white, in: RoundedRectangle(cornerRadius: 15)).overlay(RoundedRectangle(cornerRadius: 15).stroke(emoji == item ? Color.mollyCoral : Color.mollyWarm, lineWidth: 2)) } } }
                Button(model.isWorking ? "Creating…" : "Create family") { Task { await model.create(memberName: memberName.trimmed, dogName: dogName.trimmed, emoji: emoji) } }.buttonStyle(MollyPrimaryButton()).disabled(memberName.trimmed.isEmpty || dogName.trimmed.isEmpty || model.isWorking)
            } else {
                MollyTextField(title: "Family code", placeholder: "MOLLY482", text: $familyCode, capitalization: .characters)
                Button(model.isWorking ? "Joining…" : "Join family") { Task { await model.join(code: familyCode.trimmed.uppercased(), memberName: memberName.trimmed) } }.buttonStyle(MollyPrimaryButton()).disabled(memberName.trimmed.isEmpty || familyCode.trimmed.isEmpty || model.isWorking)
            }
        }
    }
}

private struct MollyTextField: View {
    var title: String, placeholder: String
    @Binding var text: String
    var capitalization: TextInputAutocapitalization = .words
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.subheadline.weight(.bold)).foregroundStyle(Color.mollyMuted)
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(capitalization)
                .autocorrectionDisabled()
                .foregroundStyle(Color.mollyInk)
                .tint(Color.mollyCoral)
                .padding(16)
                .background(.white, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.mollyWarm, lineWidth: 1.5))
        }
    }
}

private extension String { var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) } }
