import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/default_settings.dart';
import '../widgets/custom_toast.dart';

class LaunchUri {
  static const String _provideUsInformationProblems =
      "يرجى تزويدنا بالمعلومات حول المشاكل التي تواجهها";
  void makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    await customLaunchUrl(launchUri);
  }

  void sendSMS(String phoneNumber, [String? message]) async {
    final Uri launchUri = Uri(scheme: 'sms', path: phoneNumber, queryParameters: {'body': message});
    await customLaunchUrl(launchUri);
  }

  Future<void> customLaunchUrl(Uri uri) async {
    if (await canLaunchUrl(Uri.parse(uri.toString()))) {
      await launchUrl(Uri.parse(uri.toString()));
    } else {
      throw 'Could not launch $uri';
    }
  }

  void launchEmail() async {
    String subject = Uri.encodeComponent('السلام عليكم، أحتاج إلى دعم بخصوص:-');
    String body = _provideUsInformationProblems;
    String uri = 'mailto:${DefaultSettings.supportEmail}?subject=${Uri.parse(subject)}&body=$body';

    if (await canLaunchUrl(Uri.parse(uri))) {
      await launchUrl(Uri.parse(uri));
    } else {
      CustomToast.showErrorToast('The email cannot be opened');
    }
  }

  Future<void> launchGooglePlay() async {
    String uri = "https://play.google.com/store/apps/details?id=com.app.building_materials";
    if (await canLaunchUrl(Uri.parse(uri))) {
      await launchUrl(Uri.parse(uri));
    } else {
      CustomToast.showErrorToast('The GooglePlay cannot be opened');
      throw "The GooglePlay cannot be opened";
    }
  }

  Future<void> launchAppleStore() async {
    String uri = "https://apps.apple.com/app/6747055050";
    if (await canLaunchUrl(Uri.parse(uri))) {
      await launchUrl(Uri.parse(uri));
    } else {
      CustomToast.showErrorToast('The AppleStore cannot be opened');
      throw "The AppleStore cannot be opened";
    }
  }

  Future<void> reviewApplication() async {
    try {
      if (Platform.isIOS) {
        await launchAppleStore();
      } else {
        await launchGooglePlay();
      }
    } catch (e) {
      debugPrint("Could not launch app: $e");
    }
  }

  Future<void> launchMapsWithCoordinates() async {
    String url = '';
    double lat = 21.85974907974343;
    double lng = 39.1933916159784;

    // For Android - Google Maps
    if (Platform.isAndroid) {
      url = 'https://maps.app.goo.gl/eH58JXA95LR7eMaQ6';
    }
    // For iOS - Apple Maps
    else if (Platform.isIOS) {
      url = 'https://maps.apple.com/?q=$lat,$lng';
    }

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  /// يفضّل فتح تطبيق واتساب مباشرة عبر `whatsapp://` على iOS وAndroid، ثم الرجوع إلى wa.me إن لزم.
  Future<void> launchWhatsApp(String phoneNumber) async {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      CustomToast.showErrorToast('تعذّر فتح واتساب: رقم غير صالح');
      return;
    }

    final encodedText = Uri.encodeComponent(_provideUsInformationProblems);
    final appUri = Uri.parse('whatsapp://send?phone=$digits&text=$encodedText');

    try {
      final opened = await launchUrl(appUri, mode: LaunchMode.externalApplication);
      if (opened) return;
    } catch (_) {}

    try {
      final waMe = Uri.parse('https://wa.me/$digits?text=$encodedText');
      final opened = await launchUrl(waMe, mode: LaunchMode.externalApplication);
      if (opened) return;
    } catch (_) {}

    try {
      final webUri = Uri.parse(
        'https://api.whatsapp.com/send/?phone=$digits&text=$encodedText',
      );
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      CustomToast.showErrorToast('تعذّر فتح واتساب');
    }
  }
}
