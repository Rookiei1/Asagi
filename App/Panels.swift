import SwiftUI

struct History: View {
    let records: [TimerEngine.Record]
    private var days: [Date: [TimerEngine.Record]] {
        Dictionary(grouping: records.reversed()) { Calendar.current.startOfDay(for: $0.end) }
    }

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            Text("历史记录")
                .font(.system(size: 21, weight: .semibold, design: .serif))
                .padding(.bottom, 18)
            if records.isEmpty {
                Text("暂无记录")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 12)
            }
            ForEach(days.keys.sorted(by: >), id: \.self) { day in
                let entries = days[day] ?? []
                HStack {
                    Text(Calendar.current.isDateInToday(day) ? "今天" : day.formatted(date: .abbreviated, time: .omitted))
                    Spacer()
                    Text("合计 " + entries.reduce(0) { $0 + $1.totalSeconds }.clockText)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.vertical, 10)
                ForEach(entries) { record in
                    Divider()
                    HStack {
                        Text(record.end.formatted(date: .omitted, time: .shortened))
                        Spacer()
                        Text(record.totalSeconds.clockText)
                            .fontWeight(.medium)
                    }
                    .monospacedDigit()
                    .padding(.vertical, 14)
                }
            }
        }
    }
}
