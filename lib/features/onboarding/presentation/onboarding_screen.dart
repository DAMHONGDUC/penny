import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/permissions/providers.dart';

/// Three welcome pages before the storage choice: logging, paying by QR, seeing where money goes. Shown once.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<_Page> pages = <_Page>[
      _Page(icon: AppIcons.manual, title: l10n.onboardingRecordTitle, body: l10n.onboardingRecordBody),
      _Page(icon: AppIcons.qr, title: l10n.onboardingQrTitle, body: l10n.onboardingQrBody),
      _Page(icon: AppIcons.stats, title: l10n.onboardingInsightTitle, body: l10n.onboardingInsightBody),
    ];
    final bool last = _page == pages.length - 1;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            SizedBox(height: AppSpacing.h24),
            Text(l10n.appName, style: AppTypography.title(palette).copyWith(color: palette.primary)),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (int page) => setState(() => _page = page),
                children: pages,
              ),
            ),
            _Dots(count: pages.length, current: _page),
            SizedBox(height: AppSpacing.h16),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          AppButton(label: l10n.onboardingSkip, variant: AppButtonVariant.secondary, onPressed: _finish),
          AppButton(label: last ? l10n.onboardingStart : l10n.onboardingNext, onPressed: last ? _finish : _next),
        ],
      ),
    );
  }

  void _next() {
    AppMotion.selection();
    _pages.nextPage(duration: AppMotion.of(context, AppMotion.base), curve: AppMotion.enter);
  }

  Future<void> _finish() async {
    await AppMotion.success();
    // The system dialogs come once, right after the welcome pages, so each feature works the first time it is used.
    await PermissionGuard.askAll(ref.read(permissionGatewayProvider));
    await ref.read(onboardedProvider.notifier).finish(atPage: _page);
  }
}

/// One page: a soft-tinted icon, then the title and a line of what it means.
class _Page extends StatelessWidget {
  const _Page({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: AppSpacing.donutSize / 2,
            height: AppSpacing.donutSize / 2,
            decoration: BoxDecoration(color: palette.accentSoft, shape: BoxShape.circle),
            child: Center(child: AppIcon(icon, size: AppIconSize.hero, color: palette.primary)),
          ),
          SizedBox(height: AppSpacing.h32),
          Text(title, textAlign: TextAlign.center, style: AppTypography.display(palette)),
          SizedBox(height: AppSpacing.h12),
          Text(body, textAlign: TextAlign.center, style: AppTypography.body(palette).copyWith(color: palette.muted)),
        ],
      ),
    );
  }
}

/// Where the reader is: the current page a wider primary pill, the others small dots.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Semantics(
      label: l10n.onboardingPage(current + 1, count),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.w8,
        children: <Widget>[
          for (int index = 0; index < count; index++)
            AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.base),
              curve: AppMotion.enter,
              width: index == current ? AppSpacing.w24 : AppSpacing.w8,
              height: AppSpacing.h8,
              decoration: BoxDecoration(
                color: index == current ? palette.primary : palette.line,
                borderRadius: BorderRadius.circular(AppSpacing.rPill),
              ),
            ),
        ],
      ),
    );
  }
}
