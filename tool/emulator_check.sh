#!/usr/bin/env bash
# يُشغَّل من .github/workflows/emulator.yml: يفتح التطبيق ويمرّ على البيانات الأولى ثم تمرين.
set -euo pipefail
app=ly.hablabz.hablabz
mkdir -p emulator
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell pm grant $app android.permission.ACTIVITY_RECOGNITION
adb shell pm grant $app android.permission.POST_NOTIFICATIONS
adb shell settings put global hide_error_dialogs 1
adb logcat -c
read -r W H < <(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | tr 'x' ' ')
shot() { sleep 3; adb exec-out screencap -p > "emulator/$1.png"; }
tap() { adb shell input tap $((W * $1 / 100)) $((H * $2 / 100)); }
open() { adb shell am start -W -n $app/.MainActivity; sleep 6; }

open; shot 1-welcome
tap 50 88; shot 2-sex
tap 50 88; shot 3-size
tap 50 88; shot 4-hours
tap 50 88; shot 5-goal
tap 50 88; shot 6-ready
tap 50 88; sleep 4; shot 7-today
# إغلاق كامل ثم فتح: يجب أن تظهر «يومي» لا الترحيب
adb shell am force-stop $app; open; shot 8-reopened
adb shell dumpsys alarm | grep -c "$app" > emulator/alarms.txt || true
adb logcat -d > emulator/log.txt
adb shell pidof $app > /dev/null || { echo "التطبيق توقف"; exit 1; }
if grep -E "FATAL EXCEPTION|E/flutter|E flutter" emulator/log.txt; then exit 1; fi
echo "alarms: $(cat emulator/alarms.txt)"
