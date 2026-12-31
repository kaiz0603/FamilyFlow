import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/user_profile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/form_widgets.dart';
import '../../../core/motion.dart';
import '../../../core/privacy_policy.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/settings_view_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmLeave(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final vm = context.read<SettingsViewModel>();
    final isParent = vm.profile?.role == Role.parent;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.leaveFamily),
        content: Text(
          isParent
              ? [l.leaveFamilyBody, l.leaveFamilyLastParentBody].join('\n\n')
              : l.leaveFamilyBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.leaveFamily),
          ),
        ],
      ),
    );
    if (ok == true) await vm.leaveFamily();
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final vm = context.read<SettingsViewModel>();
    final password = await showDialog<String>(
      context: context,
      builder: (_) => _DeleteAccountDialog(
        inFamily: vm.inFamily,
        withPassword: vm.hasPassword,
      ),
    );
    if (password != null) {
      await vm.deleteAccount(vm.hasPassword ? password : null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<SettingsViewModel>();
    final profile = vm.profile;
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final text = Theme.of(context).textTheme;

    return AmbientBackdrop(
      mood: AmbientMood.calm,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l.tabSettings)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            if (profile != null) ...[
              FadeSlideIn(
                child: SoftCard(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [p.cardSurface, p.subtleSurface],
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      MemberAvatar(
                        name: profile.displayName,
                        seed: profile.uid,
                        radius: 26,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(profile.displayName, style: text.titleLarge),
                            const SizedBox(height: 4),
                            Text(
                              '${profile.role == Role.parent ? l.roleParent : l.roleChild}'
                              ' · ${vm.email ?? ''}',
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
            FadeSlideIn(
              delay: const Duration(milliseconds: 45),
              child: SoftCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconBadge(
                          icon: Icons.translate_rounded,
                          background: p.skySoft,
                          foreground: p.onSkySoft,
                          size: 34,
                          iconSize: 18,
                          radius: 10,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l.settingsLanguage,
                            style: text.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Full width below the title so 200% text scales cleanly.
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'zh', label: Text(l.languageZh)),
                        ButtonSegment(value: 'en', label: Text(l.languageEn)),
                      ],
                      selected: {profile?.locale ?? 'en'},
                      onSelectionChanged: vm.busy
                          ? null
                          : (s) {
                              HapticFeedback.selectionClick();
                              vm.setLocale(s.single);
                            },
                      showSelectedIcon: false,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const FadeSlideIn(
              delay: Duration(milliseconds: 90),
              child: _Reminders(),
            ),
            const SizedBox(height: 20),
            ErrorLine(vm.error),
            FadeSlideIn(
              delay: const Duration(milliseconds: 135),
              child: SoftCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    if (vm.inFamily) ...[
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 2,
                        ),
                        leading: IconBadge(
                          icon: Icons.group_off_outlined,
                          background: p.amberSoft,
                          foreground: p.onAmberSoft,
                          size: 38,
                          iconSize: 19,
                        ),
                        title: Text(l.leaveFamily),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: vm.busy ? null : () => _confirmLeave(context),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Divider(),
                      ),
                    ],
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      leading: IconBadge(
                        icon: Icons.privacy_tip_outlined,
                        background: scheme.primaryContainer,
                        foreground: scheme.onPrimaryContainer,
                        size: 38,
                        iconSize: 19,
                      ),
                      title: Text(l.privacyPolicy),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => openPrivacyPolicy(context),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(),
                    ),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      leading: IconBadge(
                        icon: Icons.logout_rounded,
                        background: p.lavenderSoft,
                        foreground: p.onLavenderSoft,
                        size: 38,
                        iconSize: 19,
                      ),
                      title: Text(l.signOut),
                      onTap: vm.busy ? null : vm.signOut,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(),
                    ),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      leading: IconBadge(
                        icon: Icons.delete_forever_outlined,
                        background: scheme.errorContainer,
                        foreground: scheme.onErrorContainer,
                        size: 38,
                        iconSize: 19,
                      ),
                      title: Text(
                        l.deleteAccount,
                        style: TextStyle(
                          color: scheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: vm.busy ? null : () => _confirmDelete(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two opt-in Reminders (PRD F8.3): weekly check-in, daily Challenge check-in.
class _Reminders extends StatelessWidget {
  const _Reminders();

  Future<void> _pickTime(
    BuildContext context,
    int minutes,
    Future<void> Function(int) save,
  ) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (t != null) await save(t.hour * 60 + t.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<SettingsViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final r = vm.reminders;
    String time(int m) =>
        TimeOfDay(hour: m ~/ 60, minute: m % 60).format(context);
    // 2024-01-01 is a Monday, so day N of January is weekday N.
    String day(int weekday) =>
        DateFormat.EEEE(l.localeName).format(DateTime(2024, 1, weekday));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l.settingsReminders),
        SoftCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                title: Text(l.remindersWeekly),
                subtitle: Text(l.remindersWeeklySubtitle),
                value: r.weeklyOn,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  vm.setWeekly(v);
                },
              ),
              if (r.weeklyOn) ...[
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(l.remindersDay),
                  trailing: Semantics(
                    label: l.remindersDay,
                    child: DropdownButton<int>(
                      underline: const SizedBox.shrink(),
                      value: r.weekday,
                      onChanged: (v) => vm.setWeekday(v!),
                      items: [
                        for (var d = 1; d <= 7; d++)
                          DropdownMenuItem(value: d, child: Text(day(d))),
                      ],
                    ),
                  ),
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(l.remindersTime),
                  trailing: SoftPill(
                    label: time(r.weeklyMinutes),
                    background: p.subtleSurface,
                    foreground: scheme.onSurface,
                  ),
                  onTap: () =>
                      _pickTime(context, r.weeklyMinutes, vm.setWeeklyMinutes),
                ),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(),
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                title: Text(l.remindersDaily),
                subtitle: Text(l.remindersDailySubtitle),
                value: r.dailyOn,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  vm.setDaily(v);
                },
              ),
              if (r.dailyOn)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(l.remindersTime),
                  trailing: SoftPill(
                    label: time(r.dailyMinutes),
                    background: p.subtleSurface,
                    foreground: scheme.onSurface,
                  ),
                  onTap: () =>
                      _pickTime(context, r.dailyMinutes, vm.setDailyMinutes),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(),
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                title: Text(l.remindersEvening),
                subtitle: Text(l.remindersEveningSubtitle),
                value: r.eveningOn,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  vm.setEvening(v);
                },
              ),
              if (r.eveningOn)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(l.remindersTime),
                  trailing: SoftPill(
                    label: time(r.eveningMinutes),
                    background: p.subtleSurface,
                    foreground: scheme.onSurface,
                  ),
                  onTap: () => _pickTime(
                    context,
                    r.eveningMinutes,
                    vm.setEveningMinutes,
                  ),
                ),
              if (vm.notificationsBlocked)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: SoftCallout(
                    icon: Icons.notifications_off_outlined,
                    text: l.remindersPermissionDenied,
                    background: scheme.errorContainer,
                    foreground: scheme.onErrorContainer,
                    iconColor: scheme.error,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Returns the password to re-authenticate with ('' for Google-only accounts,
/// which confirm in the Google picker next), or null on cancel.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({
    required this.inFamily,
    required this.withPassword,
  });

  final bool inFamily;
  final bool withPassword;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _emptyError = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.withPassword && _password.text.isEmpty) {
      setState(() => _emptyError = true);
      return;
    }
    Navigator.pop(context, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l.deleteAccount),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.deleteAccountBody),
          if (widget.inFamily) ...[
            const SizedBox(height: 8),
            Text(l.deleteAccountFamilyNote),
          ],
          const SizedBox(height: 12),
          if (widget.withPassword)
            TextField(
              controller: _password,
              obscureText: true,
              textInputAction: TextInputAction.done,
              onChanged: (_) {
                if (_emptyError) setState(() => _emptyError = false);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l.password,
                errorText: _emptyError ? l.fieldRequired : null,
              ),
            )
          else
            Text(l.deleteAccountGoogleNote),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _submit,
          child: Text(l.deleteAccountConfirm),
        ),
      ],
    );
  }
}
