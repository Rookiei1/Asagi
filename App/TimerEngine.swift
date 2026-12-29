import Foundation

struct TimerEngine: Codable {
    enum Phase: String, Codable, CaseIterable {
        case focus
        case shortBreak
        case longBreak
    }

    struct Record: Codable, Identifiable {
        var id: UUID
        var end: Date
        var minutes: Int
        var label: String

        init(id: UUID = UUID(), end: Date, minutes: Int, label: String) {
            self.id = id
            self.end = end
            self.minutes = minutes
            self.label = label
        }
    }

    var focusMinutes: Int = 25
    var shortMinutes: Int = 5
    var longMinutes: Int = 15
    var interval: Int = 4
    var autoBreak: Bool = false
    var autoFocus: Bool = false
    var phase: Phase = .focus
    var remaining: Int = 1500
    var deadline: Date? = nil
    private(set) var duration: Int = 1500
    var records: [Record] = []
    var label: String = ""
    var cycle: Int = 0
    var goal = 4
    var notifications = false
    var sound = true
    var keepAwake = false
    var labels = ["学习", "工作", "阅读"]

    var isRunning: Bool {
        deadline != nil
    }

    // MARK: - Controls

    mutating func start(_ now: Date) {
        guard deadline == nil else { return }

        deadline = now.addingTimeInterval(TimeInterval(remaining))
    }

    mutating func pause(_ now: Date) {
        guard isRunning, !tick(now) else { return }
        deadline = nil
    }

    mutating func reset() {
        apply(phase: phase)
    }

    mutating func skip() {
        switch phase {
        case .focus:
            // A skipped focus session is neither recorded nor counted.
            apply(phase: .shortBreak)
        case .shortBreak:
            apply(phase: .focus)
        case .longBreak:
            cycle = 0
            apply(phase: .focus)
        }
    }

    @discardableResult
    mutating func tick(_ now: Date) -> Bool {
        var transitions = 0
        while let end = deadline {
            let left = end.timeIntervalSince(now)
            if left > 0 {
                remaining = min(duration, Int(left.rounded(.up)))
                break
            }
            completeCurrentPhase(at: end)
            transitions += 1
            let shouldStart = phase == .focus ? autoFocus : autoBreak
            if shouldStart && transitions < 2 * interval { start(end) }
        }
        return transitions > 0
    }

    // MARK: - Helpers

    private func totalSeconds(for phase: Phase) -> Int {
        switch phase {
        case .focus:
            return max(0, focusMinutes) * 60
        case .shortBreak:
            return max(0, shortMinutes) * 60
        case .longBreak:
            return max(0, longMinutes) * 60
        }
    }

    mutating func apply(phase newPhase: Phase) {
        deadline = nil
        phase = newPhase
        duration = totalSeconds(for: newPhase)
        remaining = duration
    }

    private mutating func completeCurrentPhase(at end: Date) {
        switch phase {
        case .focus:
            records.append(Record(end: end, minutes: duration / 60, label: label))
            cycle += 1

            if interval > 0 && cycle >= interval {
                apply(phase: .longBreak)
            } else {
                apply(phase: .shortBreak)
            }

        case .shortBreak:
            apply(phase: .focus)

        case .longBreak:
            cycle = 0
            apply(phase: .focus)
        }
    }
}
