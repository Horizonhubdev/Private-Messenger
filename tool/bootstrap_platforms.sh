#!/usr/bin/env bash
set -euo pipefail

# Generate only missing Flutter platform scaffolding; existing Dart source is preserved.
if [[ ! -d android || ! -d ios ]]; then
  flutter create --platforms=android,ios --org=com.private_messenger .
fi

python3 - <<'PY'
from pathlib import Path
import re

manifest = Path('android/app/src/main/AndroidManifest.xml')
if manifest.exists():
    text = manifest.read_text()
    if 'android.permission.CAMERA' not in text:
        permissions = '''
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />
    <uses-feature android:name="android.hardware.microphone" android:required="false" />
'''
        text = re.sub(r'(<manifest\\b[^>]*>)', r'\\1' + permissions, text, count=1)
        manifest.write_text(text)

plist = Path('ios/Runner/Info.plist')
if plist.exists():
    text = plist.read_text()
    additions = []
    if 'NSCameraUsageDescription' not in text:
        additions += ['    <key>NSCameraUsageDescription</key>', '    <string>Camera access is used for video calls.</string>']
    if 'NSMicrophoneUsageDescription' not in text:
        additions += ['    <key>NSMicrophoneUsageDescription</key>', '    <string>Microphone access is used for voice and video calls.</string>']
    if additions:
        text = text.replace('<dict>', '<dict>\\n' + '\\n'.join(additions), 1)
        plist.write_text(text)

# flutter_webrtc requires a modern Android API level.
gradle = Path('android/app/build.gradle.kts')
if gradle.exists():
    text = gradle.read_text().replace('minSdk = flutter.minSdkVersion', 'minSdk = 23')
    gradle.write_text(text)
PY
