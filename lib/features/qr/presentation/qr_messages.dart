import '../../../l10n/app_localizations.dart';
import '../domain/viet_qr.dart';

/// The words for a refused code.
final class QrMessages {
  static String of(AppLocalizations l10n, VietQrProblem problem) => switch (problem) {
        VietQrProblem.notEmv => l10n.qrInvalidEmv,
        VietQrProblem.badChecksum => l10n.qrInvalidChecksum,
        VietQrProblem.notVietQr || VietQrProblem.missingAccount => l10n.qrInvalidNetwork,
      };
}
