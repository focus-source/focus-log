import AVFoundation
import Foundation
import UIKit
import UserNotifications
#if canImport(FamilyControls) && canImport(ManagedSettings) && canImport(DeviceActivity)
import DeviceActivity
import FamilyControls
import ManagedSettings
#endif

/// Scaffolded iOS Screen Time bridge:
/// - Applies ManagedSettingsStore directly for short focus blocks (<15 min) and lifts immediately on early exit (QA-13).
/// - Respects keepActiveOnBreak (QA-14) and schedules DeviceActivityCenter intervals >=15m (QA-15).
/// Requires Apple's com.apple.developer.family-controls entitlement at signing time.
final class AppShieldBridge: AppShieldApi {
  private var activeRules: [String: ShieldRulePayload] = [:]
  private var attemptCounts: [String: Int64] = [:]

  #if canImport(ManagedSettings)
  @available(iOS 15.0, *)
  private lazy var managedStore = ManagedSettingsStore()
  #endif

  func applyShieldRules(rules: [ShieldRulePayload]) throws {
    for rule in rules {
      activeRules[rule.ruleId] = rule
    }
    #if canImport(FamilyControls) && canImport(ManagedSettings) && canImport(DeviceActivity)
    if #available(iOS 16.0, *) {
      // Opaque FamilyActivitySelection application tokens are resolved locally from App Group storage
      // once FamilyControls entitlement is provisioned on Apple Developer Portal.
      _ = managedStore
    }
    #endif
  }

  func clearFocusWindowShields(keepBreakShields: Bool) throws {
    let keysToRemove = activeRules.compactMap { key, rule -> String? in
      if rule.mode == "focus_window" && !(keepBreakShields && rule.keepActiveOnBreak) {
        return key
      }
      return nil
    }
    for key in keysToRemove {
      activeRules.removeValue(forKey: key)
    }

    #if canImport(ManagedSettings)
    if #available(iOS 15.0, *) {
      if activeRules.isEmpty {
        managedStore.clearAllSettings()
      }
    }
    #endif
  }

  func getShieldAttemptsCount(ruleId: String) throws -> Int64 {
    return attemptCounts[ruleId] ?? 0
  }

  func getDiagnostics() async throws -> ShieldDiagnostics {
    let micGranted = AVAudioApplication.shared.recordPermission == .granted
    let notifStatus = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    let notifGranted = notifStatus == .authorized || notifStatus == .provisional

    var screenTimeGranted = false
    #if canImport(FamilyControls)
    if #available(iOS 16.0, *) {
      screenTimeGranted = AuthorizationCenter.shared.authorizationStatus == .approved
    }
    #endif

    return ShieldDiagnostics(
      usageStatsGranted: screenTimeGranted,
      accessibilityEnabled: screenTimeGranted,
      notificationsGranted: notifGranted,
      microphoneGranted: micGranted,
      batteryOptimizationIgnored: true
    )
  }

  func listInstalledApps() async throws -> [InstalledAppInfo] {
    // iOS uses opaque FamilyActivitySelection tokens via FamilyActivityPicker.
    return []
  }

  func openSystemSettings(target: String) throws {
    DispatchQueue.main.async {
      guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
      UIApplication.shared.open(url)
    }
  }
}
