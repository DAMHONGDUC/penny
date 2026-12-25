import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_palette.dart';
import 'package:penny/core/utils/month_utils.dart';
import 'package:penny/core/widgets/app_draggable_sheet.dart';
import 'package:penny/core/widgets/app_primitives.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/categories/providers.dart';
import 'package:penny/features/quick_note/presentation/note_edit_sheet.dart';
import 'package:penny/features/quick_note/presentation/quick_note_screen.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/features/transactions/presentation/add_transaction_screen.dart';
import 'package:penny/features/transactions/presentation/widgets/category_picker_card.dart';
import 'package:penny/features/transactions/presentation/widgets/wallet_picker.dart';
import 'package:penny/features/transactions/providers.dart';

import '../helpers/test_app.dart';

void main() {
  final Finder sheet = find.byType(NoteEditSheet);
  final Finder page = find.byType(AddTransactionScreen);
  final Finder surface = find.descendant(of: find.byType(AppDraggableSheet), matching: find.byType(Material)).first;
  Finder inSheet(Finder finder) => find.descendant(of: sheet, matching: finder);
  Finder inPage(Finder finder) => find.descendant(of: page, matching: finder);

  Future<List<TransactionRecord>> saved(WidgetTester tester, TestApp app) async =>
      (await tester.runAsync(() => app.container(tester).read(transactionRepositoryProvider).listBetween(DateTime(2000), DateTime(2100))))!;

  /// The loading ring never settles, so time and the database move in turns until it is gone.
  Future<void> write(WidgetTester tester, String text) async {
    await tester.enterText(find.descendant(of: find.byType(QuickNoteScreen), matching: find.byType(TextField)).last, text);
    await tester.tap(find.bySemanticsLabel('Gửi'));
    for (int i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      if (i > 3 && find.byType(AppLoading).evaluate().isEmpty) break;
    }
    await TestApp.settle(tester);
  }

  Future<TestApp> openSheet(WidgetTester tester, {Map<String, Object> preferences = const <String, Object>{}}) async {
    final TestApp app = await TestApp.pump(tester, preferences: preferences);

    await app.open(tester, AppRoutes.quickNote);
    await write(tester, 'phở 45k');

    return app;
  }

  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  /// A finger on the grabber, already past the slop so every later move counts.
  Future<TestGesture> grab(WidgetTester tester, {bool up = true}) async {
    final TestGesture finger = await tester.startGesture(tester.getRect(surface).topCenter + const Offset(0, 8));

    await finger.moveBy(Offset(0, up ? -20 : 20));
    await tester.pump();

    return finger;
  }

  /// Up in steps until the sheet has turned into the page.
  Future<void> dragToTop(WidgetTester tester) async {
    final TestGesture finger = await grab(tester);

    for (int i = 0; i < 40 && page.evaluate().isEmpty; i++) {
      await finger.moveBy(const Offset(0, -40));
      await tester.pump();
    }
    await finger.up();
    await TestApp.settle(tester);
  }

  testWidgets('the sheet has the page\'s colour, follows the finger and settles back', (WidgetTester tester) async {
    for (final ThemeMode mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      tester.platformDispatcher.platformBrightnessTestValue = mode == ThemeMode.dark ? Brightness.dark : Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final TestApp app = await openSheet(tester);
      final AppPalette palette = tester.element(sheet).palette;
      final Rect rest = tester.getRect(surface);

      expect(palette, mode == ThemeMode.dark ? AppPalette.dark : AppPalette.light);
      expect(tester.widget<Material>(surface).color, palette.background);
      final TestGesture finger = await grab(tester);
      await finger.moveBy(const Offset(0, -60));
      await tester.pump();
      expect(tester.getRect(surface).top, moreOrLessEquals(rest.top - 60, epsilon: 1));
      expect(tester.getRect(surface).bottom, moreOrLessEquals(rest.bottom, epsilon: 1));
      expect(page, findsNothing);
      await finger.up();
      await TestApp.settle(tester);
      expect(tester.getRect(surface), rest);
      expect(sheet, findsOneWidget);
      await app.close(tester);
    }
  });

  ScrollPosition fields(WidgetTester tester) =>
      tester.state<ScrollableState>(find.descendant(of: inSheet(find.byType(SingleChildScrollView)), matching: find.byType(Scrollable)).first).position;

  /// A finger moving up in steps, a frame between each as on a phone, then lifted.
  Future<void> swipeUp(WidgetTester tester, Offset from, double distance) async {
    final TestGesture finger = await tester.startGesture(from);

    await finger.moveBy(const Offset(0, -20));
    await tester.pump();
    for (double done = 0; done < distance; done += 20) {
      await finger.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await finger.up();
    await TestApp.settle(tester);
  }

  for (final bool reduced in <bool>[false, true]) {
    testWidgets('the fields stay scrolled after a release short of the top, reduced motion $reduced', (WidgetTester tester) async {
      if (reduced) reduceMotion(tester);
      final TestApp app = await openSheet(tester);
      final Finder list = inSheet(find.byType(SingleChildScrollView));
      final ScrollPosition position = fields(tester);
      final Rect rest = tester.getRect(surface);
      final double end = position.maxScrollExtent;

      expect(end, greaterThan(0));
      await swipeUp(tester, tester.getCenter(list), 100);
      expect(page, findsNothing);
      expect(tester.getRect(surface), rest);
      expect(position.pixels, moreOrLessEquals(end, epsilon: 0.5));
      // Part way down, a drag on the header moves the sheet and leaves them there.
      position.jumpTo(end / 2);
      await tester.pump();
      await swipeUp(tester, rest.topCenter + const Offset(0, 8), 60);
      expect(position.pixels, moreOrLessEquals(end / 2, epsilon: 0.5));
      // The next scroll is the finger's again.
      await tester.drag(list, const Offset(0, 300));
      await TestApp.settle(tester);
      expect(position.pixels, 0);
      await app.close(tester);
    });
  }

  testWidgets('a drag on the fields moves the sheet once they are at their end', (WidgetTester tester) async {
    final TestApp app = await openSheet(tester);
    final Finder list = inSheet(find.byType(SingleChildScrollView));
    final ScrollPosition position = tester.state<ScrollableState>(find.descendant(of: list, matching: find.byType(Scrollable)).first).position;
    final double top = tester.getRect(surface).top;

    position.jumpTo(position.maxScrollExtent);
    final TestGesture finger = await tester.startGesture(tester.getCenter(list));
    await finger.moveBy(const Offset(0, -20));
    await finger.moveBy(const Offset(0, -60));
    await tester.pump();
    expect(tester.getRect(surface).top, lessThan(top - 30));
    await finger.moveBy(const Offset(0, -600));
    await finger.up();
    await TestApp.settle(tester);
    expect(page, findsOneWidget);
    await app.close(tester);
  });

  /// What the eye gets from [finder]: nothing once hidden, else the product of the fades over it.
  double shown(WidgetTester tester, Finder finder) {
    if (finder.evaluate().isEmpty) return 0;
    double opacity = 1;

    tester.element(finder).visitAncestorElements((Element ancestor) {
      final Widget widget = ancestor.widget;

      if (widget is FadeTransition) opacity *= widget.opacity.value;
      if (widget is Visibility && !widget.visible) opacity = 0;

      return true;
    });

    return opacity;
  }

  double corner(WidgetTester tester) => ((tester.widget<Material>(surface).shape! as RoundedRectangleBorder).borderRadius as BorderRadius).topLeft.x;

  testWidgets('dragged to the top it cross-fades into the screen: no blank frame and no corner snapping', (WidgetTester tester) async {
    final TestApp app = await openSheet(tester);
    final List<double> corners = <double>[corner(tester)];
    final List<double> fades = <double>[];
    final TestGesture finger = await grab(tester);

    for (int i = 0; i < 100 && page.evaluate().isEmpty; i++) {
      await finger.moveBy(const Offset(0, -10));
      await tester.pump();
      if (sheet.evaluate().isNotEmpty) corners.add(corner(tester));
    }
    expect(page, findsOneWidget);
    await finger.up();
    for (int i = 0; i < 30; i++) {
      final double over = shown(tester, page);

      // The sheet counts only while the screen above it lets it through.
      expect(shown(tester, sheet) > 0 && over < 1 || over > 0, isTrue, reason: 'blank at frame $i');
      if (sheet.evaluate().isNotEmpty) corners.add(corner(tester));
      fades.add(over);
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(fades.where((double value) => value > 0 && value < 1), isNotEmpty);
    expect(fades.last, 1);
    for (int i = 1; i < corners.length; i++) {
      expect((corners[i] - corners[i - 1]).abs(), lessThan(4), reason: 'corner snapped at step $i');
    }
    expect(corners.last, lessThan(1));
    await TestApp.settle(tester);
    expect(sheet, findsNothing);
    await app.close(tester);
  });

  testWidgets('dragged to the top it becomes the add screen with every value, and Save marks the card', (WidgetTester tester) async {
    final TestApp app = await openSheet(tester);

    await tester.enterText(inSheet(find.byType(EditableText)).first, '52000');
    await tester.enterText(inSheet(find.byType(EditableText)).at(1), 'Phở Thìn');
    final List<Category> categories = (await tester.runAsync(() => app.container(tester).read(monthCategoriesProvider((MonthUtils.currentKey(), CategoryKind.expense)).future)))!;
    tester.widget<CategoryPickerCard>(inSheet(find.byType(CategoryPickerCard))).onSelected(categories.firstWhere((Category c) => c.id == 'coffee'));
    final WalletPicker picker = tester.widget<WalletPicker>(inSheet(find.byType(WalletPicker)));
    final String other = picker.wallets.firstWhere((Wallet w) => w.id != picker.selectedId).id;
    picker.onChanged(other);
    await TestApp.settle(tester);

    final TestGesture finger = await grab(tester);
    for (int i = 0; i < 40 && page.evaluate().isEmpty; i++) {
      await finger.moveBy(const Offset(0, -40));
      await tester.pump();
    }
    // No second page slides in: from its first frame it stands where it stays.
    expect(tester.getTopLeft(page), Offset.zero);
    await finger.up();
    await TestApp.settle(tester);
    expect(tester.getTopLeft(page), Offset.zero);
    expect(sheet, findsNothing);
    expect(inPage(find.text('52.000')), findsOneWidget);
    expect(inPage(find.text('Phở Thìn')), findsOneWidget);
    expect(tester.widget<WalletPicker>(inPage(find.byType(WalletPicker))).selectedId, other);
    expect(tester.widget<CategoryPickerCard>(inPage(find.byType(CategoryPickerCard))).selectedId, 'coffee');
    await tester.tap(find.text('Lưu').last);
    await TestApp.settle(tester);
    expect(page, findsNothing);
    expect(find.text('Đã lưu'), findsOneWidget);
    final TransactionRecord record = (await saved(tester, app)).single;

    expect((record.title, record.amount, record.categoryId, record.walletId), ('Phở Thìn', 52000, 'coffee', other));
    expect(DateUtils.isSameDay(record.occurredAt, DateTime.now()), isTrue);
    await app.close(tester);
  });

  testWidgets('closing the page without saving leaves the card to save', (WidgetTester tester) async {
    final TestApp app = await openSheet(tester);

    await dragToTop(tester);
    expect(page, findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Đóng').last);
    await TestApp.settle(tester);
    expect(page, findsNothing);
    expect(sheet, findsNothing);
    expect(find.text('Đã lưu'), findsNothing);
    expect(find.text('Lưu'), findsOneWidget);
    expect(await saved(tester, app), isEmpty);
    await app.close(tester);
  });

  testWidgets('the page it becomes still closes by swiping back on iOS', (WidgetTester tester) async {
    final TestApp app = await openSheet(tester);

    await dragToTop(tester);
    expect(page, findsOneWidget);
    await tester.dragFrom(const Offset(4, 420), const Offset(320, 0));
    await TestApp.settle(tester);
    expect(page, findsNothing);
    expect(find.text('Lưu'), findsOneWidget);
    await app.close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a picked category and the day said are not replaced by history', (WidgetTester tester) async {
    final TestApp app = await openSheet(tester);

    // History now says "phở" is eaten out.
    await tester.tap(find.text('Lưu').last);
    await TestApp.settle(tester);
    final String usual = (await saved(tester, app)).single.categoryId;
    await write(tester, 'hôm qua phở 30k');
    final List<Category> categories = (await tester.runAsync(() => app.container(tester).read(monthCategoriesProvider((MonthUtils.currentKey(), CategoryKind.expense)).future)))!;
    final String picked = usual == 'coffee' ? categories.firstWhere((Category c) => c.id != usual).id : 'coffee';
    tester.widget<CategoryPickerCard>(inSheet(find.byType(CategoryPickerCard))).onSelected(categories.firstWhere((Category c) => c.id == picked));
    await tester.pump();
    await tester.tap(find.text('Thêm chi tiết'));
    await TestApp.settle(tester);

    expect(tester.widget<CategoryPickerCard>(inPage(find.byType(CategoryPickerCard))).selectedId, picked);
    await tester.tap(find.text('Lưu').last);
    await TestApp.settle(tester);
    final TransactionRecord record = (await saved(tester, app)).firstWhere((TransactionRecord r) => r.amount == 30000);

    expect(record.categoryId, picked);
    expect(DateUtils.isSameDay(record.occurredAt, DateTime.now().subtract(const Duration(days: 1))), isTrue);
    await app.close(tester);
  });

  testWidgets('dragged down it closes, and the card keeps the changes', (WidgetTester tester) async {
    final TestApp app = await openSheet(tester);

    await tester.enterText(inSheet(find.byType(EditableText)).at(1), 'Phở Thìn');
    await tester.pump();
    final TestGesture finger = await grab(tester, up: false);
    await finger.moveBy(const Offset(0, 40));
    await tester.pump();
    await finger.up();
    await TestApp.settle(tester);
    // Too short to close.
    expect(sheet, findsOneWidget);
    await tester.drag(find.text('Kiểm tra giao dịch'), const Offset(0, 400));
    await TestApp.settle(tester);
    expect(sheet, findsNothing);
    expect(page, findsNothing);
    expect(find.text('Phở Thìn'), findsOneWidget);
    expect(await saved(tester, app), isEmpty);
    await app.close(tester);
  });

  testWidgets('with the keyboard up the fields scroll and the typed one stays above it', (WidgetTester tester) async {
    final TestApp app = await openSheet(tester);
    const double keyboard = 336;

    addTearDown(tester.view.resetViewInsets);
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard * 3);
    await tester.showKeyboard(inSheet(find.byType(EditableText)).at(1));
    await TestApp.settle(tester);
    final double above = tester.view.physicalSize.height / 3 - keyboard;

    expect(tester.getRect(inSheet(find.byType(EditableText)).at(1)).bottom, lessThanOrEqualTo(above));
    final Finder list = inSheet(find.byType(SingleChildScrollView));
    final ScrollPosition position = tester.state<ScrollableState>(find.descendant(of: list, matching: find.byType(Scrollable)).first).position;
    final double top = tester.getRect(surface).top;

    expect(position.maxScrollExtent, greaterThan(0));
    position.jumpTo(0);
    await tester.drag(list, const Offset(0, -120));
    await TestApp.settle(tester);
    expect(position.pixels, greaterThan(0));
    expect(tester.getRect(surface).top, top);
    expect(page, findsNothing);
    await app.close(tester);
  });

  testWidgets('with the keyboard up a drag puts it away first, then moves the sheet with no jump', (WidgetTester tester) async {
    final TestApp app = await openSheet(tester);
    final Rect rest = tester.getRect(surface);

    addTearDown(tester.view.resetViewInsets);
    await tester.showKeyboard(inSheet(find.byType(EditableText)).at(1));
    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    await TestApp.settle(tester);
    final Rect typing = tester.getRect(surface);
    final TestGesture finger = await grab(tester);

    await finger.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(tester.getRect(surface), typing);
    expect(tester.testTextInput.isVisible, isFalse);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
    expect(tester.getRect(surface), rest);
    await finger.moveBy(const Offset(0, -60));
    await tester.pump();
    expect(tester.getRect(surface).top, moreOrLessEquals(rest.top - 60, epsilon: 1));
    await finger.up();
    await TestApp.settle(tester);
    expect(tester.getRect(surface), rest);
    await app.close(tester);
  });

  testWidgets('with Reduce Motion the drag still works and nothing moves by itself', (WidgetTester tester) async {
    reduceMotion(tester);
    final TestApp app = await openSheet(tester);
    final Rect rest = tester.getRect(surface);
    TestGesture finger = await grab(tester);

    await finger.moveBy(const Offset(0, -60));
    await tester.pump();
    expect(tester.getRect(surface).top, moreOrLessEquals(rest.top - 60, epsilon: 1));
    await finger.up();
    await tester.pump();
    expect(tester.getRect(surface), rest);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    finger = await grab(tester);
    for (int i = 0; i < 40 && page.evaluate().isEmpty; i++) {
      await finger.moveBy(const Offset(0, -40));
      await tester.pump();
    }
    await finger.up();
    await tester.pump();
    final Finder fade = find.ancestor(of: page, matching: find.byType(FadeTransition));

    expect(tester.widget<FadeTransition>(fade.first).opacity.value, 1);
    await TestApp.settle(tester);
    expect(sheet, findsNothing);
    await app.close(tester);
  });
}
