import 'package:intl/intl.dart' as intl;
import 'package:intl/intl.dart';

extension CustomFormatDate on String? {

  ///format data for year - month -day -hour
  String formatDateTime() {
    DateTime dateTime = DateTime.parse(this!).toLocal();
    String formatString = 'MM/dd/ h:mm a';
    if (!isCurrentYear(dateTime.year)) {
      formatString = 'yyyy/MM/dd/ h:mm a';
    }
    final intl.DateFormat formatter = intl.DateFormat(formatString, 'ar');
    return formatter.format(dateTime);
  }

  bool isNetworkImages() => this != null && this!.startsWith('https');

  String formatDateTimeArabic() {
    return intl.DateFormat.yMd('ar').format(DateTime.parse(this!));
  }

  bool isCurrentYear(int year) {
    DateTime now = DateTime.now();
    final check = DateTime(year).difference(DateTime(now.year));
    if (check.toString().startsWith('0')) {
      return true;
    } else {
      return false;
    }
  }

  String formatNumberWithSlash() {
    String formattedPhoneNumber =
        "${this!.substring(0, 3)}-${this!.substring(3, 6)}-${this!.substring(6, this!.length)}";
    return formattedPhoneNumber; // example result ===> 773-228-315
  }

  /// Returns true if given String is null or isEmpty
  bool get isEmptyOrNull =>
      this == null || (this != null && this!.isEmpty) || (this != null && this! == 'null');

  // Check null string, return given value if null
  String validate({String value = ''}) {
    if (isEmptyOrNull) {
      return value;
    } else {
      return this!;
    }
  }

  /// This is convert english number to arabic number
  String toArabicNumber(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const farsi = ['۰', '۱', '۲', '۳', '٤', '٥', '٦', '۷', '۸', '۹'];

    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(english[i], farsi[i]);
    }

    return input;
  }

  /// Custom method Time Show  (Display Example  ==> 'Today 7:00 PM')
  String timeAgo(DateTime d) {
    Duration diff = DateTime.now().difference(d);
    if (diff.inDays > 365) {
      return toArabicNumber(
          "منذ ${(diff.inDays / 365).floor()} ${(diff.inDays / 365).floor() == 1 ? "سنة" : "سنوات"}");
    }
    if (diff.inDays > 30) {
      return toArabicNumber(
          "منذ ${(diff.inDays / 30).floor()} ${(diff.inDays / 30).floor() == 1 ? "شهر" : "أشهر"}");
    }
    if (diff.inDays > 7) {
      return toArabicNumber(
          "منذ ${(diff.inDays / 7).floor()} ${(diff.inDays / 7).floor() == 1 ? "اسبوع" : "اسابيع"}");
    }
    if (diff.inDays > 0) {
      return toArabicNumber(DateFormat.E('ar').add_jm().format(d));
    }
    if (diff.inHours > 0) {
      return toArabicNumber("اليوم ${DateFormat('jm', 'ar').format(d)}");
    }
    if (diff.inMinutes > 0) {
      return toArabicNumber("منذ ${diff.inMinutes} ${diff.inMinutes == 1 ? "دقيقة" : "دقائق"} ");
    }
    return "الان";
  }

  ///Name Abbreviation
  String? getFirstAndSecondName({String value = '', int countTack = 2}) {
    List<String> names = this?.split(" ") ?? [];
    if (names.length > 3) {
      List<String> firstThreeNames = names.take(countTack).toList();

      return firstThreeNames.join(" ");
    } else {
      return this;
    }
  }

  String? getFirstAndLastName({String value = '', int countTack = 2}) {
    List<String> names = this?.split(" ") ?? [];
    if (names.length > 3) {
      return '${names.first} ${names.last}';
    } else {
      return this;
    }
  }

  RegExp get isContainsLink {
    return RegExp(
      r'((http:\/\/www\.|https:\/\/www\.|http:\/\/|https:\/\/)?([a-z0-9]+([-\.]{1}[a-z0-9]+)*\.[a-z]{2,5})(:[0-9]{1,5})?(\/\S*)?)',
      caseSensitive: false,
      multiLine: true,
    );
  }

  bool isNullOrEmpty() => this == null || this!.isEmpty || this == '';

}
