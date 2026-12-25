import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/assistant/chat_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/app_error_text.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/assistant_view_model.dart';

/// A private chat with the Assistant (ADR 0008).
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  int _lastScrollSignature = 0;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(AssistantViewModel vm) {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    vm.send(text);
  }

  Future<void> _confirmClear(AssistantViewModel vm) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.assistantClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok == true) await vm.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<AssistantViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final allowed = vm.access == AssistantAccess.allowed;

    // Keep the newest line in view only when messages or streaming text grow,
    // so we don't fight manual or screen-reader scrolling.
    final scrollSignature =
        vm.messages.length * 100000 + vm.streaming.length + (vm.sending ? 1 : 0);
    if (scrollSignature != _lastScrollSignature) {
      _lastScrollSignature = scrollSignature;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
      });
    }

    return AmbientBackdrop(
      mood: AmbientMood.companion,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l.assistantTitle),
          actions: [
            if (allowed && vm.messages.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: l.assistantClear,
                onPressed: vm.sending ? null : () => _confirmClear(vm),
              ),
          ],
        ),
        body: switch (vm.access) {
          AssistantAccess.underAge => _Centered(
            icon: Icons.lock_outline_rounded,
            text: l.assistantUnderAge,
          ),
          AssistantAccess.emulator => _Centered(
            icon: Icons.cloud_off_rounded,
            text: l.assistantEmulator,
          ),
          AssistantAccess.allowed => Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: SoftCallout(
                        icon: Icons.shield_outlined,
                        text: l.assistantNotice,
                        background: p.lavenderSoft,
                        foreground: p.onLavenderSoft,
                        iconColor: p.onLavenderSoft,
                      ),
                    ),
                    for (final m in vm.messages) _Bubble(m),
                    if (vm.sending)
                      vm.streaming.isEmpty
                          ? Semantics(
                              liveRegion: true,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.warmAccentSoft,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ThinkingDots(color: p.onWarmAccentSoft),
                                      const SizedBox(width: 10),
                                      Flexible(
                                        child: Text(
                                          l.assistantThinking,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: p.onWarmAccentSoft,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : _Bubble(
                              ChatMessage(fromUser: false, text: vm.streaming),
                            ),
                    if (vm.error case final e?)
                      Semantics(
                        liveRegion: true,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                            decoration: BoxDecoration(
                              color: scheme.errorContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                Text(
                                  e.message(l),
                                  style: TextStyle(
                                    color: scheme.onErrorContainer,
                                  ),
                                ),
                                TextButton(
                                  onPressed: vm.retry,
                                  child: Text(l.retry),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: p.cardSurface,
                  border: Border(top: BorderSide(color: p.cardBorder)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _input,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(vm),
                            decoration: InputDecoration(
                              hintText: l.assistantHint,
                              fillColor: p.canvas,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(22),
                                borderSide: BorderSide(color: p.cardBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(22),
                                borderSide: BorderSide(color: p.cardBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(22),
                                borderSide: BorderSide(
                                  color: scheme.primary,
                                  width: 1.6,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        PressableScale(
                          enabled: !vm.sending,
                          child: IconButton.filled(
                            icon: const Icon(Icons.send),
                            tooltip: l.assistantSend,
                            onPressed: vm.sending ? null : () => _send(vm),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: SoftCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconBadge(
                icon: icon,
                size: 54,
                iconSize: 26,
                radius: 16,
                background: p.subtleSurface,
                foreground: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.m);

  final ChatMessage m;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final user = m.fromUser;
    return FadeSlideIn(
      offsetY: 8,
      startScale: 0.96,
      duration: AppMotion.micro,
      child: Align(
        alignment: user ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.84,
          ),
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            color: user ? scheme.primary : p.cardSurface,
            border: user ? null : Border.all(color: p.cardBorder),
            boxShadow: [
              BoxShadow(
                color: p.cardShadow,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(user ? 18 : 5),
              bottomRight: Radius.circular(user ? 5 : 18),
            ),
          ),
          child: SelectableText(
            m.text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: user ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
