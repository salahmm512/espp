# ESP32 ALU Studio (Flutter)

نسخة Flutter من تطبيق React Native / Expo الموجود في `D:\mobile_app`، بنفس التصميم والألوان والمنطق والاتصال مع الـ ESP32.

## الملفات المحوّلة

- `lib/main.dart` — بديل `App.js` (الواجهة الكاملة + التحكم في A/B/S0–S3/Cin + وضع التجربة + عرض F0–F3 و Cout)
- `lib/api.dart` — بديل `src/api.js` (`clamp4Bit`, `toBin4`, `pingEsp32`, `sendAluJson`, `simulateAlu`)
- `test/api_test.dart` — اختبارات وحدة لمنطق الـ API والمحاكاة
- `assets/` — جميع الأيقونات والصور منسوخة من المشروع الأصلي

1. افتح التيرمنال داخل `D:\mobile_app_flutter`.
2. ملفات المنصات (`android`, `ios`, `web`) والأيقونات وصلاحيات الـ HTTP جاهزة ومضبوطة بالفعل.
3. لتشغيل الاختبارات أو التطبيق:

   ```powershell
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```

> **ملاحظة:** تم تثبيت **Flutter 3.50.4** في `C:\src\flutter` وإضافة `C:\src\flutter\bin` لـ `PATH`.
> - لتشغيل التطبيق على **Android** أو **موبايل فعلي**: ستحتاج لتثبيت Android Studio / Android SDK ثم تشغيل `flutter doctor`.
> - لتشغيل التطبيق فورًا في المتصفح (وضع التجربة): `flutter run -d chrome` أو `flutter run -d edge`.

## ما تم ضبطه تلقائيًا

- **Android (`android/app/src/main/AndroidManifest.xml`)**:
  - اسم التطبيق: `ESP32 ALU Studio`
  - صلاحيات: `INTERNET`, `ACCESS_WIFI_STATE`, `ACCESS_NETWORK_STATE`
  - تفعيل `android:usesCleartextTraffic="true"` للاتصال بـ `http://192.168.4.1`
  - أيقونات Launcher + Adaptive + Monochrome من `assets/` وخلفية شاشة بداية `#EDF7F5`
- **iOS (`ios/Runner/Info.plist`)**:
  - الاسم: `ESP32 ALU Studio`
  - تفعيل `NSAppTransportSecurity` → `NSAllowsArbitraryLoads = true`
  - جميع مقاسات أيقونات iOS
- **Web (`web/index.html`, `web/manifest.json`)**:
  - العنوان والاسم: `ESP32 ALU Studio`
  - الألوان: `#EDF7F5` / `#0C3330`
  - Favicon وأيقونات الويب من `assets/`
