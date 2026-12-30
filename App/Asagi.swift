import SwiftUI

@main
struct AsagiApp: App {
    @StateObject private var store = StudyStore()

    var body: some Scene {
        WindowGroup {
            Home(store: store)
        }
    }
}

@MainActor
final class StudyStore: ObservableObject {
    @Published private(set) var timer = TimerEngine()
    @Published private(set) var error: LocalizedStringKey?
    private var canSave = true
    private let file = URL.documentsDirectory.appendingPathComponent("focus.json")

    init() {
        guard FileManager.default.fileExists(atPath: file.path) else { return }
        do {
            timer = try JSONDecoder().decode(TimerEngine.self, from: Data(contentsOf: file))
        } catch {
            canSave = false
            self.error = "无法读取学习记录"
        }
    }

    func toggle() {
        guard canSave else { return }
        var next = timer
        next.toggle(Date())
        do {
            try JSONEncoder().encode(next).write(to: file, options: .atomic)
            timer = next
            error = nil
        } catch {
            self.error = "保存失败，请重试"
        }
    }
}
