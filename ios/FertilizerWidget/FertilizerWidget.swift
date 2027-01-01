import Foundation
import SwiftUI
import WidgetKit

private struct Schedule: Decodable {
    struct Day: Decodable {
        let date: String
        let statusText: String
        let heading: String?
        let lines: [String]
    }

    let tankName: String?
    let title: String
    let message: String?
    let staleMessage: String
    let scheduleUri: URL?
    let days: [Day]

    static func load() -> Schedule? {
        let defaults = UserDefaults(suiteName: "group.com.slawek.grelich.akwarium")
        guard let json = defaults?.string(forKey: "fertilizer_widget") else { return nil }
        do {
            return try JSONDecoder().decode(Schedule.self, from: Data(json.utf8))
        } catch {
            NSLog("FertilizerWidget: invalid snapshot: %@", error.localizedDescription)
            return nil
        }
    }
}

private struct Entry: TimelineEntry {
    let date: Date
    let title: String
    let status: String
    let heading: String?
    let lines: [String]
    let url: URL?
}

private let polish = Locale.preferredLanguages.first?.hasPrefix("pl") == true
private let widgetTitle = polish ? "Nawożenie" : "Fertilizing"

private struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: Date(), title: "Aquascape", status: polish ? "Do podania dziś: 2" : "Due today: 2",
              heading: nil, lines: ["Macro — 5 ml", "Micro — 2 ml"], url: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : entries()[0])
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: entries(), policy: .never))
    }

    private func entries() -> [Entry] {
        let now = Date()
        guard let schedule = Schedule.load() else {
            return [Entry(date: now, title: widgetTitle,
                          status: polish ? "Otwórz aplikację" : "Open the app",
                          heading: nil, lines: [], url: nil)]
        }

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let key = DateFormatter()
        key.locale = Locale(identifier: "en_US_POSIX")
        key.calendar = calendar
        key.timeZone = calendar.timeZone
        key.dateFormat = "yyyy-MM-dd"

        // Include the first uncovered midnight so old doses never carry over.
        var result: [Entry] = []
        var date = now
        for _ in 0...schedule.days.count {
            let today = key.string(from: date)
            let day = schedule.days.first { $0.date == today }
            result.append(Entry(
                date: date, title: schedule.tankName ?? schedule.title,
                status: day?.statusText ?? schedule.message ?? schedule.staleMessage,
                heading: day?.heading, lines: day?.lines ?? [], url: schedule.scheduleUri
            ))
            guard let next = calendar.dateInterval(of: .day, for: date)?.end,
                  let last = schedule.days.last, today <= last.date else { break }
            date = next
        }
        return result
    }
}

private struct ScheduleView: View {
    @Environment(\.widgetFamily) private var family
    let entry: Entry
    private let background = Color(red: 4/255, green: 11/255, blue: 18/255)
    private let accent = Color(red: 6/255, green: 182/255, blue: 212/255)

    var body: some View {
        if #available(iOS 17.0, *) {
            content.containerBackground(for: .widget) { background }
        } else {
            content.padding(12).background(background)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 5) {
                Image(systemName: "drop.fill").foregroundColor(accent)
                Text(entry.title).bold().lineLimit(1)
                Spacer(minLength: 0)
                if family == .systemMedium {
                    Text(widgetTitle).font(.caption).foregroundColor(accent)
                }
            }
            .font(.headline)
            Text(entry.status)
                .font(.subheadline.bold())
                .foregroundColor(accent)
                .lineLimit(entry.lines.isEmpty ? 3 : 1)
            if let heading = entry.heading {
                Text(heading).font(.caption).foregroundColor(.white.opacity(0.8)).lineLimit(1)
            }
            ForEach(entry.lines.indices, id: \.self) { index in
                Text(entry.lines[index])
                    .font(family == .systemSmall ? .caption : .subheadline)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
        .minimumScaleFactor(0.75)
        .foregroundColor(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .widgetURL(entry.url)
    }
}

@main
struct FertilizerWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "FertilizerWidget", provider: Provider()) { entry in
            ScheduleView(entry: entry)
        }
        .configurationDisplayName(Text(widgetTitle))
        .description(Text(polish ? "Dawki nawozów aktywnego zbiornika." : "Doses for the active tank."))
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
