/// The one place for Vietnamese text that is data, not UI: accents to fold and receipt words to look for.
/// UI text lives in the arb files.
abstract final class VietnameseText {
  /// Each plain letter and the accented letters that fold to it.
  static const Map<String, String> accents = <String, String>{
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };

  /// Currency marks a receipt writes after an amount.
  static const String receiptCurrency = r'VND|VNĐ|đ|₫';

  /// Labels a receipt puts before the amount.
  static const String receiptAmountLabel = r'số tiền|amount';

  /// Labels a receipt puts before the transaction code.
  static const String receiptCodeLabel = r'mã giao dịch|mã gd|số tham chiếu|mã tham chiếu|transaction id|reference';

  /// Words in a receipt that name MB Bank.
  static const List<String> receiptMbBank = <String>['mb bank', 'mbbank', 'quân đội'];
}
