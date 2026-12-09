/// A parsed VietQR (NAPAS) code: EMVCo merchant-presented TLV with the transfer account in tag 38.
final class VietQr {
  const VietQr({
    required this.payload,
    required this.bankBin,
    required this.accountNumber,
    required this.isDynamic,
    this.accountName,
    this.amount,
    this.purpose,
    this.reference,
  });

  /// The exact text the code carried; kept so the same code can be shown again.
  final String payload;
  final String bankBin;
  final String accountNumber;

  /// Tag 01 = 12: generated for one payment.
  final bool isDynamic;

  /// Tag 59; many shop codes leave it out.
  final String? accountName;

  /// Tag 54, whole đồng.
  final int? amount;

  /// Tag 62 / 08.
  final String? purpose;

  /// Tag 62 / 01 (bill number) or 05 (reference label).
  final String? reference;

  /// An amount plus a one-time reference: paying it twice would fail or pay the wrong order (PLAN.md §2.8).
  bool get isOneTime => amount != null && reference != null;

  /// Key for remembering the category per payee.
  String get merchantKey => '${bankBin}_$accountNumber';
}

/// Why a scanned code was refused.
enum VietQrProblem { notEmv, badChecksum, notVietQr, missingAccount }

final class VietQrInvalid implements Exception {
  const VietQrInvalid(this.problem);

  final VietQrProblem problem;

  @override
  String toString() => 'VietQrInvalid(${problem.name})';
}

/// Reads and writes VietQR payloads.
final class VietQrCodec {
  static const String napasGuid = 'A000000727';
  static const String tagFormat = '00';
  static const String tagInitiation = '01';
  static const String tagMerchantAccount = '38';
  static const String tagCurrency = '53';
  static const String tagAmount = '54';
  static const String tagCountry = '58';
  static const String tagName = '59';
  static const String tagAdditional = '62';
  static const String tagCrc = '63';
  static const String dynamicInitiation = '12';
  static const String staticInitiation = '11';
  static const String currencyVnd = '704';

  /// NAPAS service code for a transfer to an account number.
  static const String serviceToAccount = 'QRIBFTTA';

  static VietQr parse(String raw) {
    final String payload = raw.trim();
    final Map<String, String> fields = _tlv(payload);

    if (fields[tagFormat] != '01' || !fields.containsKey(tagCrc)) throw const VietQrInvalid(VietQrProblem.notEmv);
    final int crcStart = payload.length - 4;

    if (payload.substring(crcStart).toUpperCase() != crc16(payload.substring(0, crcStart))) throw const VietQrInvalid(VietQrProblem.badChecksum);
    final String? account = fields[tagMerchantAccount];

    if (account == null) throw const VietQrInvalid(VietQrProblem.notVietQr);
    final Map<String, String> merchant = _tlv(account);

    if (merchant['00'] != napasGuid) throw const VietQrInvalid(VietQrProblem.notVietQr);
    final Map<String, String> beneficiary = _tlv(merchant['01'] ?? '');
    final String? bin = beneficiary['00'];
    final String? number = beneficiary['01'];

    if (bin == null || number == null || bin.isEmpty || number.isEmpty) throw const VietQrInvalid(VietQrProblem.missingAccount);
    final Map<String, String> additional = _tlv(fields[tagAdditional] ?? '');
    final String? amountText = fields[tagAmount];

    return VietQr(
      payload: payload,
      bankBin: bin,
      accountNumber: number,
      isDynamic: fields[tagInitiation] == dynamicInitiation,
      accountName: _nonEmpty(fields[tagName]),
      amount: amountText == null ? null : int.tryParse(amountText.split('.').first),
      purpose: _nonEmpty(additional['08']),
      reference: _nonEmpty(additional['01']) ?? _nonEmpty(additional['05']),
    );
  }

  /// A transfer code to [accountNumber]; static unless [amount] is given.
  static String encode({required String bankBin, required String accountNumber, int? amount, String? accountName, String? purpose, String? reference}) {
    final String beneficiary = _field('00', bankBin) + _field('01', accountNumber);
    final String merchant = _field('00', napasGuid) + _field('01', beneficiary) + _field('02', serviceToAccount);
    final String additional = (reference == null ? '' : _field('01', reference)) + (purpose == null ? '' : _field('08', purpose));
    final String body = _field(tagFormat, '01') +
        _field(tagInitiation, amount == null ? staticInitiation : dynamicInitiation) +
        _field(tagMerchantAccount, merchant) +
        _field(tagCurrency, currencyVnd) +
        (amount == null ? '' : _field(tagAmount, '$amount')) +
        _field(tagCountry, 'VN') +
        (accountName == null ? '' : _field(tagName, accountName)) +
        (additional.isEmpty ? '' : _field(tagAdditional, additional)) +
        '${tagCrc}04';

    return body + crc16(body);
  }

  /// CRC-16/CCITT-FALSE as EMVCo requires, upper-case hex.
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

  static Map<String, String> _tlv(String data) {
    final Map<String, String> fields = <String, String>{};
    int index = 0;

    while (index < data.length) {
      if (index + 4 > data.length) throw const VietQrInvalid(VietQrProblem.notEmv);
      final String tag = data.substring(index, index + 2);
      final int? length = int.tryParse(data.substring(index + 2, index + 4));

      if (length == null || index + 4 + length > data.length) throw const VietQrInvalid(VietQrProblem.notEmv);
      fields[tag] = data.substring(index + 4, index + 4 + length);
      index += 4 + length;
    }

    return fields;
  }

  static String? _nonEmpty(String? value) => value == null || value.trim().isEmpty ? null : value.trim();
}
