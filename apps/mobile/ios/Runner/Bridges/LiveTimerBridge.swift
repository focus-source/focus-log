import Foundation
#if canImport(ActivityKit)
import ActivityKit
#endif

#if canImport(ActivityKit)
@available(iOS 16.2, *)
struct FocusTimerAttributes: ActivityAttributes {
  public struct ContentState: Codable, Hashable {
    var remainingSec: Int64
    var isPaused: Bool
    var shieldsActive: Bool
    var isBreak: Bool
  }

  var windowId: String
  var objective: String
  var cognitiveLoadLabel: String
}
#endif

/// ActivityKit Live Activity bridge for lock-screen focus countdown & interruption trigger (QA-07).
final class LiveTimerBridge: LiveTimerApi {
  #if canImport(ActivityKit)
  private var activeActivity: Any?
  #endif

  func startOrUpdateTimer(state: LiveTimerState) throws {
    #if canImport(ActivityKit)
    if #available(iOS 16.2, *) {
      guard ActivityAuthorizationInfo().areActivitiesEnabled else {
        return
      }
      let contentState = FocusTimerAttributes.ContentState(
        remainingSec: state.remainingSec,
        isPaused: state.isPaused,
        shieldsActive: state.shieldsActive,
        isBreak: state.isBreak
      )
      if let activity = activeActivity as? Activity<FocusTimerAttributes> {
        Task {
          await activity.update(ActivityContent(state: contentState, staleDate: nil))
        }
      } else {
        let attributes = FocusTimerAttributes(
          windowId: state.windowId,
          objective: state.objective,
          cognitiveLoadLabel: state.cognitiveLoadLabel
        )
        let activity = try Activity.request(
          attributes: attributes,
          content: ActivityContent(state: contentState, staleDate: nil),
          pushType: nil
        )
        activeActivity = activity
      }
    }
    #endif
  }

  func endTimer() throws {
    #if canImport(ActivityKit)
    if #available(iOS 16.2, *),
       let activity = activeActivity as? Activity<FocusTimerAttributes> {
      Task {
        await activity.end(nil, dismissalPolicy: .immediate)
      }
      activeActivity = nil
    }
    #endif
  }
}
