import WidgetKit
import SwiftUI
import SwiftData

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), pendingMeds: 2)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), pendingMeds: 2)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        // In a real app with App Groups, you would read shared data (UserDefaults or SwiftData with custom model container)
        // Here we simulate the logic
        let entry = SimpleEntry(date: Date(), pendingMeds: 2)
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let pendingMeds: Int
}

struct MediRemindWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading) {
            Text("MediRemind")
                .font(.headline)
                .foregroundColor(.blue)
            
            Text("\(entry.pendingMeds) meds pending")
                .font(.title2)
                .bold()
        }
        .padding()
    }
}

//@main
struct MediRemindWidget: Widget {
    let kind: String = "MediRemindWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            MediRemindWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("MediRemind Widget")
        .description("Shows your pending medications for today.")
    }
}
