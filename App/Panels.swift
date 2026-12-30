import SwiftUI

struct StudyCurve: View {
    let days: [TimerEngine.Day]
    @State private var selection: Date?
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        if let selected = days.first(where: { $0.id == selection }) ?? days.last {
            VStack(spacing: 12) {
                HStack {
                    Text(selected.id, format: .dateTime.month(.abbreviated).day())
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(selected.seconds.clockText).fontWeight(.medium).monospacedDigit()
                }
                .font(.subheadline)
                .accessibilityElement(children: .combine)
                GeometryReader { geometry in
                    let step = geometry.size.width / CGFloat(days.count)
                    VStack(spacing: 6) {
                        Canvas { context, size in
                            let peak = max(1, days.map(\.seconds).max() ?? 0)
                            let points = days.enumerated().map { index, day in
                                let x = (CGFloat(index) + 0.5) * step
                                let height = CGFloat(day.seconds) / CGFloat(peak)
                                return CGPoint(x: direction == .rightToLeft ? size.width - x : x,
                                               y: size.height - 6 - height * (size.height - 12))
                            }
                            var line = Path()
                            line.move(to: points[0])
                            for index in points.indices.dropFirst() {
                                let a = points[index - 1], b = points[index]
                                let middle = (a.x + b.x) / 2
                                line.addCurve(to: b, control1: CGPoint(x: middle, y: a.y),
                                              control2: CGPoint(x: middle, y: b.y))
                            }
                            context.stroke(line, with: .foreground, lineWidth: 2)
                            for (index, point) in points.enumerated() {
                                let radius: CGFloat = days[index].id == selected.id ? 5 : 2.5
                                let marker = CGRect(x: point.x - radius, y: point.y - radius,
                                                    width: radius * 2, height: radius * 2)
                                context.fill(Path(ellipseIn: marker), with: .foreground)
                            }
                        }
                        .frame(height: 94)
                        HStack(spacing: 0) {
                            ForEach(days) { day in
                                Text(day.id, format: .dateTime.day())
                                    .font(.caption)
                                    .foregroundStyle(day.id == selected.id ? Color.primary : Color.secondary)
                                    .frame(maxWidth: .infinity)
                                    .accessibilityLabel(Text(day.id, format: .dateTime.month().day()))
                                    .accessibilityValue(day.seconds.clockText)
                            }
                        }
                    }
                    .contentShape(Rectangle())
                    .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { value in
                        guard step > 0 else { return }
                        let x = direction == .rightToLeft ? geometry.size.width - value.location.x : value.location.x
                        let index = min(days.count - 1, max(0, Int(x / step)))
                        selection = days[index].id
                    })
                }
                .frame(height: 122)
            }
        }
    }
}

struct History: View {
    let days: [TimerEngine.Day]

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            Text("历史记录")
                .font(.system(size: 21, weight: .semibold, design: .serif))
                .padding(.bottom, 18)
            if days.isEmpty {
                Text("暂无记录")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 12)
            }
            ForEach(days) { day in
                HStack {
                    if Calendar.current.isDateInToday(day.id) {
                        Text("今天")
                    } else {
                        Text(day.id, format: .dateTime.year().month().day())
                    }
                    Spacer()
                    Text("合计") + Text(" " + day.seconds.clockText)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.vertical, 10)
                ForEach(day.records) { record in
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
