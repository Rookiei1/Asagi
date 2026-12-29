import Foundation

let start = Date(timeIntervalSince1970: 1_800_000_000)
var timer = TimerEngine()
timer.label = "阅读"
precondition(timer.idle && timer.displaySeconds == 0)
timer.start(start)
precondition(!timer.tick(start.addingTimeInterval(1501)))
precondition(timer.isRunning && timer.displaySeconds == 1501 && timer.records.isEmpty)
timer.pause(start.addingTimeInterval(1507))
precondition(!timer.isRunning && timer.displaySeconds == 1507)
timer.start(start.addingTimeInterval(2000))
let data = try JSONEncoder().encode(timer)
timer = try JSONDecoder().decode(TimerEngine.self, from: data)
timer.migrate(start.addingTimeInterval(2010))
timer.finish(start.addingTimeInterval(2010))
precondition(timer.records.count == 1 && timer.records[0].totalSeconds == 1517)
precondition(timer.records[0].label == "阅读" && timer.phase == .shortBreak)
timer.skip()
timer.start(start)
timer.reset()
precondition(timer.idle && timer.displaySeconds == 0 && timer.cycle == 1)
timer.start(start)
timer.finish(start.addingTimeInterval(0.5))
precondition(timer.idle && timer.records.count == 1 && timer.cycle == 1)

var cycle = TimerEngine()
cycle.autoBreak = true
cycle.autoFocus = true
cycle.shortMinutes = 1
cycle.longMinutes = 2
cycle.interval = 2
cycle.start(start)
cycle.finish(start.addingTimeInterval(40))
precondition(cycle.isRunning && cycle.phase == .shortBreak)
cycle.pause(start.addingTimeInterval(50))
precondition(cycle.remaining == 50)
cycle.start(start.addingTimeInterval(100))
precondition(cycle.tick(start.addingTimeInterval(175)))
precondition(cycle.isRunning && cycle.phase == .focus && cycle.displaySeconds == 25)
cycle.finish(start.addingTimeInterval(175))
precondition(cycle.phase == .longBreak && cycle.remaining == 120)
precondition(cycle.tick(start.addingTimeInterval(295)))
precondition(cycle.phase == .focus && cycle.cycle == 0 && cycle.isRunning)

let legacy = """
{
  "phase":"focus", "duration":1500, "remaining":1200, "shortMinutes":5, "longMinutes":15,
  "interval":4, "autoBreak":false, "autoFocus":false, "cycle":1, "goal":4, "label":"学习",
  "notifications":false, "sound":true, "keepAwake":false, "labels":["学习"],
  "records":[{"id":"D800B66F-B346-4A70-8033-ED33797FC114","end":0,"label":"学习","minutes":25}]
}
"""
var old = try JSONDecoder().decode(TimerEngine.self, from: Data(legacy.utf8))
old.migrate(start)
precondition(!old.isRunning && old.displaySeconds == 300 && old.records[0].totalSeconds == 1500)
old.start(start)
old.finish(start.addingTimeInterval(10))
precondition(old.records.last?.totalSeconds == 310)
print("Timer checks passed")
