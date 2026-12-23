import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_floating_button.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_pinned_switch.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_reorder.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/category.dart';
import '../domain/enums/category_enums.dart';
import '../providers.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_info_sheet.dart';
import 'category_badge.dart';
import 'category_grid.dart';
import 'category_look_sheet.dart';

/// Manage categories: hide, rename, change icon, drag to reorder, restore defaults. Changes apply from this month on.
class ManageCategoriesScreen extends ConsumerStatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  ConsumerState<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends ConsumerState<ManageCategoriesScreen> {
  CategoryKind _kind = CategoryKind.expense;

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
          // The grid has no section title: how it works sits behind the info icon beside the screen's title.
          AppInfoRoundButton(title: l10n.categoriesTitle, message: l10n.categoriesHint),
          // Restoring asks first; the add button floats, so nothing is left to pin at the bottom.
          AppRoundButton(icon: AppIcons.restore, label: l10n.categoriesRestore, onTap: _restore),
        ],
      ),
      body: AppFloatingAdd(
        label: l10n.catTitle,
        onAdd: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${_kind.name}'),
        child: SafeArea(
          bottom: false,
          // The switch stays on top while the tiles scroll under it.
          child: CustomScrollView(
            slivers: <Widget>[
              AppPinnedSwitch(
                child: AppSegmented<CategoryKind>(
                  segments: <AppSegment<CategoryKind>>[
                    AppSegment<CategoryKind>(CategoryKind.expense, l10n.addExpense),
                    AppSegment<CategoryKind>(CategoryKind.income, l10n.addIncome),
                  ],
                  selected: _kind,
                  onChanged: (CategoryKind kind) => setState(() => _kind = kind),
                ),
              ),
              SliverToBoxAdapter(
                child: _ManageGrid(categories: categories, onTap: (Category category) => _actions(categories, category), onReorder: _saveOrder),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveOrder(List<String> ids) => ref.read(categoryRepositoryProvider).reorder(monthKey: _monthKey, orderedIds: ids);

  /// A tile's actions; moving one place either way is the way to reorder without dragging (screen readers).
  Future<void> _actions(List<Category> categories, Category category) async {
    // Earlier and later stay inside the tile's own section; a hidden tile has no place to move.
    final List<Category> section = categories.where((Category c) => !c.hidden && c.secondary == category.secondary).toList();
    final int index = section.indexOf(category);
    final _Action? action = await AppSheet(
      child: _ActionSheet(category: category, first: index <= 0, last: index < 0 || index == section.length - 1),
    ).show<_Action>(context);

    switch (action) {
      case _Action.rename:
        await _rename(category);
      case _Action.look:
        await _icon(category);
      case _Action.toggleHidden:
        await _update(category.id, hidden: !category.hidden);
      case _Action.toggleSection:
        await _update(category.id, secondary: !category.secondary);
      case _Action.earlier || _Action.later:
        section
          ..removeAt(index)
          ..insert(action == _Action.earlier ? index - 1 : index + 1, category);
        await _run(() => _saveOrder(_ManageGrid.orderOf(categories, section, secondary: category.secondary)));
      case null:
        break;
    }
  }

  Future<void> _rename(Category category) async {
    final String? name = await AppSheet(child: _RenameSheet(initial: category.name)).show<String>(context);

    if (name != null && name.isNotEmpty) await _update(category.id, name: name);
  }

  Future<void> _icon(Category category) async {
    final CategoryLook? look = await CategoryLookSheet.show(context, (iconKey: category.iconKey, tone: category.tone));

    if (look != null) await _update(category.id, iconKey: look.iconKey, tone: look.tone);
  }

  Future<void> _update(String id, {String? name, String? iconKey, int? tone, bool? hidden, bool? secondary}) =>
      _run(() => ref.read(categoryRepositoryProvider).update(monthKey: _monthKey, id: id, name: name, iconKey: iconKey, tone: tone, hidden: hidden, secondary: secondary));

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

/// Main then Secondary, five per row, then the hidden ones. A tap opens a tile's actions; holding a shown one moves it.
class _ManageGrid extends StatelessWidget {
  const _ManageGrid({required this.categories, required this.onTap, required this.onReorder});

  final List<Category> categories;
  final ValueChanged<Category> onTap;

  /// Saves every category's id in the new order; it throws when that fails.
  final Future<void> Function(List<String> ids) onReorder;

  /// Every id in its new place once one section reads [moved]: Main, Secondary, then the hidden ones.
  static List<String> orderOf(List<Category> categories, List<Category> moved, {required bool secondary}) {
    final List<Category> other = categories.where((Category c) => !c.hidden && c.secondary != secondary).toList();
    final List<Category> hidden = categories.where((Category c) => c.hidden).toList();

    return <Category>[...secondary ? other : moved, ...secondary ? moved : other, ...hidden].map((Category c) => c.id).toList();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Category> hidden = categories.where((Category c) => c.hidden).toList();
    final List<(bool, List<Category>)> sections = CategoryGrid.sectionsOf(categories.where((Category c) => !c.hidden));

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (int index, (bool secondary, List<Category> shown)) in sections.indexed) ...<Widget>[
            if (index > 0) SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(secondary ? l10n.categoriesSecondary : l10n.categoriesMain),
            SizedBox(height: AppSpacing.h12),
            AppReorderGrid<Category>(
              key: ValueKey<bool>(secondary),
              items: shown,
              idOf: (Category category) => category.id,
              itemBuilder: (Category category) {
                return _ManageTile(category: category, onTap: () => onTap(category));
              },
              onReorder: (List<Category> moved) => onReorder(orderOf(categories, moved, secondary: secondary)),
              columns: CategoryGrid.columns,
              tileExtent: CategoryGrid.tileExtent(context),
              mainGap: AppSpacing.h12,
              crossGap: AppSpacing.w4,
            ),
          ],
          if (hidden.isNotEmpty) ...<Widget>[
            SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(l10n.categoriesHiddenHeader),
            SizedBox(height: AppSpacing.h12),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: CategoryGrid.columns,
                mainAxisSpacing: AppSpacing.h12,
                crossAxisSpacing: AppSpacing.w4,
                mainAxisExtent: CategoryGrid.tileExtent(context),
              ),
              children: <Widget>[
                for (final Category category in hidden) _ManageTile(key: ValueKey<String>(category.id), category: category, onTap: () => onTap(category)),
              ],
            ),
          ],
          SizedBox(height: AppFloatingButton.clearance(context, overBar: false)),
        ],
      ),
    );
  }
}

/// A category as in the picker: its badge and name. A hidden one is faded.
class _ManageTile extends StatelessWidget {
  const _ManageTile({super.key, required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: category.hidden ? '${category.name}, ${l10n.categoriesHidden}' : category.name,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: category.hidden ? AppPalette.disabledOpacity : 1,
          child: Column(
            children: <Widget>[
              CategoryBadge(iconKey: category.iconKey, tone: category.tone),
              SizedBox(height: AppSpacing.h4),
              Text(category.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.caption(palette)),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Action { rename, look, toggleSection, toggleHidden, earlier, later }

/// What can be done to one category, under its badge and name.
class _ActionSheet extends StatelessWidget {
  const _ActionSheet({required this.category, required this.first, required this.last});

  final Category category;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    Widget item(_Action action, IconData icon, String label) {
          return InkWell(
            onTap: () => context.pop(action),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: AppSpacing.rowHeight),
              child: Row(
                children: <Widget>[
                  AppIcon(icon, color: palette.muted),
                  SizedBox(width: AppSpacing.w16),
                  Expanded(child: Text(label, style: AppTypography.body(palette))),
                ],
              ),
            ),
          );
        }

    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              CategoryBadge(iconKey: category.iconKey, tone: category.tone),
              SizedBox(width: AppSpacing.w12),
              Expanded(child: Text(category.name, style: AppTypography.title(palette), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          SizedBox(height: AppSpacing.h8),
          item(_Action.rename, AppIcons.edit, l10n.categoriesRename),
          item(_Action.look, AppIcons.forCategory(category.iconKey), l10n.categoriesLook),
          item(_Action.toggleSection, AppIcons.categories, category.secondary ? l10n.categoriesToMain : l10n.categoriesToSecondary),
          item(_Action.toggleHidden, category.hidden ? AppIcons.visible : AppIcons.hidden, category.hidden ? l10n.categoriesShow : l10n.categoriesHide),
          if (!first) item(_Action.earlier, AppIcons.moveEarlier, l10n.categoriesMoveEarlier),
          if (!last) item(_Action.later, AppIcons.moveLater, l10n.categoriesMoveLater),
        ],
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
