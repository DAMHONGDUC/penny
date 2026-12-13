import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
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
          IconButton(tooltip: l10n.categoriesRestore, onPressed: _restore, icon: AppIcon(AppIcons.restore, color: palette.muted)),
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
                    onChanged: (CategoryKind kind) => setState(() => _kind = kind),
                  ),
                  SizedBox(height: AppSpacing.h8),
                  Text(l10n.categoriesHint, style: AppTypography.caption(palette)),
                ],
              ),
            ),
            Expanded(
              child: ReorderableListView.builder(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                itemCount: categories.length,
                onReorderItem: (int from, int to) => _reorder(categories, from, to),
                // The lifted row keeps its card shape: the default lift is a square, elevated sheet.
                proxyDecorator: (Widget child, int _, Animation<double> _) => Material(type: MaterialType.transparency, child: child),
                itemBuilder: (BuildContext _, int index) => _CategoryRow(
                  key: ValueKey<String>(categories[index].id),
                  category: categories[index],
                  index: index,
                  onRename: () => _rename(categories[index]),
                  onIcon: () => _icon(categories[index]),
                  onToggleHidden: () => _update(categories[index].id, hidden: !categories[index].hidden),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reorder(List<Category> categories, int from, int to) {
    final List<String> ids = categories.map((Category c) => c.id).toList();
    final String moved = ids.removeAt(from);

    ids.insert(to, moved);

    return _run(() => ref.read(categoryRepositoryProvider).reorder(monthKey: _monthKey, orderedIds: ids));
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

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({super.key, required this.category, required this.index, required this.onRename, required this.onIcon, required this.onToggleHidden});

  final Category category;
  final int index;
  final VoidCallback onRename;
  final VoidCallback onIcon;
  final VoidCallback onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.listItemGap),
      child: AppCard(
        child: Opacity(
          opacity: category.hidden ? AppPalette.disabledOpacity : 1,
          child: Row(
            children: <Widget>[
              IconButton(tooltip: l10n.commonEdit, onPressed: onIcon, icon: CategoryBadge(iconKey: category.iconKey, tone: category.tone)),
              Expanded(
                child: InkWell(
                  onTap: onRename,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.h16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(category.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong(palette)),
                        if (category.hidden) Text(l10n.categoriesHidden, style: AppTypography.caption(palette)),
                      ],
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
