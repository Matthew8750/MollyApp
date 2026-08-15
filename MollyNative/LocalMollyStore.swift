import Foundation

actor LocalMollyStore {
    private struct Database: Codable { var families: [String: MollyFamily] = [:] }
    private let fileURL: URL
    private var database: Database

    init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let directory = support.appendingPathComponent("Molly", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        fileURL = directory.appendingPathComponent("molly-local.json")
        if let data = try? Data(contentsOf: fileURL), let decoded = try? JSONDecoder().decode(Database.self, from: data) {
            database = decoded
        } else {
            database = Database()
        }
    }

    func family(code: String) -> MollyFamily? { database.families[code.uppercased()] }

    func createFamily(memberName: String, dogName: String, emoji: String) throws -> (MollySession, MollyFamily) {
        var code: String
        repeat { code = "MOLLY\(Int.random(in: 100...999))" } while database.families[code] != nil
        let member = MollyMember(id: UUID(), name: memberName, role: .host, joinedAt: .now)
        let dog = MollyDog(id: UUID(), name: dogName, emoji: emoji, slug: dogName.mollySlug, createdAt: .now)
        let family = MollyFamily(code: code, hostMemberID: member.id, createdAt: .now, dogs: [dog], members: [member], feeds: [])
        database.families[code] = family
        try save()
        return (MollySession(familyCode: code, memberID: member.id, memberName: memberName, activeDogID: dog.id), family)
    }

    func joinFamily(code: String, memberName: String) throws -> (MollySession, MollyFamily) {
        let key = code.uppercased()
        guard var family = database.families[key] else { throw MollyError.familyNotFound }
        let member = MollyMember(id: UUID(), name: memberName, role: .member, joinedAt: .now)
        family.members.append(member)
        database.families[key] = family
        try save()
        return (MollySession(familyCode: key, memberID: member.id, memberName: memberName, activeDogID: family.dogs.first?.id), family)
    }

    func markFed(session: MollySession, dog: MollyDog) throws -> MollyFamily {
        guard var family = database.families[session.familyCode] else { throw MollyError.familyNotFound }
        if family.feeds.contains(where: { $0.dogID == dog.id && Calendar.current.isDateInToday($0.fedAt) }) {
            return family
        }
        family.feeds.append(FeedEvent(id: UUID(), dogID: dog.id, dogName: dog.name, fedBy: session.memberName, fedAt: .now))
        database.families[family.code] = family
        try save()
        return family
    }

    func undoTodayFeed(session: MollySession, dog: MollyDog) throws -> MollyFamily {
        guard var family = database.families[session.familyCode] else { throw MollyError.familyNotFound }
        family.feeds.removeAll {
            $0.dogID == dog.id && Calendar.current.isDateInToday($0.fedAt)
        }
        database.families[family.code] = family
        try save()
        return family
    }

    func addDog(session: MollySession, name: String, emoji: String) throws -> MollyFamily {
        guard var family = database.families[session.familyCode], family.hostMemberID == session.memberID else { throw MollyError.hostOnly }
        family.dogs.append(MollyDog(id: UUID(), name: name, emoji: emoji, slug: name.mollySlug, createdAt: .now))
        database.families[family.code] = family
        try save()
        return family
    }

    func removeDog(session: MollySession, dogID: UUID) throws -> MollyFamily {
        guard var family = database.families[session.familyCode], family.hostMemberID == session.memberID else { throw MollyError.hostOnly }
        guard family.dogs.count > 1 else { throw MollyError.cannotRemoveLastDog }
        family.dogs.removeAll { $0.id == dogID }
        family.feeds.removeAll { $0.dogID == dogID }
        database.families[family.code] = family
        try save()
        return family
    }

    func removeMember(session: MollySession, memberID: UUID) throws -> MollyFamily {
        guard var family = database.families[session.familyCode], family.hostMemberID == session.memberID else { throw MollyError.hostOnly }
        guard memberID != family.hostMemberID else { throw MollyError.cannotRemoveHost }
        family.members.removeAll { $0.id == memberID }
        database.families[family.code] = family
        try save()
        return family
    }

    private func save() throws {
        let data = try JSONEncoder().encode(database)
        try data.write(to: fileURL, options: .atomic)
    }
}

enum MollyError: LocalizedError {
    case familyNotFound, hostOnly, cannotRemoveHost, cannotRemoveLastDog
    var errorDescription: String? {
        switch self {
        case .familyNotFound: "We couldn’t find that family code."
        case .hostOnly: "Only the family host can do that."
        case .cannotRemoveHost: "The host can’t be removed."
        case .cannotRemoveLastDog: "A family must have at least one dog."
        }
    }
}
