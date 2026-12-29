import Foundation

let start = Date(timeIntervalSince1970: 1_800_000_000)
var timer = TimerEngine()
timer.label = "阅读"
timer.start(start)
timer.pause(start.addingTimeInterval(300))
precondition(timer.remaining == 1200 && !timer.isRunning)
timer.start(start.addingTimeInterval(600))
let data = try JSONEncoder().encode(timer)
timer = try JSONDecoder().decode(TimerEngine.self, from: data)
precondition(!timer.tick(start.addingTimeInterval(1799)))
precondition(timer.remaining == 1)
precondition(timer.tick(start.addingTimeInterval(1860)))
precondition(timer.phase == .shortBreak && timer.remaining == 300)
precondition(timer.records.count == 1 && timer.records[0].end == start.addingTimeInterval(1800))
precondition(timer.records[0].label == "阅读" && timer.records[0].minutes == 25)
timer.skip()
timer.start(start)
timer.reset()
precondition(!timer.isRunning && timer.cycle == 1 && timer.remaining == 1500)
timer.skip()
precondition(timer.records.count == 1 && timer.cycle == 1)

var cycle = TimerEngine()
cycle.focusMinutes = 1
cycle.shortMinutes = 1
cycle.longMinutes = 2
cycle.interval = 2
cycle.autoFocus = true
cycle.autoBreak = true
cycle.reset()
cycle.start(start)
precondition(cycle.tick(start.addingTimeInterval(190)))
precondition(cycle.records.count == 2 && cycle.phase == .longBreak && cycle.remaining == 110)
precondition(!cycle.tick(start.addingTimeInterval(190)))
precondition(cycle.tick(start.addingTimeInterval(300)))
precondition(cycle.phase == .focus && cycle.cycle == 0 && cycle.isRunning)
cycle.pause(start.addingTimeInterval(360))
precondition(cycle.records.count == 3 && cycle.phase == .shortBreak)
var overdue = TimerEngine()
overdue.autoBreak = true
overdue.autoFocus = true
overdue.start(start)
precondition(overdue.tick(start.addingTimeInterval(86400)))
precondition(!overdue.isRunning && overdue.records.count == 4)
print("Timer checks passed")
