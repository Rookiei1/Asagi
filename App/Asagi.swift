import SwiftUI
import UserNotifications
import UIKit
import AudioToolbox

@main
struct AsagiApp: App {
    @StateObject private var store = FocusStore()
    @Environment(\.scenePhase) private var scene

    var body: some Scene {
        WindowGroup {
            Home(store: store)
                .tint(.teal)
                .onChange(of: scene, initial: true) { _, phase in
                    store.setActive(phase == .active)
                }
                .task {
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .milliseconds(250))
                        store.refresh()
                    }
                }
        }
    }
}

@MainActor
final class FocusStore: ObservableObject {
    @Published private(set) var timer = TimerEngine()
    @Published var storageError = false
    @Published var notificationError = false
    private var active = false
    private var readFailed = false
    private let center = UNUserNotificationCenter.current()
    private let file = URL.documentsDirectory.appendingPathComponent("focus.json")
    private var alerts: Task<Void, Never>?

    init() {
        if FileManager.default.fileExists(atPath: file.path) {
            do {
                timer = try JSONDecoder().decode(TimerEngine.self, from: Data(contentsOf: file))
            } catch {
                readFailed = true
                storageError = true
            }
        }
    }

    func setActive(_ value: Bool) {
        active = value
        if value { refresh(silent: true) }
        updateScreen()
    }

    func refresh(silent: Bool = false) {
        guard active, timer.isRunning else { return }
        let now = Date()
        guard let end = timer.deadline, end.timeIntervalSince(now) <= Double(timer.remaining - 1) else { return }
        if timer.tick(now) {
            save()
            if !silent {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                if timer.sound { AudioServicesPlaySystemSound(1007) }
            }
        }
    }

    func change(_ action: (inout TimerEngine) -> Void) {
        refresh()
        action(&timer)
        save()
    }

    private func updateScreen() {
        UIApplication.shared.isIdleTimerDisabled = active && timer.isRunning && timer.keepAwake
    }

    private func save() {
        updateScreen()
        if !readFailed {
            do {
                try JSONEncoder().encode(timer).write(to: file, options: .atomic)
            } catch {
                storageError = true
            }
        }
        scheduleAlerts()
    }

    func enableNotifications() {
        Task {
            let allowed = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
            change { $0.notifications = allowed }
            notificationError = !allowed
        }
    }

    private func scheduleAlerts() {
        alerts?.cancel()
        center.removeAllPendingNotificationRequests()
        guard timer.notifications, timer.isRunning else { return }
        var plan = timer
        alerts = Task {
            for index in 0..<(plan.interval * 2) {
                guard !Task.isCancelled, let end = plan.deadline else { return }
                let content = UNMutableNotificationContent()
                content.title = plan.phase.title + "结束"
                plan.tick(end)
                if index == plan.interval * 2 - 1 { plan.pause(end) }
                content.body = plan.isRunning ? "已开始" + plan.phase.title : "接下来是" + plan.phase.title
                if plan.sound { content.sound = .default }
                let trigger = UNTimeIntervalNotificationTrigger(
                    timeInterval: max(1, end.timeIntervalSinceNow), repeats: false
                )
                let request = UNNotificationRequest(identifier: "asagi-\(index)", content: content, trigger: trigger)
                do {
                    try await center.add(request)
                } catch {
                    if !Task.isCancelled { notificationError = true }
                    return
                }
            }
        }
    }
}

extension TimerEngine.Phase {
    var title: String {
        switch self {
        case .focus: "专注"
        case .shortBreak: "短休息"
        case .longBreak: "长休息"
        }
    }

    var color: Color {
        switch self {
        case .focus: Color(red: 0.09, green: 0.48, blue: 0.44)
        case .shortBreak: Color(red: 0.24, green: 0.43, blue: 0.69)
        case .longBreak: Color(red: 0.52, green: 0.38, blue: 0.66)
        }
    }
}
