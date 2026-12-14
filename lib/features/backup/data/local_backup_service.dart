import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/backup_service.dart';
import 'penny_backup_codec.dart';

/// Backs up and restores every table of the on-device database.
final class LocalBackupService implements BackupService {
  const LocalBackupService(this._db);

  final AppDatabase _db;

  /// JSON keys of the payload; a test pins them so a rename cannot drop a table silently.
  static const String keySchema = 'schemaVersion';
  static const String keyTemplates = 'categoryTemplates';
  static const String keyMonthCategories = 'monthCategories';
  static const String keyMonths = 'months';
  static const String keyTransactions = 'transactions';
  static const String keyWallets = 'wallets';
  static const String keySavedQrs = 'savedQrs';
  static const String keyBudget = 'budgetSettings';
  static const String keyBudgetExcluded = 'budgetExcluded';
  static const String keyBudgetAlerts = 'budgetAlerts';
  static const String keyMerchants = 'merchants';

  /// Tables added in schema v2; a v1 backup has none of them.
  static const List<String> sinceV2 = <String>[keySavedQrs, keyBudget, keyBudgetExcluded, keyBudgetAlerts, keyMerchants];

  /// Values for columns a v1 backup does not carry.
  static const Map<String, Object?> transactionDefaultsV1 = <String, Object?>{'status': 'paid'};
  static const Map<String, Object?> categoryDefaultsV1 = <String, Object?>{'hidden': false};
  /// Before v8 a source had no kind; before v14 none was hidden.
  static const Map<String, Object?> walletDefaultsV8 = <String, Object?>{'kind': 'standard', 'hidden': false};

  /// Before v10 a fixed bill had no kind (it was an expense); before v13 no description.
  static const Map<String, Object?> savedQrDefaults = <String, Object?>{'kind': 'expense', 'description': ''};

  /// Before v11 a transaction had no title; its note was all it carried.
  static const Map<String, Object?> transactionDefaultsV11 = <String, Object?>{'title': ''};

  @override
  Future<Uint8List> export(String password) async {
    try {
      final List<TransactionRow> transactions = await _db.select(_db.ledgerTransactions).get();
      final Map<String, Object?> payload = <String, Object?>{
        keySchema: _db.schemaVersion,
        keyTemplates: _json(await _db.select(_db.categoryTemplates).get()),
        keyMonthCategories: _json(await _db.select(_db.monthCategories).get()),
        keyMonths: _json(await _db.select(_db.months).get()),
        keyTransactions: _json(transactions),
        keyWallets: _json(await _db.select(_db.wallets).get()),
        keySavedQrs: _json(await _db.select(_db.savedQrs).get()),
        keyBudget: _json(await _db.select(_db.budgetSettingsRows).get()),
        keyBudgetExcluded: _json(await _db.select(_db.budgetExcludedCategories).get()),
        keyBudgetAlerts: _json(await _db.select(_db.budgetAlerts).get()),
        keyMerchants: _json(await _db.select(_db.merchantCategories).get()),
      };
      final Uint8List bytes = await PennyBackupCodec.encode(payload, password);

      AppLogger.info(LogFlow.backup, 'export', <String, Object?>{'transactions': transactions.length, 'bytes': bytes.length});

      return bytes;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.backup, 'export failed', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<int> restore(Uint8List bytes, String password) async {
    try {
      final Map<String, Object?> payload = await PennyBackupCodec.decode(bytes, password);
      final List<Map<String, Object?>> transactions = _withDefaults(_rows(payload, keyTransactions), <String, Object?>{...transactionDefaultsV1, ...transactionDefaultsV11});

      await _db.transaction(() async {
        await _db.wipe(reseed: false);
        await _db.batch((Batch batch) {
          batch.insertAll(_db.categoryTemplates, _withDefaults(_rows(payload, keyTemplates), categoryDefaultsV1).map(CategoryTemplateRow.fromJson));
          batch.insertAll(_db.monthCategories, _withDefaults(_rows(payload, keyMonthCategories), categoryDefaultsV1).map(MonthCategoryRow.fromJson));
          batch.insertAll(_db.months, _rows(payload, keyMonths).map(MonthRow.fromJson));
          batch.insertAll(_db.ledgerTransactions, transactions.map(TransactionRow.fromJson));
          // Before v8 a source had no kind; it was an ordinary one.
          batch.insertAll(_db.wallets, _withDefaults(_rows(payload, keyWallets), walletDefaultsV8).map(WalletRow.fromJson));
          batch.insertAll(_db.savedQrs, _withDefaults(_optionalRows(payload, keySavedQrs), savedQrDefaults).map(SavedQrRow.fromJson));
          batch.insertAll(_db.budgetSettingsRows, _optionalRows(payload, keyBudget).map(BudgetSettingsRow.fromJson));
          batch.insertAll(_db.budgetExcludedCategories, _optionalRows(payload, keyBudgetExcluded).map(BudgetExcludedCategoryRow.fromJson));
          batch.insertAll(_db.budgetAlerts, _optionalRows(payload, keyBudgetAlerts).map(BudgetAlertRow.fromJson));
          batch.insertAll(_db.merchantCategories, _optionalRows(payload, keyMerchants).map(MerchantCategoryRow.fromJson));
        });
      });
      AppLogger.info(LogFlow.backup, 'restore', <String, Object?>{'transactions': transactions.length, 'bytes': bytes.length});

      return transactions.length;
    } on BackupWrongPassword {
      // Already logged by the codec; a wrong password is expected, not a failure to report.
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.backup, 'restore failed', error, stackTrace, <String, Object?>{'bytes': bytes.length});
      rethrow;
    }
  }

  List<Map<String, Object?>> _json(List<DataClass> rows) => rows.map((DataClass row) => row.toJson()).toList();

  /// v2 tables: a v1 backup simply has none.
  List<Map<String, Object?>> _optionalRows(Map<String, Object?> payload, String key) => payload.containsKey(key) ? _rows(payload, key) : <Map<String, Object?>>[];

  List<Map<String, Object?>> _withDefaults(List<Map<String, Object?>> rows, Map<String, Object?> defaults) =>
      rows.map((Map<String, Object?> row) => <String, Object?>{...defaults, ...row}).toList();

  List<Map<String, Object?>> _rows(Map<String, Object?> payload, String key) {
    final Object? value = payload[key];

    if (value is! List<Object?>) throw BackupInvalidFile('missing $key');

    return value.cast<Map<String, Object?>>();
  }
}
