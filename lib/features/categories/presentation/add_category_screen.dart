import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/category_tone.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/app_form_errors.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_card_section.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../data/category_suggestions.dart';
import '../domain/entities/category.dart';
import '../domain/enums/category_enums.dart';
import '../providers.dart';
import '../../../core/widgets/app_header.dart';
import 'category_badge.dart';
import 'category_tone_picker.dart';

/// Add category (20): name, icon and colour, which months it applies to, and the daily budget switch.
class AddCategoryScreen extends ConsumerStatefulWidget {
  const AddCategoryScreen({super.key, required this.kind});

  final CategoryKind kind;

  @override
  ConsumerState<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends ConsumerState<AddCategoryScreen> {
  final TextEditingController _name = TextEditingController();
  String _iconKey = AppIcons.defaultKey;
  final Random _random = Random();

  /// Null until the user picks one: the colour then follows the icon.
  int? _tone;
  CategoryScope _scope = CategoryScope.thisMonthAndLater;
  bool _inDailyBudget = true;
  bool _showErrors = false;
  final GlobalKey _nameAnchor = GlobalKey();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int month = DateTime.now().month;
    final Set<String> taken = (ref.watch(monthCategoriesProvider((MonthUtils.currentKey(), widget.kind))).value ?? const <Category>[])
        .map((Category c) => c.name.toLowerCase())
        .toSet();
    final List<CategorySuggestion> suggestions = CategorySuggestions.of(l10n, widget.kind).where((CategorySuggestion s) => !taken.contains(s.name.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.catTitle, close: true),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                scrollCacheExtent: AppFormErrors.formCache,
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                children: <Widget>[
                  Center(child: CategoryBadge(iconKey: _iconKey, tone: _tone)),
                  SizedBox(height: AppSpacing.h16),
                  if (suggestions.isNotEmpty) ...<Widget>[
                    AppSectionHeader(l10n.catSuggestions),
                    SizedBox(height: AppSpacing.h8),
                    // A tap fills the name and icon; the colour follows the icon until the user picks one.
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          for (final (int index, CategorySuggestion s) in suggestions.indexed) ...<Widget>[
                            if (index > 0) SizedBox(width: AppSpacing.w8),
                            AppChoiceChip(
                              label: s.name,
                              leading: AppIcon(AppIcons.forCategory(s.iconKey), size: AppIconSize.small, color: palette.categoryColor(s.iconKey)),
                              selected: _name.text.trim() == s.name,
                              onTap: () => setState(() {
                                _name.text = s.name;
                                _iconKey = s.iconKey;
                                _tone = null;
                              }),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.h16),
                  ],
                  AppFormErrors.anchor(_nameAnchor),
                  AppSectionHeader(l10n.catNameLabel),
                  SizedBox(height: AppSpacing.h8),
                  AppTextField(
                    controller: _name,
                    autofocus: true,
                    hint: l10n.catNameHint,
                    textInputAction: TextInputAction.done,
                    errorText: _showErrors && _name.text.trim().isEmpty ? l10n.catNameMissing : null,
                    onChanged: (String _) => setState(() {}),
                  ),
                  SizedBox(height: AppSpacing.h16),
                  AppSectionHeader(l10n.catIconHeader),
                  SizedBox(height: AppSpacing.h8),
                  // Many icons, so three rows show and the rest scroll; the plain tag first is the default when none fits.
                  SizedBox(
                    height: AppSpacing.categoryCircle * 3 + AppSpacing.h8 * 2,
                    child: GridView.count(
                    crossAxisCount: 6,
                    mainAxisSpacing: AppSpacing.h8,
                    crossAxisSpacing: AppSpacing.w8,
                    children: <Widget>[
                      for (final (int index, String key) in AppIcons.pickable.indexed)
                        Semantics(
                          button: true,
                          selected: key == _iconKey,
                          label: l10n.catIconLabel(index + 1),
                          excludeSemantics: true,
                          child: InkResponse(
                            onTap: () {
                              AppMotion.selection();
                              setState(() => _iconKey = key);
                            },
                            child: CategoryBadge(iconKey: key, selected: key == _iconKey),
                          ),
                        ),
                    ],
                  ),
                  ),
                  SizedBox(height: AppSpacing.sectionGap),
                  Row(
                    children: <Widget>[
                      Expanded(child: AppSectionHeader(l10n.catToneHeader)),
                      TextButton.icon(
                        onPressed: _randomTone,
                        icon: AppIcon(AppIcons.shuffle, size: AppIconSize.small, color: palette.primary),
                        label: Text(l10n.catToneRandom, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.h8),
                  CategoryTonePicker(selected: CategoryTones.resolve(_iconKey, _tone), onChanged: (int tone) => setState(() => _tone = tone)),
                  SizedBox(height: AppSpacing.sectionGap),
                  AppSectionHeader(l10n.catScopeHeader),
                  SizedBox(height: AppSpacing.h8),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        _ScopeRow(
                          title: l10n.catScopeLater,
                          body: l10n.catScopeLaterBody,
                          badge: l10n.catScopeDefault,
                          selected: _scope == CategoryScope.thisMonthAndLater,
                          onTap: () => setState(() => _scope = CategoryScope.thisMonthAndLater),
                        ),
                        const AppDivider(),
                        _ScopeRow(
                          title: l10n.catScopeOnly(month),
                          body: l10n.catScopeOnlyBody,
                          selected: _scope == CategoryScope.thisMonthOnly,
                          onTap: () => setState(() => _scope = CategoryScope.thisMonthOnly),
                        ),
                      ],
                    ),
                  ),
                  if (widget.kind == CategoryKind.expense) SizedBox(height: AppSpacing.h16),
                  if (widget.kind == CategoryKind.expense)
                    AppCardSection(title: l10n.budgetTitle,
                      child: AppRow(
                        label: l10n.catBudget,
                        subtitle: l10n.catBudgetBody,
                        emphasized: true,
                        trailing: AppSwitch(value: _inDailyBudget, semanticLabel: l10n.catBudget, onChanged: (bool value) => setState(() => _inDailyBudget = value)),
                      ),
                    ),
                ],
              ),
            ),
            AppBottomActions(actions: <Widget>[AppButton(label: l10n.catAdd, onPressed: _saving ? null : _add)]),
          ],
        ),
      ),
    );
  }

  /// Any colour but the one showing, so the button always changes something.
  void _randomTone() {
    final int current = CategoryTones.resolve(_iconKey, _tone);
    final int next = (current + 1 + _random.nextInt(CategoryTones.count - 1)) % CategoryTones.count;

    AppMotion.selection();
    setState(() => _tone = next);
  }

  Future<void> _add() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = _name.text.trim();

    setState(() => _showErrors = true);
    if (!AppFormErrors.passes(LogFlow.categories, <AppFormCheck>[(missing: name.isEmpty, key: _nameAnchor)])) return;
    setState(() => _saving = true);
    try {
      await ref.read(categoryRepositoryProvider).add(
            monthKey: MonthUtils.currentKey(),
            name: name,
            iconKey: _iconKey,
            kind: widget.kind,
            inDailyBudget: widget.kind == CategoryKind.expense && _inDailyBudget,
            scope: _scope,
            tone: _tone,
          );
      await AppMotion.success();
      if (mounted) context.pop();
    } catch (error) {
      // The repository logged it with the category and its stack.
      if (!mounted) return;
      setState(() => _saving = false);
      AppNotice(message: l10n.catAddFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}

class _ScopeRow extends StatelessWidget {
  const _ScopeRow({required this.title, required this.body, required this.selected, required this.onTap, this.badge});

  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w20, vertical: AppSpacing.h12),
          child: Row(
            children: <Widget>[
              AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.fast),
                width: AppSpacing.w20,
                height: AppSpacing.w20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: selected ? palette.primary : palette.dash, width: selected ? 6 : 1.5),
                ),
              ),
              SizedBox(width: AppSpacing.w12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppTypography.bodyStrong(palette)),
                    SizedBox(height: AppSpacing.h2),
                    Text(body, style: AppTypography.caption(palette)),
                  ],
                ),
              ),
              if (badge != null)
                DecoratedBox(
                  decoration: BoxDecoration(color: palette.accentSoft, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.w8, vertical: AppSpacing.h2),
                    child: Text(badge!, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
