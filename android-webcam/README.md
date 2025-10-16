# Android Webcam

A script that utilizes `scrcpy` to capture an android device camera as an input on linux. This script can greatly increase stability when using an Android device as a webcam versus using `scrcpy` alone.

Scrcpy has this built in, but if your device uses the camera **at all** while connected to your computer, it will crash. This script remedies this by first disabling all settings that use the camera, then running `scrcpy`, then reverting the settings to how they were before.

In order to use this script, you must have `scrcpy` and `adb` installed on your computer, and a device connected via usb or via adb wireless debugging.

>[!NOTE]
>The settings that this script uses were discovered for a Pixel 8 pro on Android 16. They may be different for your device, so some tampering with the script may be necessary for other devices.

## License

This script and associated test script are licensed under the MIT license.
