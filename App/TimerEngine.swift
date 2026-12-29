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
    var duration: Int = 1500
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

        if remaining <= 0 {
            remaining = totalSeconds(for: phase)
            duration = remaining
        }

        deadline = now.addingTimeInterval(TimeInterval(remaining))
    }

    mutating func pause(_ now: Date) {
        guard let deadline else { return }

        if tick(now) { return }
        let left = deadline.timeIntervalSince(now)
        remaining = min(duration, max(0, Int(left.rounded(.up))))
        self.deadline = nil
    }

    mutating func reset() {
        apply(phase: phase)
    }

    mutating func skip() {
        deadline = nil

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
        guard let activeDeadline = deadline else { return false }

        guard now >= activeDeadline else {
            remaining = min(
                duration,
                max(0, Int(activeDeadline.timeIntervalSince(now).rounded(.up)))
            )
            return false
        }

        var transitions = 0
        var completionDate = activeDeadline

        while now >= completionDate {
            transitions += 1
            completeCurrentPhase(at: completionDate)

            let shouldAutoStart: Bool
            switch phase {
            case .focus:
                shouldAutoStart = autoFocus
            case .shortBreak, .longBreak:
                shouldAutoStart = autoBreak
            }

            if shouldAutoStart && duration > 0 && transitions < 2 * interval {
                completionDate = completionDate.addingTimeInterval(TimeInterval(duration))
                deadline = completionDate
                remaining = duration

                if now < completionDate {
                    remaining = min(
                        duration,
                        max(0, Int(completionDate.timeIntervalSince(now).rounded(.up)))
                    )
                    break
                }
            } else {
                deadline = nil
                remaining = duration
                break
            }
        }

        return true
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
