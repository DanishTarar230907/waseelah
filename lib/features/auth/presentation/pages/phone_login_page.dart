import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_providers.dart';

/// Two-step phone sign-in: send an SMS code, then verify it. Needs an SMS provider enabled in Supabase Auth.
class PhoneLoginPage extends ConsumerStatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  ConsumerState<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends ConsumerState<PhoneLoginPage> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final result = await ref.read(authControllerProvider.notifier).sendOtp(_phone.text);
    if (!mounted) return;
    final failure = result.failureOrNull;
    if (failure != null) {
      showFailure(context, failure);
    } else {
      setState(() => _codeSent = true);
    }
  }

  Future<void> _verify() async {
    final result = await ref.read(authControllerProvider.notifier).verifyOtp(_phone.text, _code.text);
    if (!mounted) return;
    final failure = result.failureOrNull;
    if (failure != null) {
      showFailure(context, failure);
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst); // the router then redirects by role
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;
    return Scaffold(
      appBar: AppBar(title: Text(l.usePhone)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextField(
                  key: const Key('phone-number'),
                  controller: _phone,
                  enabled: !_codeSent,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: l.phoneRequired, hintText: '03xx xxxxxxx', prefixIcon: const Icon(Icons.phone_outlined)),
                ),
                const SizedBox(height: 16),
                if (_codeSent) ...[
                  TextField(
                    key: const Key('phone-code'),
                    controller: _code,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(labelText: l.otpCode, prefixIcon: const Icon(Icons.pin_outlined)),
                  ),
                  const SizedBox(height: 8),
                  BusyButton(label: l.verifyCode, busy: busy, onPressed: _verify),
                ] else
                  BusyButton(label: l.sendCode, busy: busy, onPressed: _send),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
