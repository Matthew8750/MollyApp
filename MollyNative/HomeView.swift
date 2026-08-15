import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var model: MollyModel
    @State private var showingFamily = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    if model.dogs.count > 1 { dogPicker }
                    if let dog = model.activeDog {
                        statusCard(dog)
                        Button { Task { await model.markFed() } } label: {
                            HStack(spacing: 10) {
                                Text(model.todayFeed == nil ? "🍽️" : "✅").font(.title2)
                                Text(model.isWorking ? "Marking…" : model.todayFeed == nil ? "Mark \(dog.name) as Fed" : "\(dog.name) is Fed Today")
                            }
                        }.buttonStyle(MollyPrimaryButton()).disabled(model.isWorking || model.todayFeed != nil)
                        history(dog)
                        if model.todayFeed != nil {
                            Button(role: .destructive) {
                                Task { await model.undoTodayFeed() }
                            } label: {
                                Label("Undo today’s feeding", systemImage: "arrow.uturn.backward")
                                    .font(.subheadline.weight(.bold))
                                    .frame(maxWidth: .infinity)
                            }
                            .disabled(model.isWorking)
                            .padding(.top, 4)
                        }
                    }
                }.padding(18)
            }
            .background(Color.mollyCream)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { MollyBrand() }
                ToolbarItem(placement: .topBarTrailing) { Button { showingFamily = true } label: { Image(systemName: "gearshape.fill").foregroundStyle(Color.mollyInk).frame(width: 42, height: 42).background(Color.mollyWarm, in: RoundedRectangle(cornerRadius: 14)) } }
            }
            .sheet(isPresented: $showingFamily) { FamilyView() }
            .refreshable { await model.reload() }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
                model.refreshForNewDay()
            }
        }
    }

    private var dogPicker: some View {
        Menu {
            ForEach(model.dogs) { dog in Button("\(dog.emoji) \(dog.name)") { model.select(dog: dog) } }
        } label: {
            HStack(spacing: 7) { Text(model.activeDog?.emoji ?? "🐶"); Text(model.activeDog?.name ?? "Dog").fontWeight(.bold); Image(systemName: "chevron.down").font(.caption) }
                .foregroundStyle(Color.mollyInk).padding(.horizontal, 15).padding(.vertical, 9).background(.white, in: Capsule()).shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        }
    }

    private func statusCard(_ dog: MollyDog) -> some View {
        let feed = model.todayFeed
        return VStack(spacing: 12) {
            Text(dog.emoji).font(.system(size: 48)).frame(width: 86, height: 86).background(.white.opacity(0.7), in: RoundedRectangle(cornerRadius: 28))
            Text("TODAY").font(.caption2.weight(.black)).tracking(1.5).foregroundStyle(Color.mollyMuted)
            Text(feed == nil ? "\(dog.name) hasn’t been fed yet" : "\(dog.name) has been fed")
                .font(.system(size: 31, weight: .black, design: .rounded)).multilineTextAlignment(.center).foregroundStyle(Color.mollyInk)
            if let feed {
                Label { Text("Fed by **\(feed.fedBy)** at \(feed.fedAt.formatted(date: .omitted, time: .shortened))") } icon: { Image(systemName: "checkmark.circle.fill") }.foregroundStyle(Color.mollyMuted)
                Text(dog.name.localizedCaseInsensitiveCompare("Molly") == .orderedSame
                     ? "Molly has been fed and is probably still hungry knowing her."
                     : "\(dog.name) has been fed and might still be hoping for seconds.")
                    .foregroundStyle(Color.mollyMuted)
                    .multilineTextAlignment(.center)
            } else { Text("Waiting for breakfast or dinner…").foregroundStyle(Color.mollyMuted) }
        }
        .frame(maxWidth: .infinity).padding(.vertical, 28).padding(.horizontal, 20)
        .background(feed == nil ? Color(red: 1, green: 0.94, blue: 0.90) : Color(red: 0.91, green: 0.96, blue: 0.93), in: RoundedRectangle(cornerRadius: 30))
    }

    private func history(_ dog: MollyDog) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Feeding history", systemImage: "clock.arrow.circlepath")
                    .font(.title3.weight(.black))
                Spacer()
                Text("Last \(min(model.activeDogFeeds.count, 10))")
                    .font(.caption)
                    .foregroundStyle(Color.mollyMuted)
            }
            if model.activeDogFeeds.isEmpty {
                Text("The first feed will appear here.").frame(maxWidth: .infinity).padding(30).foregroundStyle(Color.mollyMuted).background(.white, in: RoundedRectangle(cornerRadius: 24))
            } else {
                VStack(spacing: 0) {
                    ForEach(model.activeDogFeeds.prefix(10)) { feed in
                        HStack(spacing: 13) {
                            Image(systemName: "pawprint.fill").foregroundStyle(Color.mollyCoral).frame(width: 38, height: 38).background(Color.mollyCoral.opacity(0.10), in: RoundedRectangle(cornerRadius: 13))
                            VStack(alignment: .leading, spacing: 2) { Text(feed.fedBy).fontWeight(.bold); Text(feed.fedAt.formatted(.relative(presentation: .named))).font(.caption).foregroundStyle(Color.mollyMuted) }
                            Spacer(); Image(systemName: "checkmark").foregroundStyle(Color.mollyGreen).fontWeight(.bold)
                        }.padding(15)
                        if feed.id != model.activeDogFeeds.prefix(10).last?.id { Divider().padding(.leading, 66) }
                    }
                }.background(.white, in: RoundedRectangle(cornerRadius: 24)).shadow(color: .black.opacity(0.04), radius: 12, y: 6)
            }
        }
    }
}
