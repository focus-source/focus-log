#!/usr/bin/env bash
set -euo pipefail

# Unified Android E2E runner for Focus Log (AVD, physical USB device, and CI).
# Usage:
#   ./apps/mobile/scripts/run_android_e2e.sh [--device <serial>] [--mode integration|patrol|adb-os|all] [--api-url <url>]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOBILE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
PACKAGE_ID="com.focuslog.focus_log"

DEVICE_ID=""
MODE="integration"
API_URL="${FOCUS_LOG_API_URL:-http://10.0.2.2:8787}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --device|-d)
      DEVICE_ID="$2"
      shift 2
      ;;
    --mode|-m)
      MODE="$2"
      shift 2
      ;;
    --api-url)
      API_URL="$2"
      shift 2
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

ADB_BIN="${ADB_BIN:-$(command -v adb || echo "$HOME/Android/Sdk/platform-tools/adb")}"
FLUTTER_BIN="${FLUTTER_BIN:-$(command -v flutter || echo "$HOME/Apps/Flutter/flutter/bin/flutter")}"

if [[ -z "${DEVICE_ID}" ]]; then
  DEVICE_ID="$("${ADB_BIN}" devices | awk 'NR>1 && $2=="device" {print $1; exit}')"
fi

if [[ -z "${DEVICE_ID}" ]]; then
  echo "ERROR: No connected Android emulator or USB device found via adb." >&2
  echo "Start an AVD or connect a USB device with USB debugging enabled." >&2
  exit 1
fi

echo "==> Target Android device: ${DEVICE_ID} (mode=${MODE}, api=${API_URL})"

grant_permissions() {
  echo "==> Pre-granting runtime permissions on ${DEVICE_ID}..."
  "${ADB_BIN}" -s "${DEVICE_ID}" shell pm grant "${PACKAGE_ID}" android.permission.RECORD_AUDIO 2>/dev/null || true
  "${ADB_BIN}" -s "${DEVICE_ID}" shell pm grant "${PACKAGE_ID}" android.permission.POST_NOTIFICATIONS 2>/dev/null || true
  "${ADB_BIN}" -s "${DEVICE_ID}" shell pm grant "${PACKAGE_ID}" android.permission.READ_CALENDAR 2>/dev/null || true
}

run_integration() {
  echo "==> Running Tier A Flutter integration_test..."
  cd "${MOBILE_DIR}"
  "${FLUTTER_BIN}" test integration_test/focus_log_e2e_test.dart \
    -d "${DEVICE_ID}" \
    --dart-define="FOCUS_LOG_API_URL=${API_URL}"
}

run_patrol() {
  if ! command -v patrol >/dev/null 2>&1; then
    echo "ERROR: patrol_cli is not installed. Install via: dart pub global activate patrol_cli" >&2
    exit 1
  fi
  echo "==> Running Tier B Patrol OS-level E2E suite..."
  cd "${MOBILE_DIR}"
  patrol test \
    --target patrol_test/os_flows_test.dart \
    --device "${DEVICE_ID}" \
    --dart-define="FOCUS_LOG_API_URL=${API_URL}"
}

run_adb_os_checks() {
  echo "==> Running Tier B ADB OS-surface verification (QA-07 / QA-14 / QA-15)..."
  grant_permissions
  # Enable FocusShieldAccessibilityService for shield verification if installed.
  local service_component="${PACKAGE_ID}/${PACKAGE_ID}.shield.FocusShieldAccessibilityService"
  "${ADB_BIN}" -s "${DEVICE_ID}" shell settings put secure enabled_accessibility_services "${service_component}" || true
  "${ADB_BIN}" -s "${DEVICE_ID}" shell settings put secure accessibility_enabled 1 || true
  echo "==> Enabled accessibility service: ${service_component}"
  "${ADB_BIN}" -s "${DEVICE_ID}" shell dumpsys activity services "${PACKAGE_ID}" | head -n 40 || true
}

trap 'echo "==> Capturing recent logcat tail for ${PACKAGE_ID}..."; "${ADB_BIN}" -s "${DEVICE_ID}" logcat -d -t 80 | grep -iE "focus_log|flutter|PrewarmedAudio|FocusTimer|AppShield" || true' ERR

case "${MODE}" in
  integration)
    grant_permissions
    run_integration
    ;;
  patrol)
    run_patrol
    ;;
  adb-os)
    run_adb_os_checks
    ;;
  all)
    grant_permissions
    run_integration
    run_adb_os_checks
    if command -v patrol >/dev/null 2>&1; then
      run_patrol
    else
      echo "WARN: patrol_cli not installed; skipping Patrol run."
    fi
    ;;
  *)
    echo "Unknown mode: ${MODE}. Expected integration|patrol|adb-os|all" >&2
    exit 1
    ;;
esac

echo "==> Android E2E (${MODE}) completed successfully."
