# not_just_blocker

A tiny, auditable Android device-owner app that turns off Incognito / private tabs
in Chromium browsers (Chrome, Brave, Edge). No root, no UI, no icon,
no internet permission, no third-party code.

## Why this instead of blocker apps
Most blocker apps use an accessibility service that watches your screen and closes
things. That is slow, battery-hungry and easy to kill. not_just_blocker uses the
mechanism companies use (device owner + managed browser policy), so the browser
itself removes the Incognito option.

## Build (laptop)
Language: Kotlin. Needs JDK 17 and the Android SDK (Android Studio installs both).

Easiest: open this folder in Android Studio → Build → Build APK(s).

Command line:
```
gradle wrapper            # once, needs Gradle installed
./gradlew assembleDebug   # Windows: .\gradlew.bat assembleDebug
```
Output: `app/build/outputs/apk/debug/app-debug.apk`

## Install (Termux on the tablet)
Back up first. Remove all accounts (Settings → Accounts) and any extra users:
Android refuses to set a device owner while any account exists. Add them back afterwards.

```
pkg install android-tools
termux-setup-storage
# Settings → Developer options → Wireless debugging → Pair device with pairing code
adb pair 127.0.0.1:PAIR_PORT CODE
adb connect 127.0.0.1:CONNECT_PORT
adb install -t ~/storage/downloads/app-debug.apk
adb shell dpm set-device-owner com.notjustblocker.app/.AdminReceiver
```

## Verify
```
adb shell dpm list-owners
adb logcat -d -s not_just_blocker
```
Then force-stop and reopen the browsers, and check `chrome://policy` and
`brave://policy`: IncognitoModeAvailability = 1.

## Re-apply manually
```
adb shell am broadcast -a com.notjustblocker.APPLY -n com.notjustblocker.app/.ApplyReceiver
```

## Remove
```
adb shell dpm remove-active-admin com.notjustblocker.app/.AdminReceiver
adb uninstall com.notjustblocker.app
```
This works only because the manifest has `android:testOnly="true"`.
Remove that flag for a "hard" build that only a factory reset undoes.

## Security notes
- The APPLY receiver requires `android.permission.DUMP`, which normal apps can't hold,
  so only adb or the system can trigger it.
- No INTERNET permission: check `AndroidManifest.xml`.
- Brave on Android: if `brave://policy` doesn't show the key, add `com.brave.browser`
  to `SUSPEND` in `Policy.kt` and rebuild.

## Roadmap
- v2: optional accessibility watcher for browsers that ignore managed policy
- v3: tiny Termux CLI (`njb status`, `njb apply`) wrapping the adb commands
- Threat-model write-up: what a determined user can still bypass, and why

## Get the APK without Android Studio (GitHub Actions)
```
git init && git add . && git commit -m "init"
gh repo create not_just_blocker --private --source=. --push
```
Open the repo → Actions → build-apk → download the `not_just_blocker-apk` artifact,
copy `app-debug.apk` to the tablet, then follow "Install" above.

## Linux
No app needed. `sudo linux/njb-linux.sh apply` writes the managed-policy JSON that
Chrome, Chromium and Brave read natively. `remove` undoes it (so it is only as strong
as your sudo access; keep your sudo password away from yourself if you want it stronger).

## One-shot setup in Termux (recommended)
```
termux-setup-storage
bash njb-setup.sh                      # APK defaults to ~/storage/downloads/app-debug.apk
```
It pairs, installs, sets device owner, and lists any accounts that block it.
