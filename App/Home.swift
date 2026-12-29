import SwiftUI

struct Home: View {
    @ObservedObject var store: FocusStore
    @Environment(\.colorScheme) private var scheme
    @State private var sheet: Panel?
    @State private var confirm: Action?
    private var timer: TimerEngine { store.timer }
    private var color: Color { timer.phase.color }
    private var idle: Bool { timer.idle }
    private var today: Int {
        timer.records.filter { Calendar.current.isDateInToday($0.end) }.count
    }

    enum Panel: String, Identifiable {
        case history, settings, labels
        var id: String { rawValue }
    }

    enum Action: String, Identifiable {
        case reset = "重新计时"
        case skip = "跳过休息"
        var id: String { rawValue }
    }

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width - 48, geo.size.height * 0.49, geo.size.height - 316)
            VStack(spacing: 0) {
                HStack {
                    icon("chart.bar.xaxis", "专注记录") { sheet = .history }
                    Spacer()
                    Text("浅葱").font(.headline).tracking(4)
                    Spacer()
                    icon("gearshape", "设置") { sheet = .settings }
                }
                .padding(.top, 8)

                Spacer(minLength: 10)
                Menu {
                    ForEach(TimerEngine.Phase.allCases, id: \.self) { phase in
                        Button(phase.title) { store.change { $0.apply(phase: phase) } }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(timer.phase.title).font(.headline)
                        Image(systemName: "chevron.down").font(.caption.bold()).opacity(0.6)
                    }
                    .foregroundStyle(idle ? color : Color.primary)
                    .frame(height: 44)
                }
                .disabled(!idle)

                Spacer(minLength: 6)
                ZStack {
                    Dial(progress: timer.progress, color: color)
                    VStack(spacing: 10) {
                        Text(timer.displaySeconds.clockText)
                            .font(.system(size: size * 0.235, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .tracking(-2)
                            .minimumScaleFactor(0.7)
                            .accessibilityLabel((timer.phase == .focus ? "已专注 " : "剩余 ") + timer.displaySeconds.clockText)
                        Text(status)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(width: size * 0.8)
                }
                .frame(width: size, height: size)

                Spacer(minLength: 6)
                if timer.phase == .focus {
                    Button { sheet = .labels } label: {
                        Label(timer.label.isEmpty ? "添加标签" : timer.label, systemImage: "tag")
                            .font(.subheadline)
                            .lineLimit(1)
                            .padding(.horizontal, 16)
                            .frame(height: 40)
                            .background(.primary.opacity(0.055), in: Capsule())
                    }
                    .foregroundStyle(.secondary)
                } else {
                    Label("接下来专注", systemImage: "leaf")
                        .font(.subheadline).foregroundStyle(.secondary).frame(height: 40)
                }

                Spacer(minLength: 12)
                HStack(spacing: 16) {
                    icon("arrow.counterclockwise", "重新计时") { confirm = .reset }
                        .disabled(idle).opacity(idle ? 0.35 : 1)
                    Button {
                        store.change { timer in
                            if timer.isRunning { timer.pause(Date()) }
                            else { timer.start(Date()) }
                        }
                    } label: {
                        Label(timer.isRunning ? "暂停" : idle ? "开始" : "继续",
                              systemImage: timer.isRunning ? "pause.fill" : "play.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: 200, minHeight: 60)
                            .background(color, in: Capsule())
                    }
                    .sensoryFeedback(.impact(weight: .light), trigger: timer.isRunning)
                    if timer.phase == .focus {
                        Button("结束") { store.change { $0.finish(Date()) } }
                            .font(.body.weight(.medium))
                            .foregroundStyle(.primary)
                            .frame(width: 48, height: 48)
                            .contentShape(Rectangle())
                            .disabled(idle)
                    } else {
                        icon("forward.end.fill", "跳过休息") {
                            if idle { store.change { $0.skip() } }
                            else { confirm = .skip }
                        }
                    }
                }
                Spacer(minLength: 12)
                Button { sheet = .history } label: {
                    VStack(spacing: 10) {
                        HStack(spacing: 7) {
                            ForEach(0..<timer.goal, id: \.self) { index in
                                Capsule().fill(index < today ? color : Color.secondary.opacity(0.18))
                                    .frame(width: min(24, 230 / CGFloat(timer.goal)), height: 6)
                            }
                        }
                        Text("今日专注  \(today) / \(timer.goal) 轮")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    .frame(minHeight: 44)
                }
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background((scheme == .dark ? Color(white: 0.09) : Color(red: 0.975, green: 0.979, blue: 0.961)).ignoresSafeArea())
        .sheet(item: $sheet) { panel in
            switch panel {
            case .history: History(store: store)
            case .settings: Settings(store: store)
            case .labels: Labels(store: store).presentationDetents([.medium, .large])
            }
        }
        .alert(item: $confirm) { action in
            Alert(title: Text(action.rawValue + "？"),
                  message: Text("当前进度会清零。"),
                  primaryButton: .destructive(Text(action.rawValue)) {
                      store.change { timer in
                          if action == .reset { timer.reset() }
                          else { timer.skip() }
                      }
                  }, secondaryButton: .cancel(Text("取消")))
        }
        .alert("无法读取或保存记录", isPresented: $store.storageError) {
            Button("知道了", role: .cancel) {}
        }
    }

    private var status: String {
        if timer.phase == .focus && timer.isRunning { return "专注中" }
        if let end = timer.deadline {
            return end.formatted(date: .omitted, time: .shortened) + " 结束"
        }
        if !idle { return "已暂停" }
        return timer.phase == .focus ? "第 \(timer.cycle + 1) 轮" : "休息时间"
    }

    private func icon(_ name: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: name)
                .font(.system(size: 19, weight: .medium))
                .frame(width: 48, height: 48)
                .contentShape(Circle())
                .foregroundStyle(.primary)
        }
        .accessibilityLabel(label)
    }
}

extension Int {
    var clockText: String {
        if self >= 3600 {
            return String(format: "%d:%02d:%02d", self / 3600, self / 60 % 60, self % 60)
        }
        return String(format: "%02d:%02d", self / 60, self % 60)
    }
}

private struct Dial: View {
    let progress: Double
    let color: Color

    var body: some View {
        Canvas { context, size in
            let radius = size.width / 2
            let center = CGPoint(x: radius, y: radius)
            var track = Path()
            var active = Path()
            for step in 0..<120 {
                let angle = Double(step) * .pi / 60 - .pi / 2
                let inner = radius - (step.isMultiple(of: 5) ? 17 : 9)
                var mark = Path()
                mark.move(to: CGPoint(x: center.x + inner * cos(angle), y: center.y + inner * sin(angle)))
                mark.addLine(to: CGPoint(x: center.x + (radius - 2) * cos(angle), y: center.y + (radius - 2) * sin(angle)))
                if Double(step) / 120 < progress { active.addPath(mark) }
                else { track.addPath(mark) }
            }
            let stroke = StrokeStyle(lineWidth: 2, lineCap: .round)
            context.stroke(track, with: .color(.secondary.opacity(0.18)), style: stroke)
            context.stroke(active, with: .color(color), style: stroke)
        }
        .accessibilityHidden(true)
    }
}
