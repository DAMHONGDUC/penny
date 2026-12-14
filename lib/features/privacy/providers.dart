import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logging/app_logger.dart';
import '../lock/providers.dart';
import '../transactions/domain/entities/transaction_record.dart';

final NotifierProvider<SalaryPrivacyController, SalaryPrivacy> salaryPrivacyProvider =
    NotifierProvider<SalaryPrivacyController, SalaryPrivacy>(SalaryPrivacyController.new);

/// Whether salary amounts were shown for this visit. Salary is always hidden until its eye is tapped.
final class SalaryPrivacy {
  const SalaryPrivacy({required this.revealed});

  final bool revealed;

  bool get masked => !revealed;
}

/// Salary amounts start hidden; the eye beside one shows or hides every salary. With the Face ID lock on, showing
/// asks Face ID first; without it the eye just toggles. They hide again whenever Penny leaves the screen.
class SalaryPrivacyController extends Notifier<SalaryPrivacy> {
  /// The default salary category's id and icon key (`DefaultCategories`).
  static const String salaryKey = 'salary';

  /// What a masked amount shows instead of its digits.
  static const String dots = '••••••';

  static bool isSalary(TransactionRecord record) => record.isIncome && (record.categoryId == salaryKey || record.categoryIcon == salaryKey);

  @override
  SalaryPrivacy build() => const SalaryPrivacy(revealed: false);

  Future<bool> reveal(String reason) async {
    if (!state.masked) return true;
    if (!await _confirm(reason)) return false;
    state = const SalaryPrivacy(revealed: true);
    AppLogger.info(LogFlow.lock, 'salary revealed', <String, Object?>{'faceId': ref.read(lockProvider).enabled});

    return true;
  }

  void conceal() {
    if (state.revealed) {
      state = const SalaryPrivacy(revealed: false);
      AppLogger.info(LogFlow.lock, 'salary concealed');
    }
  }

  /// The eye: hiding needs nothing, showing goes through [reveal].
  Future<bool> toggle(String reason) async {
    if (state.masked) return reveal(reason);
    conceal();

    return true;
  }

  Future<bool> _confirm(String reason) async {
    if (!ref.read(lockProvider).enabled) return true;

    return ref.read(biometricGateProvider).confirm(reason);
  }
}
