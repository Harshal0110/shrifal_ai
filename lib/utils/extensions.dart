// utils/extension.dart

extension CapitalizeWords on String {
  String capitalizeEachWord() {
    return trim()
        .split(RegExp(r'\s+'))
        .map((word) =>
    word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }
}
