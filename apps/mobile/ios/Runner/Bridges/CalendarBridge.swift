import EventKit
import Foundation

/// Reads upcoming non-all-day calendar events via EventKit (QA-06).
final class CalendarBridge: CalendarApi {
  private let store = EKEventStore()
  private let isoFormatter = ISO8601DateFormatter()

  func listUpcomingEvents(
    startEpochMs: Int64,
    endEpochMs: Int64
  ) async throws -> [CalendarEventPayload] {
    let status = EKEventStore.authorizationStatus(for: .event)
    let authorized: Bool
    if #available(iOS 17.0, *) {
      authorized = status == .fullAccess || status == .authorized
    } else {
      authorized = status == .authorized
    }
    guard authorized, endEpochMs > startEpochMs else {
      return []
    }

    let startDate = Date(timeIntervalSince1970: Double(startEpochMs) / 1000.0)
    let endDate = Date(timeIntervalSince1970: Double(endEpochMs) / 1000.0)
    let predicate = store.predicateForEvents(withStart: startDate, end: endDate, calendars: nil)
    return store.events(matching: predicate)
      .filter { !$0.isAllDay }
      .map { event in
        CalendarEventPayload(
          title: event.title ?? "Calendar event",
          startsAtIso: isoFormatter.string(from: event.startDate),
          endsAtIso: isoFormatter.string(from: event.endDate)
        )
      }
  }
}
