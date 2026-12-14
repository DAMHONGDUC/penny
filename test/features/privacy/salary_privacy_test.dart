import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/app.dart';
import 'package:penny/core/bootstrap/core_providers.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/core/theme/app_style.dart';
import 'package:penny/core/theme/app_theme.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/lock/domain/biometric_gate.dart';
import 'package:penny/features/lock/providers.dart';
import 'package:penny/features/privacy/providers.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:penny/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _FakeGate implements BiometricGate {
  _FakeGate(this.answer);

  bool answer;
  int asked = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> confirm(String reason) async {
    asked++;
    return answer;
  }
}

TransactionRecord _income(String categoryId) => TransactionRecord(
      id: categoryId,
      kind: CategoryKind.income,
      amount: 18000000,
      categoryId: categoryId,
      categoryName: categoryId,
      categoryIcon: categoryId,
      categoryRole: CategoryRole.spending,
      walletId: 'vcb',
      note: '',
      occurredAt: DateTime(2026, 12, 5),
    );

Future<List<Override>> _overrides({required bool faceId, required _FakeGate gate}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{PreferenceKeys.biometricLock: faceId});
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  return <Override>[preferencesProvider.overrideWithValue(prefs), biometricGateProvider.overrideWithValue(gate)];
}

void main() {
  test('only salary income counts as salary', () {
    expect(SalaryPrivacyController.isSalary(_income('salary')), isTrue);
    expect(SalaryPrivacyController.isSalary(_income('bonus')), isFalse);
  });

  test('without Face ID a reveal needs no confirmation, and leaving the app hides again', () async {
    final _FakeGate gate = _FakeGate(false);
    final ProviderContainer c = ProviderContainer(overrides: await _overrides(faceId: false, gate: gate));
    addTearDown(c.dispose);

    expect(c.read(salaryPrivacyProvider).masked, isTrue);
    expect(await c.read(salaryPrivacyProvider.notifier).reveal('r'), isTrue);
    expect(c.read(salaryPrivacyProvider).masked, isFalse);
    expect(gate.asked, 0);
    c.read(salaryPrivacyProvider.notifier).conceal();
    expect(c.read(salaryPrivacyProvider).masked, isTrue);
  });

  test('with Face ID a refused confirmation keeps salary hidden', () async {
    final _FakeGate gate = _FakeGate(false);
    final ProviderContainer c = ProviderContainer(overrides: await _overrides(faceId: true, gate: gate));
    addTearDown(c.dispose);

    expect(await c.read(salaryPrivacyProvider.notifier).reveal('r'), isFalse);
    expect(await c.read(salaryPrivacyProvider.notifier).toggle('r'), isFalse);
    expect(c.read(salaryPrivacyProvider).masked, isTrue);
    expect(gate.asked, 2);

    gate.answer = true;
    expect(await c.read(salaryPrivacyProvider.notifier).reveal('r'), isTrue);
    expect(c.read(salaryPrivacyProvider).masked, isFalse);

    // Hiding again needs no Face ID.
    expect(await c.read(salaryPrivacyProvider.notifier).toggle('r'), isTrue);
    expect(c.read(salaryPrivacyProvider).masked, isTrue);
    expect(gate.asked, 3);
  });

  testWidgets('a salary row starts hidden; its eye shows it and hides it again', (WidgetTester tester) async {
    final List<Override> overrides = await _overrides(faceId: false, gate: _FakeGate(true));

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: ScreenUtilInit(
          designSize: PennyApp.designSize,
          builder: (BuildContext _, Widget? _) => MaterialApp(
          theme: AppTheme.light(AppStyle.classic),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Column(children: <Widget>[TransactionTile(record: _income('salary')), TransactionTile(record: _income('bonus'))])),
          ),
        ),
      ),
    );

    expect(find.text('+${SalaryPrivacyController.dots}'), findsOneWidget);
    expect(find.textContaining('18.000.000'), findsOneWidget);
    await tester.tap(find.text('+${SalaryPrivacyController.dots}'));
    await tester.pump();
    expect(find.text('+${SalaryPrivacyController.dots}'), findsNothing);
    expect(find.textContaining('18.000.000'), findsNWidgets(2));
    // Only the salary row has an eye.
    expect(find.byIcon(AppIcons.visible), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.visible));
    await tester.pump();
    expect(find.text('+${SalaryPrivacyController.dots}'), findsOneWidget);
  });
}
