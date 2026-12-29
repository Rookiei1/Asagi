import Foundation

struct TimerEngine: Codable {
    enum Phase: String, Codable, CaseIterable {
        case focus, shortBreak, longBreak
    }

    struct Record: Codable, Identifiable {
        var id = UUID()
        var end: Date
        var minutes: Int
        var label: String
        var seconds: Int?

        var totalSeconds: Int { seconds ?? minutes * 60 }
    }

    var shortMinutes = 5
    var longMinutes = 15
    var interval = 4
    var autoBreak = false
    var autoFocus = false
    private(set) var phase: Phase = .focus
    private(set) var remaining = 0
    private(set) var deadline: Date?
    private(set) var duration = 0
    private var focusStartedAt: Date?
    private var focusSeconds: Int?
    var records: [Record] = []
    var label = ""
    private(set) var cycle = 0
    var goal = 4
    var notifications = false
    var sound = true
    var keepAwake = false
    var labels = ["学习", "工作", "阅读"]

    init() {}

    var isRunning: Bool { focusStartedAt != nil || deadline != nil }
    var displaySeconds: Int { phase == .focus ? (focusSeconds ?? 0) : remaining }
    var idle: Bool { !isRunning && displaySeconds == duration }
    var progress: Double {
        if phase == .focus { return Double(displaySeconds % 60) / 60 }
        return Double(remaining) / Double(duration)
    }

    // Earlier versions saved an active focus session as a countdown.
    mutating func migrate(_ now: Date) {
        guard phase == .focus, duration > 0 else { return }
        if let deadline {
            if deadline > now {
                focusStartedAt = deadline.addingTimeInterval(-Double(duration))
                tick(now)
            } else {
                focusSeconds = duration
            }
        } else {
            focusSeconds = max(0, duration - remaining)
        }
        deadline = nil
        duration = 0
        remaining = 0
    }

    mutating func start(_ now: Date) {
        guard !isRunning else { return }
        if phase == .focus {
            focusStartedAt = now.addingTimeInterval(-Double(displaySeconds))
        } else {
            deadline = now.addingTimeInterval(Double(remaining))
        }
    }

    mutating func pause(_ now: Date) {
        guard isRunning, !tick(now) else { return }
        focusStartedAt = nil
        deadline = nil
    }

    mutating func finish(_ now: Date) {
        guard phase == .focus else { return }
        tick(now)
        guard displaySeconds > 0 else {
            reset()
            return
        }
        records.append(Record(end: now, minutes: displaySeconds / 60, label: label, seconds: displaySeconds))
        cycle += 1
        apply(phase: cycle >= interval ? .longBreak : .shortBreak)
        if autoBreak { start(now) }
    }

    mutating func reset() {
        apply(phase: phase)
    }

    mutating func skip() {
        guard phase != .focus else { return }
        apply(phase: .focus)
    }

    func needsRefresh(_ now: Date) -> Bool {
        if let focusStartedAt { return now.timeIntervalSince(focusStartedAt) >= Double(displaySeconds + 1) }
        if let deadline { return deadline.timeIntervalSince(now) <= Double(remaining - 1) }
        return false
    }

    @discardableResult
    mutating func tick(_ now: Date) -> Bool {
        if let focusStartedAt {
            focusSeconds = max(0, Int(now.timeIntervalSince(focusStartedAt)))
            return false
        }
        guard let deadline else { return false }
        if now < deadline {
            remaining = min(duration, Int(deadline.timeIntervalSince(now).rounded(.up)))
            return false
        }
        apply(phase: .focus)
        if autoFocus {
            start(deadline)
            tick(now)
        }
        return true
    }

    mutating func apply(phase newPhase: Phase) {
        if phase == .longBreak && newPhase == .focus { cycle = 0 }
        phase = newPhase
        deadline = nil
        focusStartedAt = nil
        focusSeconds = nil
        switch phase {
        case .focus: duration = 0
        case .shortBreak: duration = shortMinutes * 60
        case .longBreak: duration = longMinutes * 60
        }
        remaining = duration
    }
}
