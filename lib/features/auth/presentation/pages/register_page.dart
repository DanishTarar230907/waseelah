import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../profile/domain/entities/provider_type.dart';
import '../../../sectors/presentation/providers/sector_providers.dart';
import '../../domain/entities/sign_up_data.dart';
import '../../domain/entities/user_role.dart';
import '../providers/auth_providers.dart';
import '../widgets/labels.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _orgName = TextEditingController();
  UserRole _role = UserRole.donor;
  String? _sectorId;
  ProviderType? _providerType;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _orgName]) {
      c.dispose();
    }
    super.dispose();
  }

  void _selectRole(UserRole role) => setState(() {
        _role = role;
        _providerType = ProviderType.forRole(role).firstOrNull;
      });

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final result = await ref.read(authControllerProvider.notifier).signUp(SignUpData(
          email: _email.text,
          password: _password.text,
          fullName: _name.text,
          role: _role,
          phone: _phone.text,
          sectorId: _role == UserRole.candidate ? _sectorId : null,
          orgName: _role.isProvider ? _orgName.text : null,
          providerType: _role.isProvider ? _providerType : null,
        ));
    if (!mounted) return;
    result.when(
      success: (signedIn) async {
        if (signedIn) return; // router redirects by role (or to the approval screen)
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(l.confirmEmailTitle),
            content: Text(l.confirmEmailBody),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l.ok))],
          ),
        );
        if (mounted) context.go('/login');
      },
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;
    final types = ProviderType.forRole(_role);
    return Scaffold(
      appBar: AppBar(title: Text(l.signUp)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(l.iAmA, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final role in UserRole.selfRegistrable)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RoleCard(
                      key: Key('role-${role.name}'),
                      role: role,
                      title: roleLabel(l, role),
                      hint: roleHint(l, role),
                      selected: _role == role,
                      onTap: () => _selectRole(role),
                    ),
                  ),
                const SizedBox(height: 12),
                TextField(key: const Key('reg-name'), controller: _name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l.fullName, prefixIcon: const Icon(Icons.person_outline))),
                const SizedBox(height: 14),
                if (_role.isProvider) ...[
                  TextField(key: const Key('reg-org'), controller: _orgName, decoration: InputDecoration(labelText: l.orgName, prefixIcon: const Icon(Icons.business_outlined))),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<ProviderType>(
                    initialValue: _providerType,
                    decoration: InputDecoration(labelText: l.providerType),
                    items: [for (final t in types) DropdownMenuItem(value: t, child: Text(providerTypeLabel(l, t)))],
                    onChanged: (v) => setState(() => _providerType = v),
                  ),
                  const SizedBox(height: 14),
                ],
                if (_role == UserRole.candidate) ...[
                  _SectorPicker(selected: _sectorId, label: l.sector, onChanged: (id) => setState(() => _sectorId = id)),
                  const SizedBox(height: 14),
                ],
                TextField(key: const Key('reg-email'), controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: l.email, prefixIcon: const Icon(Icons.mail_outline))),
                const SizedBox(height: 14),
                TextField(key: const Key('reg-phone'), controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.phone, prefixIcon: const Icon(Icons.phone_outlined))),
                const SizedBox(height: 14),
                TextField(key: const Key('reg-password'), controller: _password, obscureText: true, decoration: InputDecoration(labelText: l.password, prefixIcon: const Icon(Icons.lock_outline))),
                const SizedBox(height: 24),
                BusyButton(key: const Key('reg-submit'), label: l.signUp, busy: busy, onPressed: _submit),
                const SizedBox(height: 8),
                TextButton(onPressed: busy ? null : () => context.go('/login'), child: Text(l.haveAccount)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({super.key, required this.role, required this.title, required this.hint, required this.selected, required this.onTap});
  final UserRole role;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : scheme.surfaceContainerLowest,
          border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Icon(roleIcon(role), size: 30, color: scheme.primary),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 2),
            Text(hint, style: Theme.of(context).textTheme.bodySmall),
          ])),
          if (selected) Icon(Icons.check_circle, color: scheme.primary),
        ]),
      ),
    );
  }
}

class _SectorPicker extends ConsumerWidget {
  const _SectorPicker({required this.selected, required this.label, required this.onChanged});
  final String? selected;
  final String label;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectors = ref.watch(sectorsProvider);
    return sectors.when(
      loading: () => const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator()),
      error: (e, _) => SizedBox(height: 140, child: ErrorView(error: e, onRetry: () => ref.invalidate(sectorsProvider))),
      data: (list) => DropdownButtonFormField<String>(
        key: const Key('reg-sector'),
        initialValue: selected,
        decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.map_outlined)),
        items: [for (final s in list) DropdownMenuItem(value: s.id, child: Text(s.code))],
        onChanged: onChanged,
      ),
    );
  }
}
