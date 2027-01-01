import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/kudos.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/form_widgets.dart';
import '../../../core/ui_components.dart';
import '../view_models/kudos_view_model.dart';

/// [vm] is passed on because a sheet is built outside the route's providers.
Future<void> showGiveKudosSheet(BuildContext context, KudosViewModel vm) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: vm,
        child: const _GiveKudosSheet(),
      ),
    );

class _GiveKudosSheet extends StatefulWidget {
  const _GiveKudosSheet();

  @override
  State<_GiveKudosSheet> createState() => _GiveKudosSheetState();
}

class _GiveKudosSheetState extends State<_GiveKudosSheet> {
  final _text = TextEditingController();
  String? _toUid;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send(KudosViewModel vm, String toUid) async {
    // A second tap can arrive before the sheet has closed.
    if (_sending) return;
    _sending = true;
    final ok = await vm.send(toUid: toUid, text: _text.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<KudosViewModel>();
    final text = Theme.of(context).textTheme;
    final others = vm.others;
    // Never moves on to somebody else when the chosen Member leaves.
    final toUid = _toUid == null && others.length == 1
        ? others.single.uid
        : others.where((m) => m.uid == _toUid).firstOrNull?.uid;
    if (!vm.hasFamily) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
        child: Text(l.kudosNoFamily),
      );
    }
    final starters = [
      l.kudosStarterHelp,
      l.kudosStarterListen,
      l.kudosStarterRemember,
      l.kudosStarterEffort,
      l.kudosStarterLaugh,
      l.kudosStarterPatient,
    ];
    String opening(String starter) => starter.replaceFirst(RegExp(r'…+$'), '');

    // The keyboard inset stays outside the scroll view: otherwise the field
    // counts as visible behind the keyboard and is never scrolled up.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.paddingOf(context).bottom,
        ),
        child: ValueListenableBuilder(
          valueListenable: _text,
          builder: (context, value, _) {
            final written = value.text.trim();
            final onlyStarter = starters.any(
              (s) => opening(s).trim() == written,
            );
            final tooLong = written.length > Kudos.maxTextLength;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErrorLine(vm.error),
                Text(l.kudosRecipient, style: text.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in others)
                      ChoiceChip(
                        label: Text(m.displayName, softWrap: true, maxLines: 3),
                        selected: m.uid == toUid,
                        onSelected: (_) => setState(() => _toUid = m.uid),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in starters)
                      ActionChip(
                        label: Text(s, softWrap: true, maxLines: 3),
                        // Never replaces the user's own words.
                        onPressed: written.isEmpty || onlyStarter
                            ? () => _text.value = TextEditingValue(
                                text: opening(s),
                                selection: TextSelection.collapsed(
                                  offset: opening(s).length,
                                ),
                              )
                            : null,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _text,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l.kudosHint,
                    // Not maxLength: that counts an emoji as 1, the rules as 2+.
                    counterText: '${written.length}/${Kudos.maxTextLength}',
                    helperText: onlyStarter ? l.kudosFinish : null,
                    errorText: tooLong ? l.kudosTooLong : null,
                  ),
                ),
                const SizedBox(height: 12),
                SoftCallout(
                  icon: Icons.visibility_outlined,
                  text: l.kudosNotice,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed:
                      toUid == null ||
                          onlyStarter ||
                          _sending ||
                          !Kudos.isValidText(written)
                      ? null
                      : () => _send(vm, toUid),
                  child: Text(l.assistantSend),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
