package com.focuslog.focus_log.shield

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import com.focuslog.focus_log.MainActivity

/**
 * Intercepts foreground app transitions when user-configured focus or scheduled
 * block rules are active, returning the user to Focus Log cleanly (QA-14, QA-15).
 */
class FocusShieldAccessibilityService : AccessibilityService() {

  override fun onAccessibilityEvent(event: AccessibilityEvent?) {
    if (event?.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
      return
    }
    val pkg = event.packageName?.toString() ?: return
    if (pkg == packageName || pkg == "com.android.systemui") {
      return
    }

    val matchedRule = AppShieldManager.matchActiveRule(this, pkg) ?: return
    AppShieldManager.recordBlockedAttempt(this, pkg, matchedRule.ruleId)

    performGlobalAction(GLOBAL_ACTION_HOME)
    val returnIntent = Intent(this, MainActivity::class.java).apply {
      addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
      putExtra("shielded_package", pkg)
      putExtra("shielded_rule_id", matchedRule.ruleId)
    }
    startActivity(returnIntent)
  }

  override fun onInterrupt() {
    // No persistent stream held.
  }
}
