import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/user_profile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/form_widgets.dart';
import '../../../core/ui_components.dart';
import '../../../core/validators.dart';
import '../view_models/profile_setup_view_model.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  Role _role = Role.parent;
  int? _birthYear;
  bool _parentTooYoung = false;

  // Includes years under 13 so the age gate can say why, instead of hiding them.
  final List<int> _years = [
    for (var y = DateTime.now().year - 5; y >= 1920; y--) y,
  ];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _parentTooYoung = false);
    if (!_form.currentState!.validate()) return;
    final vm = context.read<ProfileSetupViewModel>();
    final lang = Localizations.localeOf(context).languageCode;
    final outcome = await vm.submit(
      role: _role,
      displayName: _name.text,
      birthYear: _birthYear!,
      locale: lang == 'zh' ? 'zh' : 'en',
    );
    if (!mounted) return;
    switch (outcome) {
      case SetupOutcome.underAge:
        await _explainUnderAge();
        await vm.removeUnderAgeAccount();
      case SetupOutcome.parentTooYoung:
        setState(() => _parentTooYoung = true);
      case SetupOutcome.saved || SetupOutcome.failed:
        break; // saved: the router moves on; failed: vm.error is shown.
    }
  }

  Future<void> _explainUnderAge() {
    final l = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l.underAgeTitle),
        content: Text(l.underAgeBody),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<ProfileSetupViewModel>();
    final scheme = Theme.of(context).colorScheme;
    return FormPage(
      title: l.profileSetupTitle,
      subtitle: l.profileSetupIntro,
      children: [
        SoftCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.roleLabel, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 10),
              SegmentedButton<Role>(
                segments: [
                  ButtonSegment(
                    value: Role.parent,
                    label: Text(l.roleParent),
                    icon: const Icon(Icons.person_outline_rounded),
                  ),
                  ButtonSegment(
                    value: Role.child,
                    label: Text(l.roleChild),
                    icon: const Icon(Icons.child_care_rounded),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: (s) => setState(() {
                  _role = s.single;
                  _parentTooYoung = false;
                }),
              ),
              if (_role == Role.child) ...[
                const SizedBox(height: 12),
                SoftCallout(
                  icon: Icons.verified_user_outlined,
                  text: l.childPrivacyNote,
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                  iconColor: scheme.onPrimaryContainer,
                ),
              ],
              const SizedBox(height: 20),
              Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _name,
                      maxLength: UserProfile.maxNameLength,
                      decoration: InputDecoration(
                        labelText: l.displayName,
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      validator: (v) => Validators.displayName(l, v),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      initialValue: _birthYear,
                      decoration: InputDecoration(
                        labelText: l.birthYear,
                        prefixIcon: const Icon(Icons.cake_outlined),
                      ),
                      menuMaxHeight: 320,
                      items: [
                        for (final y in _years)
                          DropdownMenuItem(value: y, child: Text('$y')),
                      ],
                      onChanged: (y) => setState(() {
                        _birthYear = y;
                        _parentTooYoung = false;
                      }),
                      validator: (y) => y == null ? l.fieldRequired : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_parentTooYoung)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SoftCallout(
                    icon: Icons.info_outline_rounded,
                    text: l.parentTooYoung,
                    background: scheme.errorContainer,
                    foreground: scheme.onErrorContainer,
                    iconColor: scheme.error,
                  ),
                ),
              ErrorLine(vm.error),
              BusyButton(
                label: l.continueAction,
                busy: vm.busy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: vm.useAnotherAccount,
            child: Text(l.useAnotherAccount),
          ),
        ),
      ],
    );
  }
}
