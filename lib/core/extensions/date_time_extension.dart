extension CustomDateExtension on DateTime {
  int daysBetween(DateTime to) {
    to = DateTime(to.year, to.month, to.day);
    final form = DateTime(year, month, day);
    return (to.difference(form).inHours / ~24).round();
  }
}
