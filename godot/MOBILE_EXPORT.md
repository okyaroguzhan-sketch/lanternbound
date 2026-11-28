# Lanternbound — Godot 4.7.2 Mobile Export & Store Guide

## Prerequisites
1. Install **Godot 4.7.2-stable mono** (`Godot_v4.7.2-stable_mono_win64.exe` on Windows, or macOS equivalent for iOS).
2. Open `godot/project.godot` via Godot Project Manager.
3. Install Export Templates once: **Editor -> Manage Export Templates -> Download and Install** (matching `4.7.2.stable.mono`).
4. Ensure VRAM texture compression (`textures/vram_compression/import_etc2_astc=true` in `project.godot`) is active and `.import` assets are imported cleanly (`--headless --import`).
5. Preconfigured export presets live in `godot/export_presets.cfg` using bundle/package ID **`com.lanternbound.game`** and exclude `tests/*`.

---

## Android (`.aab` / `.apk` for Google Play)
1. Install Android Studio + SDK Platform 35 + Build-Tools + OpenJDK 17, and configure paths under **Editor -> Editor Settings -> Export -> Android**.
2. Create a release keystore (`keytool -genkey -v -keystore lanternbound-release.keystore -alias lanternbound -keyalg RSA -keysize 2048 -validity 10000`) and set keystore path/alias/password in the **Android** preset (or CI environment variables `GODOT_ANDROID_KEYSTORE_RELEASE_PATH` / `_USER` / `_PASSWORD`).
3. **Google Play Billing (`StoreService`)**:
   - `scripts/autoload/store_service.gd` manages SKU **`lanternbound_full_journey`**.
   - Install the official `GodotGooglePlayBilling` Android Gradle plugin in `godot/android/plugins/` and enable it in the Android export preset (`gradle_build/use_gradle_build=true` is pre-enabled in `export_presets.cfg`).
   - At runtime on Android, `StoreService.has_native_billing()` detects `Engine.has_singleton("GodotGooglePlayBilling")`, connects signals (`purchases_updated`, `purchase_error`, `query_purchases_response`), and acknowledges purchases before unlocking `GameState.full_unlocked`.
   - When native billing is unavailable (PC/headless/offline), `purchase_full_journey()` emits `purchase_completed(false, "iap.unavailable")` and never unlocks silently.
4. Export `.aab` (`export_format=1`, default in `export_presets.cfg`) for Google Play Console or `.apk` for USB sideloading (`adb install`).
   - Required permissions pre-enabled in `export_presets.cfg`: `INTERNET`, `VIBRATE`, `ACCESS_NETWORK_STATE`.

---

## iOS (`.ipa` for App Store Connect)
1. Open `godot/project.godot` in Godot 4.7.2 on **macOS** with Xcode installed.
2. **StoreKit (`StoreService`)**:
   - Configure `lanternbound_full_journey` as a Non-Consumable In-App Purchase in App Store Connect.
   - Enable the Godot `InAppStore` iOS plugin (`Engine.has_singleton("InAppStore")`), which `StoreService` auto-detects.
   - `capabilities/in_app_purchase=true` is pre-enabled in `export_presets.cfg`.
3. Fill in `application/app_store_team_id` and provisioning profile UUIDs in the **iOS** preset (`com.lanternbound.game`).
4. Export the Xcode workspace and archive/upload to App Store Connect / TestFlight.

---

## Automated Testing Note (Non-Shipping Entitlement Hook)
- `StoreService.grant_test_entitlement()` is strictly gated behind `OS.is_debug_build() or OS.has_feature("editor")` so release store builds cannot bypass StoreKit / Google Play Billing, while automated E2E/QA suites can verify Chapters IV–VI end-to-end.
