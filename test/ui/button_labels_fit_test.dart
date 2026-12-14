import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/l10n/app_localizations.dart';

/// The room a label gets inside an [AppButton], on the 390-wide design frame: the screen less the two 20 gutters,
/// shared by the row's buttons with a 20 gap between them, less the button's own 20 padding each side, less 28 for an icon.
const double _full = 390 - 40 - 40;
const double _fullIcon = _full - 28;
const double _pair = (390 - 40 - 20) / 2 - 40;
const double _pairIcon = _pair - 28;
const double _triple = (390 - 40 - 40) / 3 - 40;

/// A pair inside a card (the credit card's balance editor): the card's 12 padding each side comes off too.
const double _cardPair = (390 - 40 - 24 - 20) / 2 - 40;

/// Every button label, by the room the tightest place it is shown gives it.
List<(String, double)> _labels(AppLocalizations l10n) => <(String, double)>[
  // Three in the transaction detail's bottom row, when it has a bill photo.
  (l10n.commonDelete, _triple),
  (l10n.detailRemovePhoto, _triple),
  (l10n.detailReplace, _triple),
  // Two to a row, with an icon.
  (l10n.categoriesRestore, _pairIcon),
  (l10n.addNewCategory, _pairIcon),
  (l10n.detailAddPhoto, _pairIcon),
  (l10n.scanFromPhoto, _pairIcon),
  (l10n.scanReceiptShoot, _pairIcon),
  (l10n.scanFixedExpenses, _pairIcon),
  (l10n.confirmMarkPaid, _pairIcon),
  (l10n.confirmPayButton, _pairIcon),
  (l10n.walletPayCard, _pairIcon),
  (l10n.fixedMarkSpent, _pairIcon),
  (l10n.fixedMarkReceived, _pairIcon),
  (l10n.applePayCopy, _pairIcon),
  (l10n.applePayAddShortcut, _pairIcon),
  // Two to a row, text only.
  (l10n.applePayTry, _pair),
  (l10n.filterReset, _pair),
  (l10n.filterShow, _pair),
  (l10n.rangeApply, _pair),
  (l10n.commonCancel, _cardPair),
  (l10n.commonSave, _pair),
  (l10n.onboardingSkip, _pair),
  (l10n.onboardingNext, _pair),
  (l10n.onboardingStart, _pair),
  (l10n.pendingPaid, _pair),
  (l10n.pendingNotThis, _pair),
  (l10n.walletUpdateOwed, _cardPair),
  (l10n.settingsBackup, _cardPair),
  (l10n.settingsRestore, _cardPair),
  // One to a row.
  (l10n.fixedIncomeAdd, _fullIcon),
  (l10n.fixedBillAdd, _fullIcon),
  (l10n.fixedBillSaveNew, _full),
  (l10n.fixedBillScan, _fullIcon),
  (l10n.fixedBillRescan, _fullIcon),
  (l10n.fixedBillSaveQr, _fullIcon),
  (l10n.storageSignInApple, _full),
  (l10n.storageSignInGoogle, _full),
  (l10n.detailCamera, _fullIcon),
  (l10n.detailLibrary, _fullIcon),
  (l10n.receiptFromPhoto, _fullIcon),
  (l10n.applePayOpenShortcuts, _full),
  (l10n.catAdd, _full),
  (l10n.walletAdd, _fullIcon),
  (l10n.walletAddCard, _fullIcon),
  (l10n.savingsAddAction, _fullIcon),
  (l10n.investAddAction, _fullIcon),
  (l10n.backupExport, _fullIcon),
  (l10n.exportButton, _fullIcon),
  (l10n.syncNow, _fullIcon),
  (l10n.syncRunning, _fullIcon),
  (l10n.notifMarkAll, _fullIcon),
  (l10n.lockUnlock, _fullIcon),
  (l10n.permissionOpenSettings, _full),
  (l10n.permissionLater, _full),
  (l10n.budgetOff, _fullIcon),
];

void main() {
  test('every button label fits its button whole, in Vietnamese and English, with no ellipsis', () async {
    // The app's own semibold face: the test font's square glyphs would say nothing about real widths.
    final FontLoader font = FontLoader('BeVietnamPro')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(File('assets/fonts/BeVietnamPro-SemiBold.ttf').readAsBytesSync())));
    await font.load();

    final List<String> tooWide = <String>[];

    for (final Locale locale in AppLocalizations.supportedLocales) {
      for (final (String label, double room) in _labels(lookupAppLocalizations(locale))) {
        final TextPainter painter = TextPainter(
          text: TextSpan(text: label, style: const TextStyle(fontFamily: 'BeVietnamPro', fontSize: 15, fontWeight: FontWeight.w600)),
          textDirection: TextDirection.ltr,
        )..layout();

        if (painter.width > room) tooWide.add('${locale.languageCode} "$label": ${painter.width.round()} > ${room.round()}');
        painter.dispose();
      }
    }

    expect(tooWide, isEmpty);
  });
}
