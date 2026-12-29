import SwiftUI

struct Home: View {
    @ObservedObject var store: StudyStore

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
                            .foregroundStyle(Color(uiColor: .systemBackground))
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(Color.primary, in: RoundedRectangle(cornerRadius: 9))
                    }
                    .buttonStyle(.plain)

                    if let error = store.error {
                        Text(error).font(.footnote).padding(.top, 12)
                    }

                    History(records: store.timer.records)
                        .padding(.top, 48)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 28)
            }
        }
        .background(Color(uiColor: .systemBackground))
    }
}

extension Int {
    var clockText: String {
        String(format: "%02ld:%02ld:%02ld", self / 3600, self / 60 % 60, self % 60)
    }
}
