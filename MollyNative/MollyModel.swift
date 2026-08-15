import Foundation
import UIKit
import UserNotifications

@MainActor
final class MollyModel: ObservableObject {
    @Published var session: MollySession?
    @Published var family: MollyFamily?
    @Published var pendingFeed: PendingFeed?
    @Published var nfcFeedMessage: String?
    @Published var isWorking = false
    @Published var errorMessage: String?

    private let store = LocalMollyStore()
    private let sessionKey = "molly.native.session.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: sessionKey), let saved = try? JSONDecoder().decode(MollySession.self, from: data) {
            session = saved
            Task { await reload() }
        }
    }

    var dogs: [MollyDog] { family?.dogs ?? [] }
    var members: [MollyMember] { family?.members ?? [] }
    var isHost: Bool { session?.memberID == family?.hostMemberID }
    var activeDog: MollyDog? {
        guard let family else { return nil }
        return family.dogs.first { $0.id == session?.activeDogID } ?? family.dogs.first
    }
    var activeDogFeeds: [FeedEvent] {
        guard let dog = activeDog else { return [] }
        return (family?.feeds ?? []).filter { $0.dogID == dog.id }.sorted { $0.fedAt > $1.fedAt }
    }
    var todayFeed: FeedEvent? { activeDogFeeds.first { Calendar.current.isDateInToday($0.fedAt) } }

    func create(memberName: String, dogName: String, emoji: String) async {
        await perform {
            let result = try await self.store.createFamily(memberName: memberName, dogName: dogName, emoji: emoji)
            self.set(session: result.0, family: result.1)
        }
    }

    func join(code: String, memberName: String) async {
        await perform {
            let result = try await self.store.joinFamily(code: code, memberName: memberName)
            self.set(session: result.0, family: result.1)
        }
    }

    func markFed(dog: MollyDog? = nil) async {
        guard let session, let dog = dog ?? activeDog else { return }
        await perform { self.family = try await self.store.markFed(session: session, dog: dog) }
    }

    func undoTodayFeed() async {
        guard let session, let dog = activeDog else { return }
        await perform {
            self.family = try await self.store.undoTodayFeed(session: session, dog: dog)
        }
    }

    func refreshForNewDay() {
        objectWillChange.send()
    }

    func addDog(name: String, emoji: String) async {
        guard let session else { return }
        await perform { self.family = try await self.store.addDog(session: session, name: name, emoji: emoji) }
    }

    func remove(dog: MollyDog) async {
        guard let session else { return }
        await perform {
            let updatedFamily = try await self.store.removeDog(session: session, dogID: dog.id)
            self.family = updatedFamily
            if self.session?.activeDogID == dog.id {
                self.session?.activeDogID = updatedFamily.dogs.first?.id
                self.persistSession()
            }
        }
    }

    func remove(member: MollyMember) async {
        guard let session else { return }
        await perform { self.family = try await self.store.removeMember(session: session, memberID: member.id) }
    }

    func select(dog: MollyDog) {
        session?.activeDogID = dog.id
        persistSession()
    }

    func leaveFamily() {
        session = nil; family = nil; pendingFeed = nil
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }

    func reload() async {
        guard let session else { return }
        family = await store.family(code: session.familyCode)
        if family?.members.contains(where: { $0.id == session.memberID }) != true { leaveFamily() }
    }

    func requestNotifications() async {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            if granted { UIApplication.shared.registerForRemoteNotifications() }
        } catch { errorMessage = error.localizedDescription }
    }

    func handle(url: URL) {
        guard url.scheme == "molly", url.host == "feed",
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let code = components.queryItems?.first(where: { $0.name == "code" })?.value?.uppercased(),
              code == session?.familyCode else { return }
        let dogValue = components.queryItems?.first(where: { $0.name == "dog" })?.value
        if let dog = dogs.first(where: { $0.slug == dogValue || $0.id.uuidString == dogValue }) ?? activeDog {
            let wasAlreadyFed = (family?.feeds ?? []).contains {
                $0.dogID == dog.id && Calendar.current.isDateInToday($0.fedAt)
            }
            Task {
                await markFed(dog: dog)
                if errorMessage == nil {
                    nfcFeedMessage = wasAlreadyFed
                        ? "\(dog.name) was already marked as fed today."
                        : "\(dog.name) has been marked as fed."
                }
            }
        }
    }

    private func set(session: MollySession, family: MollyFamily) {
        self.session = session; self.family = family; persistSession()
    }

    private func persistSession() {
        guard let session, let data = try? JSONEncoder().encode(session) else { return }
        UserDefaults.standard.set(data, forKey: sessionKey)
    }

    private func perform(_ operation: @escaping () async throws -> Void) async {
        isWorking = true; errorMessage = nil
        do { try await operation() } catch { errorMessage = error.localizedDescription }
        isWorking = false
    }
}
