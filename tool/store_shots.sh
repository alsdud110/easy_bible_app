#!/bin/bash
# 스토어 등록용 스크린샷을 상태바까지 포함해 기기 화면으로 찍는다.
# integration_test/store_shots_test.dart가 'STORE_SHOT <이름>'을 찍으면 그 순간 캡처한다.
#
#   tool/store_shots.sh ios <시뮬레이터 UDID> <저장 폴더>      # 예: appstore_screenshots/iphone (iPhone 17 Pro Max)
#   tool/store_shots.sh android <에뮬레이터 ID> <저장 폴더>     # 예: emulator-5554
#
# 저장 폴더에는 01_home.png … 07_quiz.png가 덮어써진다.
set -euo pipefail
platform=$1 device=$2 out=$3
mkdir -p "$out"
ADB=${ADB:-$HOME/Library/Android/sdk/platform-tools/adb}

if [ "$platform" = ios ]; then
  xcrun simctl status_bar "$device" override --time 9:41 --batteryState discharging \
    --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4
else
  "$ADB" -s "$device" shell settings put global sysui_demo_allowed 1
  "$ADB" -s "$device" shell am broadcast -a com.android.systemui.demo -e command enter >/dev/null
  "$ADB" -s "$device" shell am broadcast -a com.android.systemui.demo -e command clock -e hhmm 0941 >/dev/null
  "$ADB" -s "$device" shell am broadcast -a com.android.systemui.demo -e command battery -e level 100 -e plugged false >/dev/null
  "$ADB" -s "$device" shell am broadcast -a com.android.systemui.demo -e command network -e wifi show -e level 4 >/dev/null
  "$ADB" -s "$device" shell am broadcast -a com.android.systemui.demo -e command notifications -e visible false >/dev/null
fi

flutter test integration_test/store_shots_test.dart -d "$device" \
  --dart-define=STORE_HOST=true --dart-define=STORE_SHOTS=true 2>&1 |
  while IFS= read -r line; do
    case "$line" in
      *STORE_SHOT\ *)
        name=${line##*STORE_SHOT }
        if [ "$platform" = ios ]; then
          xcrun simctl io "$device" screenshot "$out/$name.png" >/dev/null 2>&1
        else
          "$ADB" -s "$device" exec-out screencap -p >"$out/$name.png"
        fi
        echo "찍음: $out/$name.png" ;;
      *passed*|*failed*|*찾지*) echo "$line" ;;
    esac
  done

if [ "$platform" = ios ]; then
  xcrun simctl status_bar "$device" clear
else
  "$ADB" -s "$device" shell am broadcast -a com.android.systemui.demo -e command exit >/dev/null
fi
