import 'package:flutter/material.dart';

class DefaultSettings {
  static const String theme = 'light';
  static const double fontSize = 16.0;
  static const bool notificationState = true;
  static const bool isDevicePreviewEnabled = false;
  static const String fontType = 'IBM Plex Sans Arabic';
  /// يُستخدم للتحقق الإجباري من الإصدار مع Firestore؛ حدّثه مع كل إصدار ليطابق `pubspec.yaml` version.
  static const String appVersion = '3.4.11+15';
  static const String appName = 'الشاطري لمواد البناء';

  /// رابط التطبيق على Google Play (للتحديث الإجباري).
  static const String googlePlayStoreUrl =
      'https://play.google.com/store/apps/details?id=com.app.building_materials';

  /// رابط التطبيق على App Store (السعودية).
  static const String appleAppStoreUrl =
      'https://apps.apple.com/sa/app/%D8%A7%D9%84%D8%B4%D8%A7%D8%B7%D8%B1%D9%8A-%D9%84%D9%85%D9%88%D8%A7%D8%AF-%D8%A7%D9%84%D8%A8%D9%86%D8%A7%D8%A1/id6758062056';

  /// المضيف (Domain) المستخدم في روابط المشاركة (Universal / App Links).
  /// يجب أن يطابق ما يتم نشره في:
  ///   - `android` AndroidManifest intent-filter (host)
  ///   - `iOS` Runner.entitlements `Associated Domains`
  ///   - `/.well-known/assetlinks.json`
  ///   - `/.well-known/apple-app-site-association`
  ///
  /// يُستضاف على Firebase Hosting للمتجر الرسمي `alshatri.online`.
  static const String shareLinksHost = 'alshatri.online';

  /// الرابط الأساسي المستخدم لتوليد روابط المشاركة.
  static const String shareLinksBaseUrl = 'https://$shareLinksHost';
  static const Locale languageCode = Locale('ar', 'SA');
  static const String supportPhoneNumber = '+966573166318';
  static const String supportEmail = 'najeebaslan2019@gmail.com';
  static const String companyName = 'شركة علي الشاطري التجارية جده';
  static const String companyDescription =
      'الشاطري للعوازل ومواد البناء مواد إصلاح، ايبوكسيات، سباكه، كهرباء، جبس بورد.';
  static const String companyWhatsappNumber = '+966573166318';
  static const String companyWhatsappOwner = '+9660530823015';
  static const String companyLocation =
      'الشاطري لمواد البناء هي شركة متخصصة في تصنيع وتوريد مواد البناء والتشييد';

  static const String companyTiktokUrl =
      'https://www.tiktok.com/@0573166318sayaf?_r=1&_t=ZS-92BxcHDpqg1';
  static const String companyTwitterUrl =
      'https://x.com/SayafLatee96047?t=1l54lu4-Ew23y8iikBcTyg&s=09';
  static const String companySnapchatUrl =
      'https://www.snapchat.com/add/sayaflateef2023?share_id=a2zQvOUPKag&locale=ar-SA';
  static const String companyInstagramUrl =
      'https://www.instagram.com/al_shatiri_for_building_materials';
  static const String companyPhoneNumber = '966507629045';
  static const String companyEmail = 'T5556667700@gmail.com';

  // الحسابات البنكية
  static const String alAhliBankAccountNumber = 'SA8510000001400026446001'; // البنك الأهلي
  static const String alRajhiBankAccountNumber = 'SA5180000598608016546127'; // البنك الراجحي

  // للحفاظ على التوافق مع الكود القديم
  @Deprecated('استخدم alAhliBankAccountNumber أو alRajhiBankAccountNumber')
  static const String companyBankAccountNumber = alAhliBankAccountNumber;

  static const String companyCommercialRegistrationNumber = '7035755649'; // رقم السجل التجاري

  // Placeholder values - يجب تحديثها بالقيم الصحيحة
  static const String _defaultBankAccountNumber = '1234567890123456';
  static const String _defaultCommercialRegistrationNumber = '1234567890';

  /// التحقق من أن رقم الحساب البنكي ليس القيمة الافتراضية
  static bool isBankAccountNumberValid() {
    return alAhliBankAccountNumber.isNotEmpty &&
        alAhliBankAccountNumber != _defaultBankAccountNumber &&
        alRajhiBankAccountNumber.isNotEmpty &&
        alRajhiBankAccountNumber != _defaultBankAccountNumber;
  }

  /// التحقق من أن رقم السجل التجاري ليس القيمة الافتراضية
  static bool isCommercialRegistrationNumberValid() {
    return companyCommercialRegistrationNumber.isNotEmpty &&
        companyCommercialRegistrationNumber != _defaultCommercialRegistrationNumber;
  }

  /// التحقق من أن كلا الرقمين صحيحين
  static bool areBankDetailsValid() {
    return isBankAccountNumberValid() && isCommercialRegistrationNumberValid();
  }
}
