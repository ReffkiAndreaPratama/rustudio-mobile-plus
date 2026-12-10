#!/usr/bin/env bash
# Installs the Rustudio Mobile+ APK on a connected Android device, launches
# it, and checks logcat for crashes. This is the first MVP gate: the app must
# install, start, stay alive, and render without a fatal error.
#
#   tools/android/smoke-test.sh                        # newest APK in target/android
#   tools/android/smoke-test.sh --apk path/to.apk
#   tools/android/smoke-test.sh --no-install            # launch an installed copy
#   tools/android/smoke-test.sh --wait 25               # seconds to observe after launch
#
# Requires adb from the Android SDK platform-tools. Exit code 0 = pass.
set -euo pipefail

PKG="io.github.rippelz.rustudio"
ACTIVITY="$PKG/$PKG.RustudioActivity"
APK=""
INSTALL=1
WAIT=20

while [ "$#" -gt 0 ]; do
    case "$1" in
        --apk)
            shift
            APK="${1:?missing APK path}"
            ;;
        --no-install)
            INSTALL=0
            ;;
        --wait)
            shift
            WAIT="${1:?missing seconds}"
            ;;
        *)
            echo "unknown option: $1" >&2
            exit 2
            ;;
    esac
    shift
done

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

ADB="${ADB:-}"
if [ -z "$ADB" ]; then
    for candidate in \
        adb \
        "${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}/platform-tools/adb.exe" \
        "${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}/platform-tools/adb"; do
        if [ -n "$candidate" ] && command -v "$candidate" >/dev/null 2>&1; then
            ADB="$candidate"
            break
        fi
    done
fi
if [ -z "$ADB" ]; then
    echo "adb not found (set ADB or ANDROID_SDK_ROOT/ANDROID_HOME)" >&2
    exit 1
fi

if [ -z "$("$ADB" devices | awk 'NR>1 && $2 == "device" { print $1; exit }')" ]; then
    echo "No Android device in 'device' state. Connect a phone with USB debugging on." >&2
    "$ADB" devices -l >&2
    exit 1
fi
echo "Device: $("$ADB" shell getprop ro.product.model 2>/dev/null | tr -d '\r') " \
     "($("$ADB" shell getprop ro.build.version.release 2>/dev/null | tr -d '\r'))," \
     "ABI: $("$ADB" shell getprop ro.product.cpu.abi 2>/dev/null | tr -d '\r')"

if [ "$INSTALL" = "1" ]; then
    if [ -z "$APK" ]; then
        APK="$(ls -t "$ROOT"/target/android/*.apk "$ROOT"/dist/*.apk 2>/dev/null | head -n 1 || true)"
    fi
    if [ -z "$APK" ] || [ ! -f "$APK" ]; then
        echo "APK not found; pass --apk path/to.apk" >&2
        exit 1
    fi
    echo "Installing $APK"
    "$ADB" install -r "$APK"
fi

echo "Clearing logcat and launching $ACTIVITY"
"$ADB" logcat -c
"$ADB" shell am force-stop "$PKG" || true
"$ADB" shell am start -W -n "$ACTIVITY"

echo "Observing for ${WAIT}s..."
sleep "$WAIT"

PID="$("$ADB" shell pidof "$PKG" 2>/dev/null | tr -d '\r' || true)"
LOG="$("$ADB" logcat -d 2>/dev/null || true)"
FAIL=0

if [ -z "$PID" ]; then
    echo "FAIL: $PKG is not running after launch"
    FAIL=1
else
    echo "PASS: process alive (pid $PID)"
fi

if printf '%s\n' "$LOG" | grep -E -i 'FATAL EXCEPTION|AndroidRuntime.*$PKG|panic.*rustudio|thread .* panicked' >/dev/null; then
    echo "FAIL: crash markers in logcat:"
    printf '%s\n' "$LOG" | grep -E -i -A 6 'FATAL EXCEPTION|AndroidRuntime.*$PKG|panic.*rustudio|thread .* panicked' | head -n 80
    FAIL=1
else
    echo "PASS: no crash markers in logcat"
fi

echo "--- app log lines (rustudio) ---"
printf '%s\n' "$LOG" | grep -i -E 'rustudio' | tail -n 40 || true

if [ "$FAIL" = "1" ]; then
    echo "SMOKE TEST FAILED"
    exit 1
fi
echo "SMOKE TEST PASSED (first-run content download and rendering still need eyes on the device)"
