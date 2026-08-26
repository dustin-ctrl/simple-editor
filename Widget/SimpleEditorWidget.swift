import SwiftUI
import WidgetKit

private struct QuickMemoEntry: TimelineEntry {
    let date: Date
}

private struct QuickMemoProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuickMemoEntry {
        QuickMemoEntry(date: Date())
    }

    func getSnapshot(
        in context: Context,
        completion: @escaping (QuickMemoEntry) -> Void
    ) {
        completion(QuickMemoEntry(date: Date()))
    }

    func getTimeline(
        in context: Context,
        completion: @escaping (Timeline<QuickMemoEntry>) -> Void
    ) {
        completion(Timeline(entries: [QuickMemoEntry(date: Date())], policy: .never))
    }
}

private struct QuickMemoWidgetView: View {
    let entry: QuickMemoEntry

    var body: some View {
        Link(destination: URL(string: "simple-editor://new")!) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "doc.text")
                        .font(.system(size: 22, weight: .medium))
                    Spacer()
                    Text("TXT")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                }

                Spacer()

                Text("すぐにメモ")
                    .font(.system(size: 17, weight: .bold, design: .monospaced))

                Label("新しいメモ", systemImage: "square.and.pencil")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .padding(.horizontal, 10)
                    .frame(height: 30)
                    .frame(maxWidth: .infinity)
                    .background(.primary.opacity(0.10), in: RoundedRectangle(cornerRadius: 5))
                    .overlay {
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(.primary.opacity(0.35), lineWidth: 1)
                    }
            }
            .foregroundStyle(.primary)
            .padding(2)
        }
        .buttonStyle(.plain)
        .containerBackground(for: .widget) {
            Color(nsColor: .windowBackgroundColor)
        }
    }
}

@main
struct SimpleEditorWidget: Widget {
    let kind = "SimpleEditorQuickMemo"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuickMemoProvider()) { entry in
            QuickMemoWidgetView(entry: entry)
        }
        .configurationDisplayName("Simple Editor")
        .description("クリックして、すぐに新しいメモを書き始めます。")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
