import Foundation

struct Profile: Codable {
    let id: UUID
    var displayName: String?
    var pushToken: String?
    var confessionReminderDays: Int
    var prayerGoalMinutes: Int
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case displayName = "display_name"
        case pushToken = "push_token"
        case confessionReminderDays = "confession_reminder_days"
        case prayerGoalMinutes = "prayer_goal_minutes"
        case createdAt = "created_at"
    }
}

struct Prayer: Codable, Identifiable {
    let id: UUID
    let name: String
    let description: String?
    let sortOrder: Int

    enum CodingKeys: String, CodingKey {
        case id, name, description
        case sortOrder = "sort_order"
    }
}

struct PrayerSession: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let startedAt: Date
    let endedAt: Date
    let durationMinutes: Int
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case startedAt = "started_at"
        case endedAt = "ended_at"
        case durationMinutes = "duration_minutes"
        case createdAt = "created_at"
    }
}

struct Intercession: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var intention: String
    var isAnswered: Bool
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case intention
        case isAnswered = "is_answered"
        case createdAt = "created_at"
    }
}

struct Confession: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var confessionDate: String
    var examinationNotes: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case confessionDate = "confession_date"
        case examinationNotes = "examination_notes"
        case createdAt = "created_at"
    }
}
