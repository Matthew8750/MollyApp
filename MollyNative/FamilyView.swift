import SwiftUI

struct FamilyView: View {
    @EnvironmentObject private var model: MollyModel
    @Environment(\.dismiss) private var dismiss
    @State private var newDogName = ""
    @State private var newDogEmoji = "🐶"
    @State private var copied = false
    @State private var dogToRemove: MollyDog?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    codeCard
                    Button { Task { await model.requestNotifications() } } label: {
                        HStack(spacing: 14) { Image(systemName: "bell.fill").font(.title3); VStack(alignment: .leading) { Text("Enable notifications").fontWeight(.bold); Text("Know as soon as a dog is fed").font(.caption).foregroundStyle(Color.mollyMuted) }; Spacer() }
                    }.foregroundStyle(Color.mollyInk).mollyCard()
                    members
                    if model.isHost { dogs }
                    Button(role: .destructive) { model.leaveFamily(); dismiss() } label: { Label("Leave this family", systemImage: "rectangle.portrait.and.arrow.right") }.padding()
                }.padding(18)
            }
            .background(Color.mollyCream)
            .foregroundStyle(Color.mollyInk)
            .navigationTitle("Family")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .alert("Remove \(dogToRemove?.name ?? "dog")?", isPresented: Binding(get: { dogToRemove != nil }, set: { if !$0 { dogToRemove = nil } })) {
                Button("Cancel", role: .cancel) { dogToRemove = nil }
                Button("Remove", role: .destructive) {
                    guard let dog = dogToRemove else { return }
                    dogToRemove = nil
                    Task { await model.remove(dog: dog) }
                }
            } message: {
                Text("This also removes this dog’s feeding history from the family.")
            }
        }
    }

    private var codeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("FAMILY CODE").font(.caption2.weight(.black)).tracking(1.4).foregroundStyle(Color.mollyMuted)
            Text(model.session?.familyCode ?? "").font(.system(size: 30, weight: .black, design: .rounded)).tracking(2)
            HStack {
                Button { UIPasteboard.general.string = model.session?.familyCode; copied = true } label: { Label(copied ? "Copied" : "Copy", systemImage: "doc.on.doc") }
                Spacer()
                ShareLink(item: inviteText) { Label("Invite", systemImage: "square.and.arrow.up") }
            }.buttonStyle(.bordered).fontWeight(.bold)
            Text("NFC: molly://feed?code=\(model.session?.familyCode ?? "MOLLY000")&dog=\(model.activeDog?.slug ?? "molly")").font(.caption2.monospaced()).foregroundStyle(Color.mollyMuted).textSelection(.enabled).padding(.top, 3)
        }.frame(maxWidth: .infinity, alignment: .leading).mollyCard()
    }

    private var inviteText: String { "Join my Molly family with code \(model.session?.familyCode ?? "")" }

    private var members: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Members", systemImage: "person.2.fill").font(.headline.weight(.black))
            ForEach(model.members) { member in
                HStack(spacing: 12) {
                    Text(String(member.name.prefix(1)).uppercased()).fontWeight(.black).foregroundStyle(.white).frame(width: 40, height: 40).background(Color.brown.opacity(0.65), in: RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading) { Text(member.name).fontWeight(.bold); Text(member.role == .host ? "Host" : "Family member").font(.caption).foregroundStyle(Color.mollyMuted) }
                    Spacer()
                    if model.isHost && member.role != .host { Button(role: .destructive) { Task { await model.remove(member: member) } } label: { Image(systemName: "trash.fill") } }
                }.padding(.vertical, 5)
            }
        }.frame(maxWidth: .infinity, alignment: .leading).mollyCard()
    }

    private var dogs: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Dogs", systemImage: "pawprint.fill").font(.headline.weight(.black))
            ForEach(model.dogs) { dog in
                HStack {
                    Text(dog.emoji).font(.title2)
                    Text(dog.name).fontWeight(.bold).foregroundStyle(Color.mollyInk)
                    Spacer()
                    if model.dogs.count > 1 {
                        Button(role: .destructive) { dogToRemove = dog } label: {
                            Image(systemName: "trash.fill").frame(width: 34, height: 34)
                        }
                        .accessibilityLabel("Remove \(dog.name)")
                    }
                }.padding(.vertical, 4)
            }
            HStack {
                TextField("Add another dog", text: $newDogName)
                    .foregroundStyle(Color.mollyInk)
                    .tint(Color.mollyCoral)
                    .padding(.horizontal, 13)
                    .frame(minHeight: 46)
                    .background(Color.mollyCream, in: RoundedRectangle(cornerRadius: 13))
                    .overlay(RoundedRectangle(cornerRadius: 13).stroke(Color.mollyWarm, lineWidth: 1.5))
                Button { Task { await model.addDog(name: newDogName, emoji: newDogEmoji); newDogName = "" } } label: { Image(systemName: "plus").frame(width: 34, height: 34) }.buttonStyle(.borderedProminent).disabled(newDogName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }.frame(maxWidth: .infinity, alignment: .leading).mollyCard()
    }
}
