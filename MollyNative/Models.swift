import Foundation

struct MollySession: Codable, Equatable {
    var familyCode: String
    var memberID: UUID
    var memberName: String
    var activeDogID: UUID?
}

struct MollyFamily: Codable, Identifiable, Equatable {
    var id: String { code }
    var code: String
    var hostMemberID: UUID
    var createdAt: Date
    var dogs: [MollyDog]
    var members: [MollyMember]
    var feeds: [FeedEvent]
}

struct MollyDog: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var emoji: String
    var slug: String
    var createdAt: Date
}

struct MollyMember: Codable, Identifiable, Equatable {
    enum Role: String, Codable { case host, member }
    var id: UUID
    var name: String
    var role: Role
    var joinedAt: Date
}

struct FeedEvent: Codable, Identifiable, Equatable {
    var id: UUID
    var dogID: UUID
    var dogName: String
    var fedBy: String
    var fedAt: Date
}

struct PendingFeed: Identifiable, Equatable {
    var id = UUID()
    var dog: MollyDog
}

extension String {
    var mollySlug: String {
        lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}
