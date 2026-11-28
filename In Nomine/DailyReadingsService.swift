import Foundation

struct DailyReading: Codable, Identifiable {
    var id: String { citation }
    let label: String
    let citation: String
    let text: String
}

struct DailyReadings {
    let date: Date
    let readings: [DailyReading]
}

enum DailyReadingsService {
    private static let baseURL = "https://cpbjr.github.io/catholic-readings-api/readings"

    static func fetch(for date: Date = .now) async throws -> DailyReadings {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        let monthDay = String(format: "%02d-%02d", month, day)

        let url = URL(string: "\(baseURL)/\(year)/\(monthDay).json")!
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        let raw = try JSONDecoder().decode([String: RawReading].self, from: data)

        // Canonical order for Mass readings
        let order = ["first_reading", "responsorial_psalm", "second_reading", "gospel_acclamation", "gospel"]
        let labels = [
            "first_reading": "First Reading",
            "responsorial_psalm": "Psalm",
            "second_reading": "Second Reading",
            "gospel_acclamation": "Gospel Acclamation",
            "gospel": "Gospel"
        ]

        let readings = order.compactMap { key -> DailyReading? in
            guard let r = raw[key] else { return nil }
            return DailyReading(
                label: labels[key] ?? key,
                citation: r.citation,
                text: r.text
            )
        }

        return DailyReadings(date: date, readings: readings)
    }
}

private struct RawReading: Codable {
    let citation: String
    let text: String
}
