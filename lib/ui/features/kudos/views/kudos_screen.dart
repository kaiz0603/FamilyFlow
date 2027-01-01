import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/kudos.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/form_widgets.dart';
import '../../../core/ui_components.dart';
import '../view_models/kudos_view_model.dart';
import 'give_kudos_sheet.dart';

/// The Kudos Jar: what Members thanked each other for, newest first.
class KudosScreen extends StatelessWidget {
  const KudosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<KudosViewModel>();
    final scheme = Theme.of(context).colorScheme;
    return AmbientBackdrop(
      mood: AmbientMood.companion,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l.kudosTitle)),
        body: !vm.hasFamily
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Text(l.kudosNoFamily),
              )
            : !vm.loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  28 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  ErrorLine(vm.error),
                  FilledButton.icon(
                    onPressed: vm.others.isEmpty
                        ? null
                        : () => showGiveKudosSheet(context, vm),
                    icon: const Icon(
                      Icons.volunteer_activism_outlined,
                      size: 20,
                    ),
                    label: Text(l.kudosGive),
                  ),
                  const SizedBox(height: 16),
                  if (vm.kudos.isEmpty && vm.error == null)
                    SoftCard(
                      child: Text(
                        l.kudosEmpty,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  for (final k in vm.kudos)
                    Padding(
                      key: ValueKey(k.id),
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _KudosTile(k),
                    ),
                ],
              ),
      ),
    );
  }
}

class _KudosTile extends StatelessWidget {
  const _KudosTile(this.kudos);

  final Kudos kudos;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<KudosViewModel>();
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final from = vm.nameOf(kudos.fromUid) ?? l.formerMember;
    final to = vm.nameOf(kudos.toUid) ?? l.formerMember;
    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MemberAvatar(name: from, seed: kudos.fromUid, radius: 19),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.kudosFromTo(from, to),
                  semanticsLabel: l.kudosFromToLabel(from, to),
                  style: text.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(kudos.text, style: text.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  DateFormat.yMMMd(locale).format(kudos.createdAt),
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          if (vm.canDelete(kudos))
            IconButton(
              tooltip: l.delete,
              onPressed: () => _delete(context, vm),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, KudosViewModel vm) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.kudosDeleteTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok == true) await vm.delete(kudos);
  }
}
