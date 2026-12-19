import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../utils/format.dart';

/// "Expires in 2 h 05 m" that ticks once a minute and turns red in the last hour.
class ExpiryCountdown extends StatefulWidget {
  const ExpiryCountdown({super.key, required this.expiresAt, this.now});
  final DateTime expiresAt;

  /// Clock override for tests.
  final DateTime Function()? now;

  @override
  State<ExpiryCountdown> createState() => _ExpiryCountdownState();
}

class _ExpiryCountdownState extends State<ExpiryCountdown> {
  Timer? _timer;

  DateTime get _now => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final left = widget.expiresAt.difference(_now);
    final text = formatRemaining(left);
    final urgent = text == null || left < const Duration(hours: 1);
    final color = urgent ? Colors.red.shade700 : Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.timer_outlined, size: 16, color: color),
      const SizedBox(width: 4),
      Text(text == null ? l.expiredLabel : l.expiresIn(text), style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }
}
