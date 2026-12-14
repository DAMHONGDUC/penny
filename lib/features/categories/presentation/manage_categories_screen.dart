import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/category_tone.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/category.dart';
import '../domain/enums/category_enums.dart';
import '../providers.dart';
import '../../../core/widgets/app_header.dart';
import 'category_badge.dart';
import 'category_grid.dart';
import 'category_tone_picker.dart';

/// Manage categories: hide, rename, change icon, drag to reorder, restore defaults. Changes apply from this month on.
class ManageCategoriesScreen extends ConsumerStatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  ConsumerState<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends ConsumerState<ManageCategoriesScreen> {
  CategoryKind _kind = CategoryKind.expense;

  /// Edit mode, as on the iOS home screen: tiles wiggle, each has a hide (or show) button, and a tile moves as soon
  /// as it is dragged. Entered with "Sửa" or by holding a tile; left with "Xong".
  bool _editing = false;

  String get _monthKey => MonthUtils.currentKey();

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Category> categories = ref.watch(manageCategoriesProvider((_monthKey, _kind))).value ?? const <Category>[];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(
        title: l10n.categoriesTitle,
        large: true,
        actions: <Widget>[
          if (!_editing) IconButton(tooltip: l10n.categoriesRestore, onPressed: _restore, icon: AppIcon(AppIcons.restore, color: palette.muted)),
          TextButton(
            onPressed: () => setState(() => _editing = !_editing),
            child: Text(_editing ? l10n.categoriesDone : l10n.commonEdit, style: AppTypography.bodyStrong(palette).copyWith(color: palette.primary)),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          AppButton(
            label: l10n.catAdd,
            icon: AppIcons.add,
            onPressed: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${_kind.name}'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppSegmented<CategoryKind>(
                    segments: <AppSegment<CategoryKind>>[
                      AppSegment<CategoryKind>(CategoryKind.expense, l10n.addExpense),
                      AppSegment<CategoryKind>(CategoryKind.income, l10n.addIncome),
                    ],
                    selected: _kind,
                    onChanged: (CategoryKind kind) => setState(() {
                      _kind = kind;
                      _editing = false;
                    }),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _ReorderGrid(
                categories: categories,
                editing: _editing,
                onEdit: () => setState(() => _editing = true),
                onTap: (Category category) => _actions(categories, category),
                onToggleHidden: (Category category) => _update(category.id, hidden: !category.hidden),
                onReorder: _saveOrder,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveOrder(List<String> ids) => _run(() => ref.read(categoryRepositoryProvider).reorder(monthKey: _monthKey, orderedIds: ids));

  /// A tile's actions; moving one place either way is the way to reorder without dragging (screen readers).
  Future<void> _actions(List<Category> categories, Category category) async {
    final int index = categories.indexOf(category);
    final _Action? action = await AppSheet(child: _ActionSheet(category: category, first: index == 0, last: index == categories.length - 1)).show<_Action>(context);

    switch (action) {
      case _Action.rename:
        await _rename(category);
      case _Action.look:
        await _icon(category);
      case _Action.toggleHidden:
        await _update(category.id, hidden: !category.hidden);
      case _Action.earlier || _Action.later:
        final List<String> ids = categories.map((Category c) => c.id).toList()..removeAt(index);

        ids.insert(action == _Action.earlier ? index - 1 : index + 1, category.id);
        await _saveOrder(ids);
      case null:
        break;
    }
  }

  Future<void> _rename(Category category) async {
    final String? name = await AppSheet(child: _RenameSheet(initial: category.name)).show<String>(context);

    if (name != null && name.isNotEmpty) await _update(category.id, name: name);
  }

  Future<void> _icon(Category category) async {
    final ({String iconKey, int? tone})? look = await AppSheet(child: _LookSheet(category: category)).show<({String iconKey, int? tone})>(context);

    if (look != null) await _update(category.id, iconKey: look.iconKey, tone: look.tone);
  }

  Future<void> _update(String id, {String? name, String? iconKey, int? tone, bool? hidden}) =>
      _run(() => ref.read(categoryRepositoryProvider).update(monthKey: _monthKey, id: id, name: name, iconKey: iconKey, tone: tone, hidden: hidden));

  Future<void> _restore() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await AppConfirmDialog(
      title: l10n.categoriesRestore,
      body: l10n.categoriesRestoreBody,
      confirmLabel: l10n.categoriesRestore,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (confirmed) await _run(() => ref.read(categoryRepositoryProvider).restoreDefaults(_monthKey));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      // Logged with its stack by the repository.
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}

/// The shown categories five per row as in the picker, then the hidden ones under "Đã ẩn". A tap opens a tile's
/// actions. Holding a tile enters edit mode and lifts it; in edit mode the tiles wiggle, carry a hide (or show)
/// button, and move as soon as they are dragged. The new order is saved once a tile is dropped.
class _ReorderGrid extends StatefulWidget {
  const _ReorderGrid({
    required this.categories,
    required this.editing,
    required this.onEdit,
    required this.onTap,
    required this.onToggleHidden,
    required this.onReorder,
  });

  final List<Category> categories;
  final bool editing;
  final VoidCallback onEdit;
  final ValueChanged<Category> onTap;
  final ValueChanged<Category> onToggleHidden;
  final ValueChanged<List<String>> onReorder;

  /// Half a wiggle; each tile tilts by at most [wiggleTurns] either way.
  static const Duration wiggle = Duration(milliseconds: 140);
  static const double wiggleTurns = 0.006;

  @override
  State<_ReorderGrid> createState() => _ReorderGridState();
}

class _ReorderGridState extends State<_ReorderGrid> with SingleTickerProviderStateMixin {
  late final AnimationController _wiggle = AnimationController(vsync: this, duration: _ReorderGrid.wiggle, lowerBound: -1);

  /// The order shown while a tile is lifted, and after a drop until the saved order comes back.
  List<String>? _order;
  String? _lifted;

  /// Whether tiles move as soon as they are dragged. It follows edit mode, but only between drags: holding a tile
  /// enters edit mode mid-drag, and swapping that tile's draggable then would drop the drag unsaved.
  late bool _immediate = widget.editing;

  @override
  void didUpdateWidget(_ReorderGrid old) {
    super.didUpdateWidget(old);
    if (_lifted == null) {
      _order = null;
      _immediate = widget.editing;
    }
    _syncWiggle();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncWiggle();
  }

  @override
  void dispose() {
    _wiggle.dispose();
    super.dispose();
  }

  /// Wiggles only in edit mode, and never when the system asks for less motion.
  void _syncWiggle() {
    final bool on = widget.editing && !MediaQuery.disableAnimationsOf(context);

    if (on && !_wiggle.isAnimating) {
      _wiggle.repeat(reverse: true);
    } else if (!on && _wiggle.isAnimating) {
      _wiggle
        ..stop()
        ..value = 0;
    }
  }

  List<Category> get _shown => widget.categories.where((Category c) => !c.hidden).toList();

  List<String> get _shownIds => _shown.map((Category c) => c.id).toList();

  void _lift(String id) {
    // Holding a tile into edit mode is felt firmly, once; lifting a tile already in edit mode only clicks.
    if (widget.editing) {
      AppMotion.selection();
    } else {
      AppMotion.hold();
      widget.onEdit();
    }
    setState(() {
      _order = _shownIds;
      _lifted = id;
    });
  }

  /// The lifted tile takes [target]'s place; the tiles between shift by one.
  void _hover(String target) {
    final List<String>? order = _order;
    final String? lifted = _lifted;

    if (order == null || lifted == null || lifted == target) return;
    final int to = order.indexOf(target);

    setState(() => order
      ..remove(lifted)
      ..insert(to, lifted));
  }

  void _drop() {
    final List<String>? order = _order;

    setState(() {
      _lifted = null;
      _immediate = widget.editing;
    });
    if (order != null && !listEquals(order, _shownIds)) {
      // Hidden categories keep their places after the shown ones.
      widget.onReorder(<String>[...order, ...widget.categories.where((Category c) => c.hidden).map((Category c) => c.id)]);
    } else {
      setState(() => _order = null);
    }
  }

  /// In edit mode a tile moves as soon as it is dragged, as on the iOS home screen; otherwise it has to be held
  /// first, and holding it is what enters edit mode. A draggable builds its gesture recognizer once, so the two
  /// kinds are told apart by key: switching modes builds a new one rather than keeping the old timing.
  Widget _draggable({required Category category, required BoxConstraints box, required Widget child}) {
    final Widget feedback = SizedBox(
      width: box.maxWidth,
      height: box.maxHeight,
      child: Material(type: MaterialType.transparency, child: Transform.scale(scale: 1.15, child: _ManageTile(category: category))),
    );
    final Widget left = Opacity(opacity: AppPalette.disabledOpacity / 2, child: _ManageTile(category: category));

    if (_immediate) {
      return Draggable<String>(
        key: const ValueKey<bool>(true),
        data: category.id,
        onDragStarted: () => _lift(category.id),
        onDragEnd: (DraggableDetails _) => _drop(),
        feedback: feedback,
        childWhenDragging: left,
        child: child,
      );
    }

    return LongPressDraggable<String>(
      key: const ValueKey<bool>(false),
      data: category.id,
      onDragStarted: () => _lift(category.id),
      onDragEnd: (DraggableDetails _) => _drop(),
      feedback: feedback,
      childWhenDragging: left,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    final Map<String, Category> byId = <String, Category>{for (final Category c in widget.categories) c.id: c};
    final List<Category> shown = (_order ?? _shownIds).map((String id) => byId[id]).whereType<Category>().toList();
    final List<Category> hidden = widget.categories.where((Category c) => c.hidden).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _Grid(
            children: <Widget>[
              for (final (int index, Category category) in shown.indexed)
                LayoutBuilder(
                  key: ValueKey<String>(category.id),
                  builder: (BuildContext _, BoxConstraints box) => DragTarget<String>(
                    onWillAcceptWithDetails: (DragTargetDetails<String> _) {
                      _hover(category.id);
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: category.hidden ? l10n.categoriesShow : l10n.categoriesHide,
                onPressed: onToggleHidden,
                icon: AppIcon(category.hidden ? AppIcons.hidden : AppIcons.visible, color: palette.muted),
              ),
              ReorderableDragStartListener(
                index: index,
                child: Padding(padding: EdgeInsets.all(AppSpacing.w12), child: AppIcon(AppIcons.drag, color: palette.faint)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RenameSheet extends StatefulWidget {
  const _RenameSheet({required this.initial});

  final String initial;

  @override
  State<_RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<_RenameSheet> {
  late final TextEditingController _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppTextField(controller: _name, autofocus: true, textInputAction: TextInputAction.done, onSubmitted: (String text) => context.pop(text.trim())),
          SizedBox(height: AppSpacing.h16),
          SizedBox(width: double.infinity, child: AppButton(label: l10n.commonSave, onPressed: () => context.pop(_name.text.trim()))),
        ],
      ),
    );
  }
}

/// Icon and colour of one category; pops the pair on save, nothing on close.
class _LookSheet extends StatefulWidget {
  const _LookSheet({required this.category});

  final Category category;

  @override
  State<_LookSheet> createState() => _LookSheetState();
}

class _LookSheetState extends State<_LookSheet> {
  static const int columns = 5;

  late String _iconKey = widget.category.iconKey;
  late int? _tone = widget.category.tone;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: columns,
            mainAxisSpacing: AppSpacing.h12,
            crossAxisSpacing: AppSpacing.w12,
            children: <Widget>[
              for (final String key in AppIcons.category.keys)
                Semantics(
                  button: true,
                  selected: key == _iconKey,
                  label: key,
                  excludeSemantics: true,
                  child: InkResponse(
                    onTap: () => setState(() => _iconKey = key),
                    child: Center(child: CategoryBadge(iconKey: key, tone: _tone, selected: key == _iconKey)),
                  ),
                ),
            ],
          ),
          SizedBox(height: AppSpacing.h20),
          AppSectionHeader(l10n.catToneHeader),
          SizedBox(height: AppSpacing.h8),
          CategoryTonePicker(selected: CategoryTones.resolve(_iconKey, _tone), onChanged: (int tone) => setState(() => _tone = tone)),
          SizedBox(height: AppSpacing.h20),
          AppButton(label: l10n.commonSave, onPressed: () => context.pop((iconKey: _iconKey, tone: _tone))),
        ],
      ),
    );
  }
}
