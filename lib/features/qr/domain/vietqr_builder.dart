import 'payment_qr.dart';

/// Writes a NAPAS bank transfer code (VietQR), tag by tag with its CRC, so a bank app reading it from Photos fills in
/// the bank, account, holder and the amount the user settled on in Penny.
abstract final class VietQrBuilder {
  static const String _napas = 'A000000727';
  static const String _transferService = 'QRIBFTTA';

  /// The code to hand the bank app: the scanned one when it already carries [amount], otherwise the same transfer
  /// rebuilt with [amount] added. Null when the code is not a bank transfer Penny can rebuild.
  static String? forPayment(PaymentQr qr, int amount) {
    if (qr.amount == amount) return qr.payload;
    final String? bin = qr.bankBin;
    final String? account = qr.accountNumber;

    if (bin == null || account == null) return null;

    return transfer(bankBin: bin, accountNumber: account, payeeName: qr.payeeName, amount: amount, purpose: qr.purpose, reference: qr.reference);
  }

  static String transfer({required String bankBin, required String accountNumber, String? payeeName, int? amount, String? purpose, String? reference}) {
    final String beneficiary = _field('00', bankBin) + _field('01', accountNumber);
    final String additional = (reference == null ? '' : _field('01', reference)) + (purpose == null ? '' : _field('08', purpose));
    final String body = <String>[
      _field('00', '01'),
      // 12: made for this one payment, since it carries the amount.
      _field('01', amount == null ? '11' : '12'),
      _field('38', _field('00', _napas) + _field('01', beneficiary) + _field('02', _transferService)),
      _field('53', '704'),
      if (amount != null) _field('54', '$amount'),
      _field('58', 'VN'),
      if (payeeName != null) _field('59', payeeName),
      if (additional.isNotEmpty) _field('62', additional),
      '6304',
    ].join();

    return body + crc16(body);
  }

  /// CRC-16/CCITT-FALSE, upper-case hex, as EMVCo requires.
  static String crc16(String data) {
    int crc = 0xFFFF;

    for (final int byte in data.codeUnits) {
      crc ^= byte << 8;
      for (int bit = 0; bit < 8; bit++) {
        crc = (crc & 0x8000) != 0 ? ((crc << 1) ^ 0x1021) & 0xFFFF : (crc << 1) & 0xFFFF;
      }
    }

    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }

  static String _field(String tag, String value) => '$tag${value.length.toString().padLeft(2, '0')}$value';
}
