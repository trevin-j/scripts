#!/bin/bash

cachepath=$HOME/.cache/

# Pretty logging so you know it's from this script.
log() {
    prefix="\033[0;32m[screen-record-android]\033[0m"
    echo -e "$prefix $*"
}

# function to batch set adb settings and if any at all error, return 1
set_adb_settings() {
    declare -n SET_FN_settings=$1
    for setting in "${!SET_FN_settings[@]}"; do
        adb shell settings put $setting "${SET_FN_settings[$setting]}"
        if [ $? -ne 0 ]; then
            log "Error setting $setting."
            log "Consider checking the device connection and re-run this script with --restore to restore previous device settings."
            return 1
        fi
    done
}

# Check if adb device is connected
if ! adb devices | grep -q 'device$'; then
    log "No device connected"
    exit 1
fi

# If --restore, restore settings from cache.
if [[ $@ == *"--restore"* ]]; then
    log "Restoring settings from cache."
    declare -A existing_settings
    while IFS='=' read -r key value; do
        existing_settings["$key"]="$value"
    done < "$cachepath/screen-record-android.settings"
    set_adb_settings existing_settings
    exit $?
fi

# Create data structure that holds each setting and the value that we will set it to.
declare -A settings

# These were found on a Pixel 8 pro running Android 16. They may vary on other devices!
# These settings all cause the Android system to use the camera at some point, which
# in turn causes scrcpy to crash because it looses access to the camera. So to fix that, 
# we disable all the settings that cause the camera to be used by the system.
settings['system screen_brightness_mode']=0
settings['secure face_keyguard_enabled']=0
settings['secure adaptive_sleep']=0

log "Device is connected. Reading necessary settings."
# Read the settings that we later adjust so we can restore them later.
declare -A existing_settings
for setting in "${!settings[@]}"; do
    existing_settings[$setting]=$(adb shell settings get $setting)
done

log "Backing up settings in case of unexpected disconnect."
# Serialize the settings to a file so we can restore them later.
mkdir -p "$cachepath"
> $cachepath/screen-record-android.settings
for setting in "${!existing_settings[@]}"; do
    echo "$setting=${existing_settings[$setting]}" >> $cachepath/screen-record-android.settings
done

log "Adjusting all settings that utilize the camera."
set_adb_settings settings
if [ $? -ne 0 ]; then
    exit 1
fi

log "Starting camera."
# Will make this command configurable later...
scrcpy --v4l2-sink=/dev/video0 --video-source=camera --no-audio --camera-{facing=back,size=1920x1080,fps=30}

log "Camera stopped. Restoring settings."
set_adb_settings existing_settings
exit $?
