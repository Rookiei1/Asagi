import SwiftUI

struct Home: View {
    @ObservedObject var store: StudyStore
    @Environment(\.calendar) private var calendar
    @State private var today = Date()

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                GeometryReader { geometry in
                    Image("Landscape")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height, alignment: .leading)
                        .clipped()
                        .accessibilityHidden(true)
                }
                .frame(height: 178)

                VStack(spacing: 0) {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(store.timer.elapsed(at: context.date).clockText)
                            .font(.system(size: 62, weight: .light))
                            .monospacedDigit()
                            .tracking(-2)
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                            .accessibilityLabel("学习时长")
                            .accessibilityValue(store.timer.elapsed(at: context.date).clockText)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 32)

                    Button(action: store.toggle) {
                        Text(store.timer.isRunning ? "结束并保存" : "开始学习")
                            .font(.system(size: 17, weight: .medium))
                            .tracking(2)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.horizontal, 10)
                            .foregroundStyle(Color(uiColor: .systemBackground))
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(Color.primary, in: RoundedRectangle(cornerRadius: 9))
                    }
                    .buttonStyle(.plain)

                    if let error = store.error {
                        Text(error).font(.footnote).padding(.top, 12)
                    }

                    let days = TimerEngine.history(store.timer.records, calendar: calendar)
                    StudyCurve(days: TimerEngine.week(endingAt: today, in: days, calendar: calendar))
                        .padding(.top, 36)
                    History(days: days.values.sorted { $0.id > $1.id })
                        .padding(.top, 32)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 28)
            }
        }
        .background(Color(uiColor: .systemBackground))
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in today = Date() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in today = Date() }
    }
}

extension Int {
    var clockText: String {
        String(format: "%02ld:%02ld:%02ld", locale: Locale.current, self / 3600, self / 60 % 60, self % 60)
    }
}
