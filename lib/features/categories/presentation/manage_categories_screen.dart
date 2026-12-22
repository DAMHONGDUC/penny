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
import '../../../core/widgets/app_floating_button.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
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
import 'category_tone_picker.dart';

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
          AppInfoButton(title: l10n.categoriesTitle, message: l10n.categoriesHint),
          // Restoring asks first; the add button floats, so nothing is left to pin at the bottom.
          AppRoundButton(icon: AppIcons.restore, label: l10n.categoriesRestore, onTap: _restore),
        ],
      ),
      body: AppFloatingAdd(
        label: l10n.catTitle,
        onAdd: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${_kind.name}'),
        child: SafeArea(
          bottom: false,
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
                      onChanged: (CategoryKind kind) => setState(() => _kind = kind),
                    ),
                  ],
                ),
              ),
              Expanded(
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
        await _run(() => _saveOrder(ids));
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

/// Shown categories five per row, then the hidden ones. A tap opens a tile's actions; holding a shown one moves it.
class _ManageGrid extends StatelessWidget {
  const _ManageGrid({required this.categories, required this.onTap, required this.onReorder});

  final List<Category> categories;
  final ValueChanged<Category> onTap;

  /// Saves every category's id in the new order; it throws when that fails.
  final Future<void> Function(List<String> ids) onReorder;

  @override
  Widget build(BuildContext context) {
    final List<Category> shown = categories.where((Category c) => !c.hidden).toList();
    final List<Category> hidden = categories.where((Category c) => c.hidden).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppReorderGrid<Category>(
            items: shown,
            idOf: (Category category) => category.id,
            itemBuilder: (Category category) => _ManageTile(category: category, onTap: () => onTap(category)),
            // Hidden categories keep their places after the shown ones.
            onReorder: (List<Category> moved) => onReorder(<Category>[...moved, ...hidden].map((Category c) => c.id).toList()),
            columns: CategoryGrid.columns,
            tileExtent: CategoryGrid.tileExtent(context),
            mainGap: AppSpacing.h12,
            crossGap: AppSpacing.w4,
          ),
          if (hidden.isNotEmpty) ...<Widget>[
            SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(AppLocalizations.of(context).categoriesHiddenHeader),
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

/// A category as in the picker: its badge and name, with [corner] on the badge's top-left in edit mode.
/// A hidden one is faded.
class _ManageTile extends StatelessWidget {
  const _ManageTile({super.key, required this.category, this.onTap, this.corner});

  final Category category;
  final VoidCallback? onTap;
  final Widget? corner;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Semantics(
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
        ),
        // Outside the badge's top-left corner, as on the iOS home screen.
        if (corner case final Widget button) Positioned(top: -AppSpacing.h12, left: -AppSpacing.w8, child: button),
      ],
    );
  }
}

/// The round button on a tile in edit mode: minus hides the category, plus shows it again.
class _CornerButton extends StatelessWidget {
  const _CornerButton({required this.hide, required this.label, required this.onTap});

  final bool hide;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          AppMotion.selection();
          onTap();
        },
        // The visible circle is small; the padding keeps the target finger-sized.
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.w4),
          child: Container(
            width: AppSpacing.w24,
            height: AppSpacing.w24,
            decoration: BoxDecoration(color: hide ? palette.muted : palette.income, shape: BoxShape.circle, border: Border.all(color: palette.surface, width: 2)),
            child: Center(child: AppIcon(hide ? AppIcons.remove : AppIcons.add, size: AppIconSize.small, color: palette.surface)),
          ),
        ),
      ),
    );
  }
}

enum _Action { rename, look, toggleHidden, earlier, later }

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

    Widget item(_Action action, IconData icon, String label) => InkWell(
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
