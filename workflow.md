# Workflow & Coding Standards — Volume Keys Changer - GMTPC

## 1. Tech Stack & Scope
- **Platform**: Flutter (Android only) + Kotlin Native Engine.
- **Flutter SDK**: 3.50.2 / Dart 3.14.2 (`package:material_ui/material_ui.dart`).
- **Android**: `minSdk 26`, Java/Kotlin JVM 17, AGP 9.x, package `com.gmtpc.volume_keys_changer`.
- **Mode**: Pure No-Root / No-Shizuku (Option A).
- **Languages**: Bilingual EN (default) & VI, persisted in `SharedPreferences`.

## 2. Architecture (SSOT)
- `ConfigStore.kt` (`SharedPreferences`) là Single Source of Truth duy nhất cho cấu hình giữa Flutter UI và `VolumeKeyAccessibilityService`.
- Flutter UI giao tiếp qua:
  - `MethodChannel`: `com.gmtpc.volume_keys_changer/methods`
  - `EventChannel`: `com.gmtpc.volume_keys_changer/events`
- `KeyPressStateMachine.kt` tách độc lập khỏi Android framework để unit-test bằng JUnit.

## 3. UI/UX Standards
- Dark neo-glass theo Ảnh 7 (`#0A0F1A` → `#111827`, card `#141C2B`, gradient `#22D3EE` → `#8B5CF6`).
- Bottom Sheet `Choose Action` giữ tối giản theo Ảnh 7 (không search bar), đủ 5 nhóm & **48 actions**.
- Mọi view động (app list, permission check) phải xử lý đủ 4 trạng thái: Loading / Empty / Success / Error + Retry.

## 4. Verification Commands (0 Error / 0 Warning)
```powershell
flutter analyze
flutter test
cd android; .\gradlew.bat testDebugUnitTest --quiet; cd ..
flutter build apk --release
```

## 5. Git & Beta Release Policy
- Repo: `https://github.com/ghostminhtoan/volume.keys.changer-GMTPC`
- Git User: `GMTPC` | Git Email: `ghostminhtoan@gmail.com`
- Release Beta Tag: `beta-flutter` (Title: `beta flutter`), Asset: `Volume-Keys-Changer-GMTPC.apk`.
- Build: [build.bat](build.bat) → chạy analyze, flutter test, Kotlin JUnit test, build APK release, copy ra `publish\Volume-Keys-Changer-GMTPC.apk`.
- Upload Beta: [upload beta.bat](upload%20beta.bat) → gọi `scripts\upload_beta_s3.ps1` (Edge S3 speed trace > 7 Mbps, retry tối đa 20 lần).
- Chỉ stage đích danh các file thay đổi (cấm `git add .` / `git add -A`).
- Chỉ commit local; chỉ push GitHub khi người dùng yêu cầu rõ ràng.
