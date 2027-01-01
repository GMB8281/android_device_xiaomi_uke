#!/usr/bin/env bash
#
# Collect read-only Xiaomi Pad 7 recovery touchscreen diagnostics.
#
# Usage:
#   tools/recovery-touch-diagnostics.sh
#   tools/recovery-touch-diagnostics.sh --live
#
# Set ANDROID_SERIAL when more than one ADB device is connected.

set -euo pipefail

ADB_BIN="${ADB:-adb}"
ADB_ARGS=()
if [[ -n "${ANDROID_SERIAL:-}" ]]; then
    ADB_ARGS=(-s "${ANDROID_SERIAL}")
fi

adb_cmd() {
    "${ADB_BIN}" "${ADB_ARGS[@]}" "$@"
}

case "${1:-}" in
    "")
        ;;
    --live)
        echo "Streaming live recovery input events. Touch the screen; press Ctrl-C to stop."
        adb_cmd shell getevent -lt
        exit $?
        ;;
    *)
        echo "Usage: $0 [--live]" >&2
        exit 2
        ;;
esac

adb_cmd wait-for-device

echo "========== RECOVERY PROPERTIES =========="
adb_cmd shell '
    getprop ro.minui.default_touch_rotation
    getprop init.svc.recovery_touch_thp
    getprop ro.build.date.utc
'

echo
echo "========== TOUCH MODULES =========="
adb_cmd shell '
    grep -E "^(xiaomi_touch|nt36532_touch) " /proc/modules || true
'

echo
echo "========== TOUCH NODES =========="
adb_cmd shell '
    for path in \
        /dev/xiaomi-touch \
        /sys/class/touch/touch_dev/touch_thp_ic_cmd \
        /sys/class/touch/touch_dev/touch_thp_ic_cmd_data \
        /sys/class/touch/touch_dev/touch_finger_status \
        /sys/class/touch/touch_dev/abnormal_event \
        /proc/tp_fw_version \
        /proc/tp_lockdown_info
    do
        if [ -e "$path" ]; then
            ls -lZ "$path"
        else
            echo "MISSING: $path"
        fi
    done
    echo
    for path in /dev/input/event*; do
        [ -e "$path" ] || continue
        ls -lZ "$path"
    done
'

echo
echo "========== RECOVERY THP RUNTIME FILES =========="
adb_cmd shell '
    for path in \
        /system/lib64/libtouchreport.so \
        /system/lib64/libtensorflowlite_touch_c.so \
        /system/lib64/libtouchsensor.so \
        /lib/firmware/novatek_nt36532_o82_fw_csot.bin \
        /lib/firmware/novatek_nt36532_o82_fw_tm.bin \
        /odm/firmware/o82_nova_thp_config.ini \
        /odm/firmware/o82_nova_tm_thp_config.ini \
        /odm/firmware/film_model.tflite \
        /odm/firmware/glove_model.tflite \
        /odm/firmware/palm_check.tflite \
        /odm/firmware/water_check.tflite
    do
        if [ -r "$path" ]; then
            ls -l "$path"
        else
            echo "MISSING/UNREADABLE: $path"
        fi
    done
'

echo
echo "========== INPUT CAPABILITIES =========="
adb_cmd shell getevent -pl || true

echo
echo "========== TOUCH FIRMWARE =========="
adb_cmd shell '
    for path in /proc/tp_fw_version /proc/tp_lockdown_info; do
        if [ -r "$path" ]; then
            echo "--- $path"
            cat "$path"
        fi
    done
'

echo
echo "========== TOUCH / THP KERNEL LOG =========="
adb_cmd shell dmesg | grep -iE 'nt36532|novatek|xiaomi.?touch|touch_thp|firmware|nvt-ts' || true

echo
echo "========== RECOVERY DAEMON LOG =========="
adb_cmd logcat -b all -d -v threadtime 2>/dev/null | \
    grep -iE 'recovery_touch_thp|THP-DAE|THP-LOG|THP-ALG|thp_daemon|libtouchreport' || true

echo
echo "========== LIVE EVENT TEST =========="
echo "Run: $0 --live"
echo "Touch the panel. A working recovery input path must emit ABS/KEY events."
