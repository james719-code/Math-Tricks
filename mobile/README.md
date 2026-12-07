# Math Tricks: Flutter app

Android and iOS app. App id: `com.james.mathtricks`. Display name: **Math Tricks**.

## Features
- 102 tricks in 6 categories, each with a rule, a worked example, endless practice, "Show how", and a mix mode for each category
- Speed drill: + − × ÷, Easy/Medium/Hard, 30/60/120 s, best score per setting, list of misses, share your score
- Progress: day streak, today's accuracy, accuracy and mastery by category, weakest tricks. A trick is mastered after 5 in a row without hints
- Onboarding, light, dark and system themes, haptics toggle, progress reset, licences
- Fully offline. Fonts are bundled, there are no network calls, and no ads

## Layout
```
lib/
  engine/     tricks.dart (102 tricks), drill.dart, util.dart (port of web/src/lib/tricks.ts)
  state/      progress_store.dart (shared_preferences, saved on this device only)
  theme/      brutal.dart (palette, ThemeData, text styles)
  widgets/    brutal.dart (box, pressable, chips, badges), practice.dart (keypad, answer box, steps)
  screens/    onboarding, shell (bottom nav), home, library, trick, drill, progress, settings
assets/brand  icon.png, icon_fg.png (adaptive), splash.png
assets/fonts  Space Grotesk + JetBrains Mono (OFL)
```

## Develop
```powershell
flutter pub get
flutter test        # engine (4,080 generated problems) + widget tests
flutter analyze
flutter run
```
After changing `assets/brand/*`, regenerate the icons and splash:
```powershell
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Android release
1. Create an upload keystore once, then copy `android/key.properties.example` to `android/key.properties` and fill it in. Never commit it.
2. Releases normally come from CI: push a `v1.2.3` tag and `release.yml` builds the signed APKs and attaches
   them to a GitHub Release, which is where the website's download buttons point (see [DEPLOYMENT.md](../DEPLOYMENT.md)).
3. To build the same files locally: `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols`.
   This makes one APK per CPU type (arm64 about 17 MB, armv7 about 14 MB, x86_64 about 18 MB) instead of one
   50 MB universal APK. Keep `build/symbols`: it turns obfuscated crash traces back into readable ones
   (`flutter symbolize`). For Google Play: `flutter build appbundle --obfuscate --split-debug-info=build/symbols`.

Without `key.properties`, release builds are signed with the debug key. They install fine from the website, but Google Play will not accept them.

> **Java 25 note:** Gradle 8.14 cannot run on Java 25, which newer Android Studio versions bundle. The simplest fix is
> to point Flutter at a JDK 17 or 21 once: `flutter config --jdk-dir "<path to JDK 21>"`. After that the commands
> above work as written. If you build with Gradle directly instead, pass Flutter's release options yourself,
> otherwise icon tree-shaking and obfuscation are skipped and the APK is much bigger:
> `cd android; $env:JAVA_HOME="<JDK 21>"; ./gradlew assembleRelease -Psplit-per-abi=true -Ptarget-platform=android-arm,android-arm64,android-x64 -Ptree-shake-icons=true -Pdart-obfuscation=true -Psplit-debug-info=build/symbols` (this path is relative to `mobile/`)

## iOS release
iOS builds need a Mac with Xcode.
1. `cd ios; pod install` (Flutter runs this for you on the first build).
2. Open `ios/Runner.xcworkspace`, pick your team under *Signing & Capabilities*, and keep the bundle id `com.james.mathtricks` or change it to one you own.
3. `flutter build ipa`, then upload with Xcode Organizer or Transporter to TestFlight or the App Store.
4. Once it is live, set `appStoreUrl` in `../web/src/config/release.ts`, and the site switches its iOS button to the App Store.

CI (`.github/workflows/ci.yml`) runs the tests and checks that Android, iOS (`--no-codesign`) and the website build. Signed releases and store uploads run from `.github/workflows/release.yml` when you push a `v1.2.3` tag. See [DEPLOYMENT.md](../DEPLOYMENT.md) for the secrets each platform needs.
