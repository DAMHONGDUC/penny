/// Any scanned payment code. Penny never refuses a code: an EMVCo merchant-presented code gives up
/// what it carries (payee, amount, reference), a bank transfer code also its bank and account, and
/// any other text is still a payment the user fills in by hand.
final class PaymentQr {
  const PaymentQr({
    required this.payload,
    required this.merchantKey,
    this.isDynamic = false,
    this.payeeName,
    this.amount,
    this.purpose,
    this.reference,
    this.bankBin,
    this.accountNumber,
  });

  /// The exact text the code carried; kept so the same code can be shown again.
  final String payload;

  /// Key for remembering the category per payee; the same payee keeps it from one code to the next.
  final String merchantKey;

  /// EMVCo tag 01 = 12: generated for one payment.
  final bool isDynamic;

  /// EMVCo tag 59; many shop codes leave it out.
  final String? payeeName;

  /// EMVCo tag 54, whole đồng.
  final int? amount;

  /// EMVCo tag 62 / 08.
  final String? purpose;

  /// EMVCo tag 62 / 01 (bill number) or 05 (reference label).
  final String? reference;

  /// Bank and account, only for a bank transfer code (NAPAS 247).
  final String? bankBin;
  final String? accountNumber;

  bool get isBankTransfer => bankBin != null && accountNumber != null;

  /// An amount plus a one-time reference: paying it twice would fail or pay the wrong order (PLAN.md §2.8).
  bool get isOneTime => amount != null && reference != null;
}

/// Reads any QR text into a [PaymentQr].
final class PaymentQrReader {
  static const String tagFormat = '00';
  static const String tagInitiation = '01';
  static const String tagAmount = '54';
  static const String tagName = '59';
  static const String tagAdditional = '62';
  static const String dynamicInitiation = '12';

  /// EMVCo merchant account templates: card networks (02–25) and payment networks (26–51).
  static const int firstAccountTag = 2;
  static const int lastAccountTag = 51;

  /// NAPAS, the Vietnamese interbank network: its template names a bank and an account.
  static const String napasGuid = 'A000000727';

  static PaymentQr read(String raw) {
    final String payload = raw.trim();
    final Map<String, String>? fields = _tlv(payload);

    if (fields == null || fields[tagFormat] != '01') return PaymentQr(payload: payload, merchantKey: _hashKey(payload));
    final List<String> accounts = <String>[
      for (int tag = firstAccountTag; tag <= lastAccountTag; tag++)
        if (fields[tag.toString().padLeft(2, '0')] case final String value) value,
    ];
    final (String, String)? bank = _bankAccount(accounts);
    final Map<String, String> additional = _tlv(fields[tagAdditional] ?? '') ?? const <String, String>{};
    final String? amountText = fields[tagAmount];

    return PaymentQr(
      payload: payload,
      merchantKey: bank == null ? _hashKey(accounts.isEmpty ? payload : accounts.join('|')) : '${bank.$1}_${bank.$2}',
      isDynamic: fields[tagInitiation] == dynamicInitiation,
      payeeName: _nonEmpty(fields[tagName]),
      amount: amountText == null ? null : int.tryParse(amountText.split('.').first),
      purpose: _nonEmpty(additional['08']),
      reference: _nonEmpty(additional['01']) ?? _nonEmpty(additional['05']),
      bankBin: bank?.$1,
      accountNumber: bank?.$2,
    );
  }

  /// The bank BIN and account number from a NAPAS template, when one of [accounts] is.
  static (String, String)? _bankAccount(List<String> accounts) {
    for (final String account in accounts) {
      final Map<String, String>? template = _tlv(account);

      if (template == null || template['00'] != napasGuid) continue;
      final Map<String, String>? beneficiary = _tlv(template['01'] ?? '');
      final String? bin = _nonEmpty(beneficiary?['00']);
      final String? number = _nonEmpty(beneficiary?['01']);

      if (bin != null && number != null) return (bin, number);
    }

    return null;
  }

  /// FNV-1a, 64 bit: a short key safe as a document id, whatever the code's text holds.
  static String _hashKey(String text) {
    int hash = 0xcbf29ce484222325;

    for (final int unit in text.codeUnits) {
      hash ^= unit;
      hash *= 0x100000001b3;
    }

    // Two 32-bit halves: a Dart int is signed, so the full 64 bits would print with a minus sign.
    String half(int value) => value.toRadixString(16).padLeft(8, '0');

    return 'qr_${half(hash >>> 32)}${half(hash & 0xFFFFFFFF)}';
  }

  /// Tag, two-digit length, value; null when [data] is not laid out that way.
  static Map<String, String>? _tlv(String data) {
    final Map<String, String> fields = <String, String>{};
    int index = 0;

    while (index < data.length) {
      if (index + 4 > data.length) return null;
      final String tag = data.substring(index, index + 2);
      final int? length = int.tryParse(data.substring(index + 2, index + 4));

      if (length == null || index + 4 + length > data.length) return null;
      fields[tag] = data.substring(index + 4, index + 4 + length);
      index += 4 + length;
    }

    return fields;
  }

  static String? _nonEmpty(String? value) => value == null || value.trim().isEmpty ? null : value.trim();
}
