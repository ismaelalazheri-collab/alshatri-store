# دليل تفعيل Deep Linking للمنشورات

ميزة مشاركة المنشورات تستخدم **Universal Links / App Links** عبر دومين
Firebase Hosting الجاهز للمشروع:

```
https://building-equipment.web.app/post/{postId}
```

عند الضغط على الرابط:
1. **iOS / Android** يفحصان ملفات التحقّق على الدومين.
2. إن كان التطبيق مثبتًا → يُفتح مباشرة على شاشة `PostDetailsView`.
3. إن لم يكن مثبتًا → تُفتح صفحة fallback (`public/post/index.html`)
   التي تحاول الـ Custom Scheme `shatiri://post/{postId}` أولًا، ثم تنقل
   المستخدم لمتجر التطبيقات تلقائيًا.

---

## 🚀 خطوات النشر (مرّة واحدة)

### 1) تثبيت Firebase CLI (إن لم تكن مثبتة)

```bash
npm install -g firebase-tools
firebase login
```

### 2) النشر من جذر المشروع

```bash
firebase deploy --only hosting
```

سيقرأ الأمر الإعدادات من:
* `.firebaserc` (المشروع: `building-equipment`)
* `firebase.json` (مجلد `public/`)

ويرفع الملفات التالية:
* `public/index.html` — صفحة هبوط عامة.
* `public/post/index.html` — صفحة منشور احتياطية.
* `public/.well-known/assetlinks.json` — تحقّق Android.
* `public/.well-known/apple-app-site-association` — تحقّق iOS.

### 3) التحقّق بعد النشر

```bash
# Android
curl -i https://building-equipment.web.app/.well-known/assetlinks.json

# iOS
curl -i https://building-equipment.web.app/.well-known/apple-app-site-association
```

يجب أن تكون الاستجابة `200` و `Content-Type: application/json`.

#### اختبار رسمي من Google

افتح في المتصفّح:

```
https://digitalassetlinks.googleapis.com/v1/statements:list?source.web.site=https://building-equipment.web.app&relation=delegate_permission/common.handle_all_urls
```

يجب أن يُرجع البصمتين بدون أخطاء.

#### اختبار رسمي من Apple

```
https://app-site-association.cdn-apple.com/a/v1/building-equipment.web.app
```

(قد يحتاج بضع دقائق ليتم cache من قِبل Apple بعد النشر.)

---

## 📱 اختبار فتح الرابط

### Android

```bash
# https (App Link)
adb shell am start -a android.intent.action.VIEW \
  -d "https://building-equipment.web.app/post/abc123"

# Custom scheme (دائمًا يعمل لو التطبيق مثبت)
adb shell am start -a android.intent.action.VIEW -d "shatiri://post/abc123"

# عرض حالة التحقّق
adb shell pm get-app-links com.app.building_materials
```

تأكّد من ظهور `verified` لكل دومين.

### iOS Simulator / جهاز

```bash
xcrun simctl openurl booted "https://building-equipment.web.app/post/abc123"
xcrun simctl openurl booted "shatiri://post/abc123"
```

> ملاحظة iOS: بعد أوّل تثبيت للتطبيق، قد يحتاج النظام بضع ثوانٍ لتحميل
> `apple-app-site-association`. إعادة تشغيل الجهاز تُسرّع العملية.

---

## ⚠️ ملاحظات هامة

### Google Play App Signing (للـ Production)

إذا رفعت التطبيق إلى Google Play بنظام App Signing (وهو افتراضي في حسابات
المطورين الجديدة)، فسيقوم Google بإعادة توقيع التطبيق ببصمة جديدة.

اذهب إلى **Play Console → Setup → App integrity → App signing** وانسخ
بصمة `SHA-256` وأضفها لمصفوفة `sha256_cert_fingerprints` في:

```
public/.well-known/assetlinks.json
```

ثم أعد النشر:

```bash
firebase deploy --only hosting
```

البصمات الموجودة حاليًا:
* **Debug** — للاختبار محليًا من Android Studio.
* **Release (uploaded)** — البصمة الأصلية من
  `android/app/building_materials-release-key.keystore`.

### iOS — TEAMID

تم استخدام `TEAMID = MZL6YZ85D2` (مأخوذ من
`ios/Runner.xcodeproj/project.pbxproj`).
إن غيّرت الفريق لاحقًا حدّث:

```
public/.well-known/apple-app-site-association
```

---

## 🧪 سيناريوهات الاختبار

| السيناريو                                             | النتيجة المتوقعة                            |
| ----------------------------------------------------- | -------------------------------------------- |
| التطبيق مثبت + ضغطت رابط من واتساب                    | يفتح التطبيق على المنشور مباشرة             |
| التطبيق مثبت + ضغطت رابط من المتصفح                   | يقترح فتح التطبيق (iOS) / يفتح مباشرة (Android) |
| التطبيق غير مثبت                                      | تُفتح صفحة fallback ثم تنتقل للمتجر          |
| التطبيق مغلق تمامًا (cold start)                       | يفتح التطبيق + ينتقل للمنشور                 |
| التطبيق في الخلفية                                    | يفتح التطبيق + ينتقل للمنشور                 |
| رابط لمنشور محذوف                                     | شاشة `_ErrorState` مع زر إعادة المحاولة     |
| لا يوجد إنترنت                                        | شاشة `_ErrorState` مع رسالة "لا يوجد اتصال" |
| رابط مشوّه (مثلًا `/post/`)                            | شاشة "مسار غير معروف"                       |

---

## 🔧 إضافة أنواع روابط لاحقًا (مثل profile)

1. عدّل `lib/core/services/deep_link/deep_link_constants.dart`:
   * أضف ثابت المسار وبنّاء الرابط.
2. أضف عنصرًا في `enum DeepLinkType` داخل
   `deep_link_target.dart`.
3. عالِجه في `deep_link_router_handler.dart` (`switch`).
4. أضف `pathPrefix="/profile"` في `AndroidManifest.xml`.
5. أضف `{"/" : "/profile/*"}` في
   `public/.well-known/apple-app-site-association`.
6. أعد نشر Firebase Hosting.
