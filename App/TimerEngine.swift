import Foundation

struct TimerEngine: Codable {
    struct Record: Codable, Identifiable {
        let id: UUID
        let end: Date
        let seconds: Int?
        let minutes: Int?

        var totalSeconds: Int { seconds ?? (minutes ?? 0) * 60 }

        init(end: Date, seconds: Int) {
            id = UUID()
            self.end = end
            self.seconds = seconds
            minutes = nil
        }
    }

    private(set) var records: [Record] = []
    private var startedAt: Date?

    struct Day: Identifiable {
        let id: Date
        let records: [Record]
        var seconds: Int { records.reduce(0) { $0 + $1.totalSeconds } }
    }

    static func history(_ records: [Record], calendar: Calendar) -> [Date: Day] {
        Dictionary(grouping: records.reversed()) { calendar.startOfDay(for: $0.end) }
            .mapValues { entries in
                Day(id: calendar.startOfDay(for: entries[0].end), records: entries)
            }
    }

    static func week(endingAt now: Date, in history: [Date: Day], calendar: Calendar) -> [Day] {
        let today = calendar.startOfDay(for: now)
        return (-6...0).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: today) else { return nil }
            let day = calendar.startOfDay(for: date)
            return history[day] ?? Day(id: day, records: [])
        }
    }

    var isRunning: Bool { startedAt != nil }

    func elapsed(at now: Date) -> Int {
        guard let startedAt else { return 0 }
        return max(0, Int(now.timeIntervalSince(startedAt)))
    }

    mutating func toggle(_ now: Date) {
        guard isRunning else {
            startedAt = now
            return
        }
        let seconds = elapsed(at: now)
        if seconds > 0 {
            records.append(Record(end: now, seconds: seconds))
        }
        startedAt = nil
    }

    // Preserve running and paused sessions saved by earlier versions.
    private enum CodingKeys: String, CodingKey {
        case records, startedAt, focusStartedAt, focusSeconds
    }

    init() {}

    init(from decoder: Decoder) throws {
        let data = try decoder.container(keyedBy: CodingKeys.self)
        records = try data.decodeIfPresent([Record].self, forKey: .records) ?? []
        startedAt = try data.decodeIfPresent(Date.self, forKey: .startedAt)
        if let previous = try data.decodeIfPresent(Date.self, forKey: .focusStartedAt) {
            startedAt = previous
        } else if let seconds = try data.decodeIfPresent(Int.self, forKey: .focusSeconds), seconds > 0 {
            records.append(Record(end: Date(), seconds: seconds))
        }
    }

    func encode(to encoder: Encoder) throws {
        var data = encoder.container(keyedBy: CodingKeys.self)
        try data.encode(records, forKey: .records)
        try data.encodeIfPresent(startedAt, forKey: .startedAt)
    }
}
