/// أداة موحّدة لبناء قائمة كلمات البحث (keywords) المخزّنة في Firestore.
///
/// تُستخدم لتمكين البحث الجزئي عبر `arrayContains`/`arrayContainsAny` في
/// مستندات تحتوي حقل `keywords` بدلاً من البحث بالاستعلامات الترتيبية على
/// الاسم الذي لا يدعم سوى البادئات.
class SearchKeywordsBuilder {
  const SearchKeywordsBuilder._();

  /// يبني قائمة الـ keywords من نص (مثل اسم الأداة).
  ///
  /// - يقصّ المسافات الزائدة.
  /// - يحوّل النص إلى أحرف صغيرة (مهم للحروف اللاتينية).
  /// - يقسّم النص إلى كلمات بحسب أيّ مسافة بيضاء.
  /// - يضيف النص الكامل المُطبَّع كـ keyword لدعم البحث بالعبارة كاملة.
  /// - يزيل التكرارات والكلمات الفارغة.
  ///
  /// مثال:
  /// ```
  /// SearchKeywordsBuilder.build('عازل مطاطي');
  /// // => ['عازل مطاطي', 'عازل', 'مطاطي']
  /// ```
  static List<String> build(String? input) {
    final normalized = _normalize(input);
    if (normalized.isEmpty) return const <String>[];

    final words = normalized
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);

    return <String>{normalized, ...words}.toList();
  }

  /// يطبّع نص الاستعلام بنفس قواعد بناء الـ keywords، لاستخدامه مع
  /// `arrayContains` بحيث يتطابق مع ما هو مخزّن في Firestore.
  static String normalizeQuery(String? input) => _normalize(input);

  static String _normalize(String? input) {
    if (input == null) return '';
    return input.trim().toLowerCase();
  }
}
