import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/platform/voice_input.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formats.dart';
import '../../../core/utils/id_utils.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_tag_pill.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../ai/providers.dart';
import '../../bill_scan/providers.dart';
import '../../categories/domain/entities/category.dart';
import '../../transactions/domain/entities/add_prefill.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/domain/repositories/transaction_repository.dart';
import '../../transactions/providers.dart';
import '../../wallets/domain/wallet_group.dart';
import '../../wallets/providers.dart';
import '../data/quick_note_reader.dart';
import '../domain/note_card.dart';
import '../providers.dart';
import 'note_edit_sheet.dart';
import 'note_exchange_view.dart';
import 'voice_wave.dart';
import '../domain/note_draft.dart';
import '../domain/note_message.dart';
import '../domain/note_message_repository.dart';

/// Quick note: a sentence becomes cards to check, a single one opening its sheet at once. The chat is kept until cleared; only a Save records money.
class QuickNoteScreen extends ConsumerStatefulWidget {
  const QuickNoteScreen({super.key});

  /// Longer than any sentence about spending; keeps a pasted page out.
  static const int maxLength = 300;

  @override
  ConsumerState<QuickNoteScreen> createState() => _QuickNoteScreenState();
}

class _QuickNoteScreenState extends ConsumerState<QuickNoteScreen> {
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();
  final List<NoteMessage> _messages = <NoteMessage>[];
  final ScrollController _scroll = ScrollController();
  late final NoteMessageRepository _store = ref.read(noteMessageRepositoryProvider);
  late final TransactionRepository _transactions = ref.read(transactionRepositoryProvider);

  /// The oldest stored message shown; the next page goes back from it.
  NoteMessage? _oldest;
  bool _hasOlder = true;
  bool _loading = false;

  /// The first page has arrived, so an empty chat may show the welcome.
  bool _loaded = false;
  late final VoiceInput? _voice = ref.read(voiceInputProvider);
  final ValueNotifier<double> _level = ValueNotifier<double>(0);
  bool _listening = false;

  /// The source a card is saved on unless it has its own; set by each build.
  String _walletId = '';
  Set<String> _walletIds = const <String>{};

  /// What was in the box before the microphone opened; the X puts it back.
  String _beforeVoice = '';

  @override
  void initState() {
    super.initState();
    _focus.addListener(_typeInstead);
    _scroll.addListener(_nearTop);
    // Read now: a save or a reading still running after the screen is left needs both.
    _store;
    _transactions;
    unawaited(_loadOlder());
  }

  @override
  void dispose() {
    if (_listening) unawaited(_voice?.cancel());
    _focus.dispose();
    _scroll.dispose();
    _input.dispose();
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    _walletId = WalletGroup.pickDefault(WalletGroup.offered(wallets), ref.watch(lastWalletProvider), orElse: ref.watch(defaultWalletProvider));
    _walletIds = <String>{for (final Wallet wallet in wallets) wallet.id};

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(
        title: l10n.quickNoteTitle,
        // In the title's place, only while Gemini may really be asked: this build has it, and Settings leaves it on.
        tag: ref.watch(aiGatewayProvider) == null ? null : AppTagPill(label: l10n.quickNoteAiTag, icon: AppIcons.quickNote),
        actions: <Widget>[
          if (_messages.isNotEmpty) AppRoundButton(icon: AppIcons.delete, label: l10n.quickNoteClear, onTap: _clear),
          AppInfoRoundButton(title: l10n.quickNoteTitle, message: l10n.quickNoteInfo),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: _messages.isEmpty
                  ? (_loaded ? _Welcome(onExample: _send) : const SizedBox.shrink())
                  // Reversed, so the newest sentence stays right above the input.
                  : ListView.separated(
                      controller: _scroll,
                      reverse: true,
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h12),
                      itemCount: _messages.length,
                      separatorBuilder: (BuildContext _, int _) {
                        return SizedBox(height: AppSpacing.sectionGap);
                      },
                      itemBuilder: (BuildContext _, int index) {
                        final int at = _messages.length - 1 - index;
                        final NoteMessage message = _messages[at];

                        return NoteExchangeView(
                          key: ObjectKey(message),
                          day: at > 0 && DateUtils.isSameDay(_messages[at - 1].sentAt, message.sentAt) ? null : _dayLabel(l10n, message.sentAt),
                          exchange: message,
                          walletName: (NoteDraft draft) => wallets.where((Wallet w) => w.id == _walletOf(draft)).firstOrNull?.name,
                          onSave: _save,
                          onEdit: _edit,
                          onOpen: _open,
                        );
                      },
                    ),
            ),
            _InputBar(
              controller: _input,
              focusNode: _focus,
              onSend: () => _send(_input.text),
              onSpeak: _voice == null ? null : _speak,
              onDiscard: _discardVoice,
              listening: _listening,
              level: _level,
              onCamera: ref.watch(billModeProvider) ? () => context.push('${AppRoutes.scan}?${AppRoutes.modeParam}=${AppRoutes.receiptMode}') : null,
            ),
          ],
        ),
      ),
    );
  }

  String _dayLabel(AppLocalizations l10n, DateTime at) => DateUtils.isSameDay(at, DateTime.now()) ? l10n.addToday : AppDateFormats.day.format(at);

  /// The card's own source while it still exists, else the default.
  String _walletOf(NoteDraft draft) => _walletIds.contains(draft.walletId) ? draft.walletId! : _walletId;

  /// The list is reversed, so its far end is the oldest message.
  void _nearTop() {
    if (_scroll.position.extentAfter < _scroll.position.viewportDimension) unawaited(_loadOlder());
  }

  /// Shows stored messages only: no sheet opens and nothing is read again.
  Future<void> _loadOlder() async {
    if (_loading || !_hasOlder) return;
    _loading = true;
    try {
      final List<NoteMessage> page = await _store.page(before: _oldest);

      // Cleared meanwhile: the page is of a chat that is gone.
      if (!mounted || !_hasOlder) return;
      setState(() {
        _hasOlder = page.isNotEmpty;
        _oldest = page.firstOrNull ?? _oldest;
        final Set<String> shown = <String>{for (final NoteMessage message in _messages) message.id};

        _messages.insertAll(0, page.where((NoteMessage message) => !shown.contains(message.id)));
      });
    } catch (_) {
      // The repository logged it.
      _hasOlder = false;
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    } finally {
      _loading = false;
      if (mounted) setState(() => _loaded = true);
    }
  }

  Future<void> _clear() async {
    _focus.unfocus();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await AppConfirmDialog(title: l10n.quickNoteClear, body: l10n.quickNoteClearBody, confirmLabel: l10n.commonDelete, cancelLabel: l10n.commonCancel).show(context);

    if (!confirmed || !mounted) return;
    await _persist(() async {
      await _store.clear();
      _messages.clear();
      _oldest = null;
      _hasOlder = false;
    });
    if (mounted) setState(() {});
  }

  /// Writes a card's changes to the message that holds it.
  Future<void> _keep(NoteDraft draft) async {
    final NoteMessage? message = _messages.where((NoteMessage m) => m.cards?.contains(draft) ?? false).firstOrNull;

    if (message != null) await _persist(() => _store.update(message));
  }

  Future<void> _persist(Future<void> Function() write) async {
    try {
      await write();
    } catch (_) {
      // The repository logged it.
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  /// Speech goes into the box after what is there, to be read over and sent like a typed sentence. A second tap stops it.
  Future<void> _speak() async {
    final VoiceInput? voice = _voice;

    if (voice == null) return;
    unawaited(AppMotion.success());
    if (_listening) return voice.stop();
    final String locale = Localizations.localeOf(context).languageCode == 'en' ? 'en-US' : 'vi-VN';

    if (!await PermissionGuard.ensure(context, ref, AppPermission.voice) || !mounted || _listening) return;
    // Only now: a refused microphone leaves the box and its keyboard as they were.
    _focus.unfocus();
    final String before = _input.text.trim();

    _level.value = 0;
    _beforeVoice = _input.text;
    setState(() => _listening = true);
    try {
      final String heard = await voice.listen(locale: locale, onPartial: (String text) => _hear(before, text), onLevel: _louder);

      if (!mounted || !_listening) return;
      _hear(before, heard);
      if (heard.trim().isEmpty) AppNotice(message: AppLocalizations.of(context).quickNoteHeardNothing, kind: AppNoticeKind.info).show(context);
    } catch (_) {
      // The voice channel logged it with its stack.
      if (mounted && _listening) AppNotice(message: AppLocalizations.of(context).quickNoteVoiceFailed, kind: AppNoticeKind.error).show(context);
    } finally {
      if (mounted) setState(() => _listening = false);
    }
  }

  void _louder(double level) {
    if (mounted && _listening) _level.value = level;
  }

  void _hear(String before, String heard) {
    if (!mounted || !_listening || heard.trim().isEmpty) return;
    final String text = <String>[if (before.isNotEmpty) before, heard.trim()].join(' ').characters.take(QuickNoteScreen.maxLength).toString();

    _input.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }

  /// A tap into the box, or a sentence sent another way, ends listening; the words so far stay.
  void _typeInstead() {
    if (_focus.hasFocus) _endVoice();
  }

  /// The X: ends listening and drops what was heard.
  void _discardVoice() {
    if (!_listening) return;
    unawaited(AppMotion.success());
    _endVoice();
    _input.value = TextEditingValue(text: _beforeVoice, selection: TextSelection.collapsed(offset: _beforeVoice.length));
  }

  void _endVoice() {
    if (!_listening) return;
    setState(() => _listening = false);
    unawaited(_voice?.cancel());
  }

  Future<void> _send(String raw) async {
    final String text = raw.trim();

    _endVoice();

    // The keyboard's own Send drops the focus; the next sentence is typed right after.
    _focus.requestFocus();
    if (text.isEmpty) return;
    final DateTime now = DateTime.now();
    final NoteMessage exchange = NoteMessage(id: IdUtils.newOrderedId(), text: text, sentAt: now);

    _input.clear();
    setState(() => _messages.add(exchange));
    if (_scroll.hasClients) _scroll.jumpTo(0);
    try {
      final QuickNoteReader reader = ref.read(quickNoteReaderProvider);
      List<NoteCard> cards = await reader.onPhone(text, now);

      // A screen left meanwhile keeps what the phone read; Gemini is asked only for someone still looking.
      if (mounted) cards = await reader.refine(text, now, cards);
      // A reading with no amount is no transaction: with none left, the reply says it is not clear.
      exchange.cards = <NoteDraft>[
        for (final NoteCard card in cards)
          if (card.entry.amount case final int amount) NoteDraft(card, amount),
      ];
      // Cleared while it was read: it stays cleared.
      if (!_messages.contains(exchange)) return;
      unawaited(_persist(() => _store.add(exchange)));
      if (!mounted) return;
      setState(() {});
      if (exchange.cards case <NoteDraft>[final NoteDraft only] when _free) unawaited(_edit(only));
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.quickNote, 'note/read', 'could not read the sentence', error, stackTrace, <String, Object?>{'length': text.length});
      if (!mounted) return;
      // The words go back to the input, so nothing has to be typed again.
      setState(() => _messages.remove(exchange));
      if (_input.text.isEmpty) _input.text = text;
      AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  /// Nothing else has begun while the sentence was read, so its sheet interrupts nobody.
  bool get _free => !_listening && _input.text.isEmpty && (ModalRoute.of(context)?.isCurrent ?? false);

  Future<void> _save(NoteDraft draft) async {
    final Category? category = draft.category;

    if (draft.saving || draft.saved != null) return;
    // A month with no category at all: the sheet says what is missing.
    if (category == null) return _edit(draft);
    setState(() => draft.saving = true);
    try {
      final String language = AppLocalizations.of(context).localeName;
      // Read before the save: the screen may be left while it runs.
      final Future<void> Function(String id, DateTime at, {required String language}) tag = ref.read(placeTaggerProvider).tag;
      final String id = await _transactions
          .add(
            TransactionDraft(
              kind: category.kind,
              amount: draft.amount,
              categoryId: category.id,
              categoryName: category.name,
              categoryIcon: category.iconKey,
              categoryRole: category.role,
              categoryTone: category.tone,
              walletId: _walletOf(draft),
              note: '',
              title: draft.title.trim(),
              occurredAt: draft.card.entry.at,
            ),
          );

      unawaited(tag(id, draft.card.entry.at, language: language));
      unawaited(AppMotion.success());
      await _refresh(draft, id);
    } catch (error) {
      // The repository logged it with its stack.
      if (mounted) AppNotice(message: AppLocalizations.of(context).addSaveFailed, kind: AppNoticeKind.error).show(context);
    } finally {
      if (mounted) setState(() => draft.saving = false);
    }
  }

  /// The sheet with the basics; its changes stay on the card even when it is closed without saving.
  Future<void> _edit(NoteDraft draft) async {
    final NoteEditAction? action = await NoteEditSheet.show(context, draft: draft, defaultWalletId: _walletId, onExpand: () => unawaited(_more(draft, expanded: true)));

    unawaited(_keep(draft));
    if (!mounted) return;
    setState(() {});
    switch (action) {
      case NoteEditAction.save:
        await _save(draft);
      case NoteEditAction.more:
        await _more(draft);
      case null:
        return;
    }
  }

  /// The add screen, filled in; saving there comes back here, so the other cards are not lost.
  /// [expanded]: the sheet was dragged into it.
  Future<void> _more(NoteDraft draft, {bool expanded = false}) async {
    _focus.unfocus();
    final String? id = await context.push<String>(
      expanded ? '${AppRoutes.add}?${AppRoutes.expandedParam}=true' : AppRoutes.add,
      extra: AddPrefill(
        amount: draft.amount,
        title: draft.title,
        kind: draft.kind,
        category: draft.category,
        categoryHold: draft.categoryPicked ? PrefillCategory.picked : PrefillCategory.shown,
        walletId: _walletOf(draft),
        at: draft.card.entry.at,
        returns: true,
      ),
    );

    if (id != null) await _refresh(draft, id);
  }

  Future<void> _open(NoteDraft draft) async {
    final String? id = draft.saved?.id;

    if (id == null) return;
    _focus.unfocus();
    await context.push('${AppRoutes.transaction}?${AppRoutes.idParam}=$id');
    await _refresh(draft, id);
  }

  /// Shows what is stored; a transaction deleted on its detail screen makes the card savable again.
  Future<void> _refresh(NoteDraft draft, String id) async {
    try {
      draft.saved = await _transactions.get(id);
      if (mounted) setState(() {});
      await _keep(draft);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.quickNote, 'note/refresh', 'could not read the saved transaction', error, stackTrace, <String, Object?>{'id': id});
    }
  }
}

/// Before the first sentence: what to write, with examples to tap.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.onExample});

  final ValueChanged<String> onExample;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppEmptyState(icon: AppIcons.quickNote, title: l10n.quickNoteEmptyTitle, body: l10n.quickNoteEmptyBody),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.w8,
                runSpacing: AppSpacing.h8,
                children: <Widget>[
                  for (final String example in <String>[l10n.quickNoteExampleOne, l10n.quickNoteExampleTwo, l10n.quickNoteExampleThree])
                    AppChoiceChip(label: example, selected: false, onTap: () => onExample(example)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One box right above the keyboard: the camera, the sentence and Send share its fill and its focus ring.
class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.focusNode, required this.onSend, required this.onSpeak, required this.onDiscard, required this.listening, required this.level, required this.onCamera});

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  /// Starts listening, or stops it; null where the phone cannot listen.
  final VoidCallback? onSpeak;

  /// Stops listening and forgets what was said.
  final VoidCallback onDiscard;
  final bool listening;

  /// How loud the voice is, 0 to 1.
  final ValueListenable<double> level;

  /// Null where bills cannot be read.
  final VoidCallback? onCamera;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Duration duration = AppMotion.of(context, AppMotion.base);
    final Widget input = AppTextField(
      controller: controller,
      focusNode: focusNode,
      plain: true,
      autofocus: true,
      hint: listening ? l10n.quickNoteListening : l10n.quickNoteHint,
      minLines: 1,
      maxLines: 4,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.send,
      inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(QuickNoteScreen.maxLength)],
      onSubmitted: (String _) => onSend(),
    );
    final Widget field = ConstrainedBox(
      constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
      child: Align(
        heightFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4, vertical: AppSpacing.h8),
          child: input,
        ),
      ),
    );
    final Widget padded = Padding(
      padding: listening
          ? EdgeInsets.fromLTRB(AppSpacing.w8, AppSpacing.h4, AppSpacing.w8, AppSpacing.touchTarget)
          : EdgeInsets.only(left: onCamera == null ? AppSpacing.w12 : AppSpacing.touchTarget, right: AppSpacing.touchTarget),
      child: field,
    );
    // The padding lands at once and only the box's height moves, so one animation carries the whole change.
    final Widget content = Stack(
      children: <Widget>[
        // An AnimatedSize that takes no time fails in layout, so Reduce Motion goes without one.
        AppMotion.reduced(context) ? padded : AnimatedSize(duration: duration, curve: Curves.easeInOut, alignment: Alignment.topCenter, child: padded),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Row(
            children: <Widget>[
              _Swap(
                child: listening
                    ? _BarButton(key: const ValueKey<IconData>(AppIcons.close), icon: AppIcons.close, label: l10n.quickNoteCancelSpeaking, color: palette.muted, onTap: onDiscard)
                    : switch (onCamera) {
                        final VoidCallback open => _BarButton(key: const ValueKey<IconData>(AppIcons.camera), icon: AppIcons.camera, label: l10n.homeQuickBill, color: palette.muted, onTap: open),
                        null => const SizedBox.shrink(),
                      },
              ),
              Expanded(
                child: _Swap(
                  child: listening
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
                          child: VoiceWave(level: level),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              // One place at the end: the microphone while the box is empty, Send once there is something to send.
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (BuildContext _, TextEditingValue value, Widget? _) {
                  final (IconData icon, String label, VoidCallback onTap) = switch (onSpeak) {
                    final VoidCallback stop when listening => (AppIcons.stop, l10n.quickNoteStopSpeaking, stop),
                    final VoidCallback speak when value.text.trim().isEmpty => (AppIcons.mic, l10n.quickNoteSpeak, speak),
                    _ => (AppIcons.send, l10n.quickNoteSend, onSend),
                  };

                  // Fades only as voice starts or stops: while typing, Send is there at once.
                  return _Swap(child: _BarButton(key: ValueKey<bool>(listening), icon: icon, label: label, color: palette.primary, onTap: onTap));
                },
              ),
            ],
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
      child: ListenableBuilder(
        listenable: focusNode,
        builder: (BuildContext _, Widget? row) {
          return AnimatedContainer(
            duration: duration,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
            decoration: BoxDecoration(
              color: palette.chip,
              borderRadius: BorderRadius.circular(AppSpacing.r24),
              border: Border.all(color: listening
                    ? palette.primary
                    : focusNode.hasFocus
                        ? palette.focusBorder
                        : palette.dash, width: AppSpacing.stroke),
            ),
            child: row,
          );
        },
        child: content,
      ),
    );
  }
}

/// Fades one piece of the box into the next.
class _Swap extends StatelessWidget {
  const _Swap({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(duration: AppMotion.of(context, AppMotion.base), child: child);
  }
}

/// A bare icon inside the input box: no circle of its own, so the box reads as one.
class _BarButton extends StatelessWidget {
  const _BarButton({super.key, required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      // No ripple in the box; the microphone and the X answer with a tick instead.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: AppSpacing.touchTarget,
          child: Center(child: AppIcon(icon, color: color)),
        ),
      ),
    );
  }
}
