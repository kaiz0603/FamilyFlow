import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/kudos_view_model.dart';

/// Home entry to the Kudos Jar with the newest Kudos. Takes no space, not even
/// its gap to the card above, while there is nobody to thank.
class KudosCard extends StatelessWidget {
  const KudosCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<KudosViewModel>();
    if (!vm.loaded || vm.others.isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final body = text.bodySmall?.copyWith(color: p.onRoseSoft);
    final newest = vm.kudos.firstOrNull;
    final from = newest == null
        ? ''
        : vm.nameOf(newest.fromUid) ?? l.formerMember;
    final to = newest == null ? '' : vm.nameOf(newest.toUid) ?? l.formerMember;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        button: true,
        child: MergeSemantics(
          child: SoftCard(
            color: p.roseSoft,
            borderColor: p.roseAccent.withValues(alpha: 0.30),
            padding: const EdgeInsets.all(15),
            onTap: () => context.push(Routes.kudos),
            child: Row(
              children: [
                IconBadge(
                  icon: Icons.volunteer_activism_outlined,
                  background: p.cardSurface.withValues(alpha: 0.90),
                  foreground: p.onRoseSoft,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.kudosTitle,
                        style: text.titleMedium?.copyWith(color: p.onRoseSoft),
                      ),
                      const SizedBox(height: 2),
                      if (newest == null)
                        Text(l.kudosEmpty, style: body)
                      else ...[
                        Text(
                          l.kudosFromTo(from, to),
                          semanticsLabel: l.kudosFromToLabel(from, to),
                          style: body?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          newest.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: body,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: p.onRoseSoft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
