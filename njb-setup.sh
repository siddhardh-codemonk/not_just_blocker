#!/data/data/com.termux/files/usr/bin/bash
# One-shot setup for not_just_blocker, run inside Termux ON the tablet.
# Usage: bash njb-setup.sh [path/to/app-debug.apk]
set -u
APK="${1:-$HOME/storage/downloads/app-debug.apk}"
PKG=com.notjustblocker.app
ADMIN="$PKG/.AdminReceiver"

[ -f "$APK" ] || { echo "APK not found: $APK"; echo "Run termux-setup-storage first, or pass the APK path."; exit 1; }
command -v adb >/dev/null || { echo "Installing adb..."; pkg install -y android-tools; }

echo
echo "Settings -> Developer options -> Wireless debugging -> ON."
echo "Open Termux and Settings in split screen. Tap 'Pair device with pairing code'."
read -rp "Pairing PORT: " PPORT
read -rp "Pairing CODE: " PCODE
adb pair "127.0.0.1:$PPORT" "$PCODE" || { echo "Pairing failed. Try the IP shown in the popup instead of 127.0.0.1."; exit 1; }

read -rp "Connect PORT (main Wireless debugging screen, different from pairing): " CPORT
adb connect "127.0.0.1:$CPORT" || exit 1
adb devices | grep -q "127.0.0.1:$CPORT.*device" || { echo "Not connected."; exit 1; }

echo "Installing APK..."
adb install -r -t "$APK" || exit 1

echo "Setting device owner..."
OUT=$(adb shell dpm set-device-owner "$ADMIN" 2>&1)
echo "$OUT"

if echo "$OUT" | grep -qi "Success"; then
  adb shell am broadcast -a com.notjustblocker.APPLY -n "$PKG/.ApplyReceiver" >/dev/null 2>&1
  echo
  echo "DONE. Force-stop Chrome/Brave, reopen, and check chrome://policy"
  echo "Turn Wireless debugging OFF now."
else
  echo
  if echo "$OUT" | grep -qi "account"; then
    echo "Accounts block it. Remove ONLY these in Settings -> Accounts, then rerun this script:"
    adb shell dumpsys account | grep -o "Account {name=[^}]*" | sort -u
  elif echo "$OUT" | grep -qi "user"; then
    echo "Extra users exist. Remove them in Settings -> System -> Multiple users, then rerun."
  else
    echo "Unexpected error above. Paste it to me."
  fi
  exit 1
fi
