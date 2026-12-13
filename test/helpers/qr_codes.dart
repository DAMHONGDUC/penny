/// EMVCo merchant-presented codes for tests, built tag by tag with a valid CRC.
abstract final class QrCodes {
  /// A NAPAS bank transfer code: what a Vietnamese banking app shows to receive money.
  static String bankTransfer({required String bankBin, required String accountNumber, String? payeeName, int? amount, String? purpose, String? reference}) {
    final String beneficiary = _field('00', bankBin) + _field('01', accountNumber);

    return emv(
      accountTag: '38',
      account: _field('00', 'A000000727') + _field('01', beneficiary) + _field('02', 'QRIBFTTA'),
      payeeName: payeeName,
      amount: amount,
      purpose: purpose,
      reference: reference,
    );
  }

  /// Any network's code: [account] goes in merchant account template [accountTag] (02–51).
  static String emv({required String accountTag, required String account, String? payeeName, int? amount, String? purpose, String? reference}) {
    final String additional = (reference == null ? '' : _field('01', reference)) + (purpose == null ? '' : _field('08', purpose));
    final String body = <String>[
      _field('00', '01'),
      _field('01', amount == null ? '11' : '12'),
      _field(accountTag, account),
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
