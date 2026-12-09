package com.focuslog.focus_log.shield

import android.Manifest
import android.accessibilityservice.AccessibilityServiceInfo
import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import android.view.accessibility.AccessibilityManager
import androidx.core.content.ContextCompat
import com.focuslog.focus_log.AppShieldApi
import com.focuslog.focus_log.InstalledAppInfo
import com.focuslog.focus_log.NativeBridgeCallbackApi
import com.focuslog.focus_log.ShieldDiagnostics
import com.focuslog.focus_log.ShieldRulePayload
import java.util.concurrent.ConcurrentHashMap
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject

/**
 * Manages active focus-window and scheduled-interval app shield rules (QA-14, QA-15)
 * plus OS permission diagnostics for UsageStats, Accessibility, Notifications, Mic, and Battery.
 */
class AppShieldManager(
  private val context: Context,
  private val callbackApi: NativeBridgeCallbackApi? = null,
) : AppShieldApi {

  companion object {
    private const val PREFS_NAME = "focus_log_shields"
    private const val KEY_RULES_JSON = "active_rules_json"
    private const val KEY_ATTEMPTS_PREFIX = "attempts_"

    private val activeRules = ConcurrentHashMap<String, ShieldRulePayload>()

    @Volatile
    private var activeCallbackApi: NativeBridgeCallbackApi? = null

    fun matchActiveRule(context: Context, packageName: String): ShieldRulePayload? {
      ensureLoaded(context)
      val nowMs = System.currentTimeMillis()
      val expiredIds = mutableListOf<String>()

      var matched: ShieldRulePayload? = null
      for ((ruleId, rule) in activeRules) {
        val endsAt = rule.endsAtEpochMs
        if (endsAt != null && nowMs >= endsAt) {
          expiredIds.add(ruleId)
          continue
        }
        if (rule.packageTokens.any { it.equals(packageName, ignoreCase = true) }) {
          matched = rule
          break
        }
      }

      if (expiredIds.isNotEmpty()) {
        for (id in expiredIds) {
          activeRules.remove(id)
        }
        persistRules(context)
      }

      return matched
    }

    fun recordBlockedAttempt(context: Context, packageName: String, ruleId: String) {
      val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
      val key = "$KEY_ATTEMPTS_PREFIX$ruleId"
      val next = prefs.getLong(key, 0L) + 1L
      prefs.edit().putLong(key, next).apply()

      val api = activeCallbackApi
      if (api != null) {
        CoroutineScope(Dispatchers.Main).launch {
          try {
            api.onShieldAttemptBlocked(packageName, ruleId)
          } catch (_: Throwable) {
            // Engine detached.
          }
        }
      }
    }

    private fun ensureLoaded(context: Context) {
      if (activeRules.isNotEmpty()) {
        return
      }
      val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
      val raw = prefs.getString(KEY_RULES_JSON, null) ?: return
      try {
        val arr = JSONArray(raw)
        for (i in 0 until arr.length()) {
          val obj = arr.getJSONObject(i)
          val tokensArr = obj.optJSONArray("packageTokens") ?: JSONArray()
          val tokens = mutableListOf<String>()
          for (j in 0 until tokensArr.length()) {
            tokens.add(tokensArr.getString(j))
          }
          val endsAt = if (obj.has("endsAtEpochMs") && !obj.isNull("endsAtEpochMs")) {
            obj.getLong("endsAtEpochMs")
          } else {
            null
          }
          val rule = ShieldRulePayload(
            ruleId = obj.getString("ruleId"),
            label = obj.getString("label"),
            packageTokens = tokens,
            mode = obj.getString("mode"),
            keepActiveOnBreak = obj.getBoolean("keepActiveOnBreak"),
            endsAtEpochMs = endsAt,
          )
          activeRules[rule.ruleId] = rule
        }
      } catch (_: Throwable) {
        // Ignore malformed persisted rules.
      }
    }

    private fun persistRules(context: Context) {
      val arr = JSONArray()
      for (rule in activeRules.values) {
        val obj = JSONObject().apply {
          put("ruleId", rule.ruleId)
          put("label", rule.label)
          put("packageTokens", JSONArray(rule.packageTokens))
          put("mode", rule.mode)
          put("keepActiveOnBreak", rule.keepActiveOnBreak)
          if (rule.endsAtEpochMs != null) {
            put("endsAtEpochMs", rule.endsAtEpochMs)
          } else {
            put("endsAtEpochMs", JSONObject.NULL)
          }
        }
        arr.put(obj)
      }
      context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        .edit()
        .putString(KEY_RULES_JSON, arr.toString())
        .apply()
    }
  }

  init {
    activeCallbackApi = callbackApi
    ensureLoaded(context)
  }

  override fun applyShieldRules(rules: List<ShieldRulePayload>) {
    for (rule in rules) {
      activeRules[rule.ruleId] = rule
    }
    persistRules(context)
  }

  override fun clearFocusWindowShields(keepBreakShields: Boolean) {
    val toRemove = mutableListOf<String>()
    for ((ruleId, rule) in activeRules) {
      if (rule.mode == "focus_window" && !(keepBreakShields && rule.keepActiveOnBreak)) {
        toRemove.add(ruleId)
      }
    }
    for (id in toRemove) {
      activeRules.remove(id)
    }
    persistRules(context)
  }

  override fun getShieldAttemptsCount(ruleId: String): Long {
    val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    return prefs.getLong("$KEY_ATTEMPTS_PREFIX$ruleId", 0L)
  }

  override suspend fun getDiagnostics(): ShieldDiagnostics {
    val usageGranted = checkUsageStatsGranted()
    val accessibilityEnabled = checkAccessibilityEnabled()
    val notificationsGranted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      ContextCompat.checkSelfPermission(
        context,
        Manifest.permission.POST_NOTIFICATIONS,
      ) == PackageManager.PERMISSION_GRANTED
    } else {
      true
    }
    val microphoneGranted = ContextCompat.checkSelfPermission(
      context,
      Manifest.permission.RECORD_AUDIO,
    ) == PackageManager.PERMISSION_GRANTED
    val powerManager = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
    val batteryIgnored = powerManager?.isIgnoringBatteryOptimizations(context.packageName) ?: false

    return ShieldDiagnostics(
      usageStatsGranted = usageGranted,
      accessibilityEnabled = accessibilityEnabled,
      notificationsGranted = notificationsGranted,
      microphoneGranted = microphoneGranted,
      batteryOptimizationIgnored = batteryIgnored,
    )
  }

  override suspend fun listInstalledApps(): List<InstalledAppInfo> {
    val pm = context.packageManager
    val launcherIntent = Intent(Intent.ACTION_MAIN).apply {
      addCategory(Intent.CATEGORY_LAUNCHER)
    }
    val resolved = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      pm.queryIntentActivities(launcherIntent, PackageManager.ResolveInfoFlags.of(0L))
    } else {
      @Suppress("DEPRECATION")
      pm.queryIntentActivities(launcherIntent, 0)
    }

    val seen = LinkedHashMap<String, InstalledAppInfo>()
    for (info in resolved) {
      val activityInfo = info.activityInfo ?: continue
      val pkg = activityInfo.packageName ?: continue
      if (pkg == context.packageName || seen.containsKey(pkg)) {
        continue
      }
      val label = info.loadLabel(pm)?.toString()?.trim().takeUnless { it.isNullOrEmpty() } ?: pkg
      val isSystem = (activityInfo.applicationInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0
      seen[pkg] = InstalledAppInfo(
        packageName = pkg,
        displayName = label,
        isSystemApp = isSystem,
      )
    }

    return seen.values.sortedWith(
      compareBy<InstalledAppInfo> { it.isSystemApp }.thenBy { it.displayName.lowercase() },
    )
  }

  override fun openSystemSettings(target: String) {
    val intent = when (target) {
      "usage_access" -> Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
      "accessibility" -> Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
      "notifications" -> Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
        putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
      }
      "battery" -> Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
      else -> Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
        data = Uri.fromParts("package", context.packageName, null)
      }
    }.apply {
      addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    }
    context.startActivity(intent)
  }

  private fun checkUsageStatsGranted(): Boolean {
    val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager ?: return false
    val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
      appOps.unsafeCheckOpNoThrow(
        AppOpsManager.OPSTR_GET_USAGE_STATS,
        Process.myUid(),
        context.packageName,
      )
    } else {
      @Suppress("DEPRECATION")
      appOps.checkOpNoThrow(
        AppOpsManager.OPSTR_GET_USAGE_STATS,
        Process.myUid(),
        context.packageName,
      )
    }
    return mode == AppOpsManager.MODE_ALLOWED
  }

  private fun checkAccessibilityEnabled(): Boolean {
    val am = context.getSystemService(Context.ACCESSIBILITY_SERVICE) as? AccessibilityManager
      ?: return false
    val enabledServices =
      am.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_GENERIC)
    return enabledServices.any {
      it.resolveInfo?.serviceInfo?.packageName == context.packageName
    }
  }
}
