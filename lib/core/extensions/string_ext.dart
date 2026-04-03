extension StringExt on String {
  bool get isUrl =>
      startsWith('http://') || startsWith('https://');

  bool get isEmail =>
      startsWith('mailto:') ||
      (contains('@') && !contains(' ') && contains('.'));

  bool get isPhone =>
      startsWith('tel:') ||
      RegExp(r'^\+?[\d\s\-\(\)\.]{7,15}$').hasMatch(trim());

  String get domainFromUrl {
    try {
      return Uri.parse(this).host.replaceFirst('www.', '');
    } catch (_) {
      return this;
    }
  }

  String truncated(int maxLength) =>
      length > maxLength ? '${substring(0, maxLength)}…' : this;
}
