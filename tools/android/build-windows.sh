#!/usr/bin/env bash
# Convenience wrapper for building the Android APK from Git for Windows.
# Set JAVA_HOME and ANDROID_HOME/ANDROID_SDK_ROOT to Windows paths before
# running, or edit the defaults below for this machine.
set -euo pipefail

: "${JAVA_HOME:?set JAVA_HOME to a JDK 17 installation}"
: "${ANDROID_HOME:?set ANDROID_HOME to an Android SDK root}"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"

if command -v cygpath >/dev/null 2>&1; then
    JAVA_HOME="$(cygpath -u "$JAVA_HOME")"
    ANDROID_HOME="$(cygpath -u "$ANDROID_HOME")"
    export ANDROID_SDK_ROOT="$ANDROID_HOME"
fi

export JAVA_HOME
export ANDROID_HOME
export PATH="$JAVA_HOME/bin:$HOME/.cargo/bin:$PATH"

exec "$(dirname "$0")/build-apk.sh" "$@"
