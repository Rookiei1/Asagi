import Foundation

let start = Date(timeIntervalSince1970: 1_800_000_000)
var timer = TimerEngine()

// 从零开始计时。
precondition(!timer.isRunning && timer.records.isEmpty)
precondition(timer.elapsed(at: start) == 0)
timer.toggle(start)
precondition(timer.isRunning && timer.elapsed(at: start) == 0)

// 正计时超过一小时。
let overHour = start.addingTimeInterval(3_723)
precondition(timer.elapsed(at: overHour) == 3_723)

// 停止时保存记录。
timer.toggle(overHour)
precondition(!timer.isRunning && timer.records.count == 1)
precondition(timer.records[0].totalSeconds == 3_723 && timer.records[0].end == overHour)

// 再次开始归零，零秒停止不新增记录。
let restart = overHour.addingTimeInterval(120)
timer.toggle(restart)
precondition(timer.isRunning && timer.elapsed(at: restart) == 0 && timer.records.count == 1)
timer.toggle(restart)
precondition(!timer.isRunning && timer.records.count == 1)

// JSON 恢复进行中的计时。
let liveStart = Date(timeIntervalSince1970: 1_800_100_000)
var live = TimerEngine()
live.toggle(liveStart)
let data = try JSONEncoder().encode(live)
var restored = try JSONDecoder().decode(TimerEngine.self, from: data)
precondition(restored.isRunning && restored.records.isEmpty)
let later = liveStart.addingTimeInterval(75)
precondition(restored.elapsed(at: later) == 75)
let finish = liveStart.addingTimeInterval(85)
precondition(restored.elapsed(at: finish) == 85)
restored.toggle(finish)
precondition(!restored.isRunning && restored.records.count == 1)
precondition(restored.records[0].totalSeconds == 85 && restored.records[0].end == finish)

// 旧版记录保留并换算为总秒数。
let legacy = """
{
  "isRunning": false,
  "records": [
    {"id":"D800B66F-B346-4A70-8033-ED33797FC114","end":0,"label":"旧记录","minutes":25},
    {"id":"0F1E2D3C-4B5A-6978-8796-A5B4C3D2E1F0","end":3600,"label":"含秒","minutes":2,"seconds":125}
  ]
}
"""
var old = try JSONDecoder().decode(TimerEngine.self, from: Data(legacy.utf8))
precondition(!old.isRunning && old.records.count == 2)
precondition(old.records[0].end == Date(timeIntervalSinceReferenceDate: 0) && old.records[0].totalSeconds == 1_500)
precondition(old.records[1].end == Date(timeIntervalSinceReferenceDate: 3_600) && old.records[1].totalSeconds == 125)
old.toggle(start)
old.toggle(start.addingTimeInterval(12))
precondition(old.records.count == 3)
precondition(old.records[0].totalSeconds == 1_500 && old.records[1].totalSeconds == 125)
precondition(old.records[2].totalSeconds == 12 && old.records[2].end == start.addingTimeInterval(12))

// Daylight saving changes, multiple sessions, missing days and a midnight finish.
var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = TimeZone(identifier: "America/New_York")!
let midnight = calendar.date(from: DateComponents(year: 2026, month: 3, day: 9))!
let yesterday = calendar.date(byAdding: .day, value: -1, to: midnight)!
let sessions = [
    TimerEngine.Record(end: yesterday, seconds: 70),
    TimerEngine.Record(end: midnight.addingTimeInterval(-1), seconds: 20),
    TimerEngine.Record(end: midnight, seconds: 30)
]
let history = TimerEngine.history(sessions, calendar: calendar)
let week = TimerEngine.week(endingAt: midnight, in: history, calendar: calendar)
precondition(week.map(\.seconds) == [0, 0, 0, 0, 0, 90, 30])
precondition(week[5].id == yesterday && week[6].id == midnight)
precondition(week[5].records.first?.totalSeconds == 20)
precondition(TimerEngine.week(endingAt: midnight, in: [:], calendar: calendar).map(\.seconds) == Array(repeating: 0, count: 7))

print("Timer checks passed")
