import SwiftUI

struct Settings: View {
    @ObservedObject var store: FocusStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    private var timer: TimerEngine { store.timer }

    private func binding<Value>(_ key: WritableKeyPath<TimerEngine, Value>) -> Binding<Value> {
        Binding(get: { store.timer[keyPath: key] }, set: { value in
            store.change { $0[keyPath: key] = value }
        })
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    minutes("专注", \.focusMinutes, 1...120)
                    minutes("短休息", \.shortMinutes, 1...30)
                    minutes("长休息", \.longMinutes, 1...60)
                    Stepper("每 \(timer.interval) 轮长休息一次", value: binding(\.interval), in: 2...8)
                } header: {
                    Text("时长与间隔")
                } footer: {
                    Text("进行中的计时保留原时长。")
                }
                Section {
                    Toggle("自动开始休息", isOn: binding(\.autoBreak))
                    Toggle("自动开始专注", isOn: binding(\.autoFocus))
                    Stepper("每日目标  \(timer.goal) 轮", value: binding(\.goal), in: 1...16)
                } footer: {
                    Text("长时间离开时，最多自动计时一个完整周期。")
                }
                Section("提醒") {
                    Toggle("后台通知", isOn: Binding(get: { timer.notifications }, set: { on in
                        if on { store.enableNotifications() }
                        else { store.change { $0.notifications = false } }
                    }))
                    Toggle("结束提示音", isOn: binding(\.sound))
                    Toggle("计时中保持亮屏", isOn: binding(\.keepAwake))
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("完成") { dismiss() } }
            .alert("请检查通知权限", isPresented: $store.notificationError) {
                Button("打开系统设置") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                Button("取消", role: .cancel) {}
            }
        }
    }

    private func minutes(_ title: String, _ key: WritableKeyPath<TimerEngine, Int>, _ range: ClosedRange<Int>) -> some View {
        Picker(title, selection: Binding(get: { timer[keyPath: key] }, set: { value in
            store.change { timer in
                timer[keyPath: key] = value
                if !timer.isRunning && timer.remaining == timer.duration { timer.reset() }
            }
        })) {
            ForEach(range, id: \.self) { Text("\($0) 分钟").tag($0) }
        }
    }
}

struct Labels: View {
    @ObservedObject var store: FocusStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    private var clean: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            List {
                HStack {
                    TextField("新标签", text: $name)
                        .onSubmit(add)
                    Button("添加", action: add).disabled(clean.isEmpty || clean.count > 20)
                }
                .buttonStyle(.borderless)
                row("无标签", value: "")
                ForEach(store.timer.labels, id: \.self) { label in
                    row(label, value: label)
                        .swipeActions {
                            Button("删除", role: .destructive) {
                                store.change { timer in
                                    timer.labels.removeAll { $0 == label }
                                    if timer.label == label { timer.label = "" }
                                }
                            }
                        }
                }
            }
            .navigationTitle("专注标签")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("完成") { dismiss() } }
        }
    }

    private func add() {
        guard !clean.isEmpty, clean.count <= 20 else { return }
        store.change { timer in
            if !timer.labels.contains(clean) { timer.labels.append(clean) }
            timer.label = clean
        }
        dismiss()
    }

    private func row(_ title: String, value: String) -> some View {
        Button {
            store.change { $0.label = value }
            dismiss()
        } label: {
            HStack {
                Text(title).foregroundStyle(.primary)
                Spacer()
                if store.timer.label == value { Image(systemName: "checkmark") }
            }
            .contentShape(Rectangle())
        }
    }
}

struct History: View {
    @ObservedObject var store: FocusStore
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Date?
    @State private var deletion: TimerEngine.Record?
    private var calendar: Calendar { .current }
    private var days: [Date] {
        let today = calendar.startOfDay(for: Date())
        return (0..<7).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
    }
    private var records: [TimerEngine.Record] {
        store.timer.records.reversed().filter { record in
            guard let selected else { return true }
            return calendar.isDate(record.end, inSameDayAs: selected)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    chart
                } header: {
                    Text("最近七天 · 点选日期查看记录")
                }
                Section {
                    if records.isEmpty {
                        Text("完成一轮专注后，记录会显示在这里。")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(records) { record in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.label.isEmpty ? "专注" : record.label)
                                Text(record.end.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(record.minutes) 分钟").monospacedDigit()
                        }
                        .swipeActions {
                            Button("删除", role: .destructive) { deletion = record }
                        }
                    }
                } header: {
                    HStack {
                        Text(selected == nil ? "全部记录" : "当日记录")
                        Spacer()
                        Text("\(records.count) 轮 · \(records.reduce(0) { $0 + $1.minutes }) 分钟")
                    }
                }
            }
            .navigationTitle("专注记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("完成") { dismiss() } }
            .alert(item: $deletion) { record in
                Alert(title: Text("删除这条记录？"), primaryButton: .destructive(Text("删除")) {
                    store.change { $0.records.removeAll { $0.id == record.id } }
                }, secondaryButton: .cancel(Text("取消")))
            }
        }
    }

    private var chart: some View {
        let totals = Dictionary(grouping: store.timer.records) { calendar.startOfDay(for: $0.end) }
            .mapValues { $0.reduce(0) { $0 + $1.minutes } }
        let maximum = max(1, days.map { totals[$0] ?? 0 }.max() ?? 0)
        return HStack(spacing: 3) {
            ForEach(days, id: \.self) { day in
                let minutes = totals[day] ?? 0
                Button {
                    selected = selected == day ? nil : day
                } label: {
                    VStack(spacing: 6) {
                        Text("\(minutes)").font(.caption2).minimumScaleFactor(0.65)
                        Capsule()
                            .fill(minutes == 0 ? Color.secondary.opacity(0.2) : Color.teal)
                            .frame(width: 15, height: max(5, 85 * CGFloat(minutes) / CGFloat(maximum)))
                            .frame(height: 85, alignment: .bottom)
                        Text(day.formatted(.dateTime.day())).font(.caption)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(selected == day ? Color.teal.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 10))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(day.formatted(date: .abbreviated, time: .omitted))，\(minutes) 分钟")
            }
        }
    }
}
