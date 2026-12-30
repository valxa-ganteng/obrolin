import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/routes.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_account.dart';

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneState();
}

class _PhoneState extends ConsumerState<PhoneScreen> {
  static const _codes = ['+62', '+60', '+65', '+1'];

  String _code = _codes.first;
  String _number = '';

  @override
  Widget build(BuildContext context) {
    final valid = _number.length >= 8;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.phoneTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                DropdownButton<String>(
                  value: _code,
                  items: [
                    for (final code in _codes)
                      DropdownMenuItem(value: code, child: Text(code)),
                  ],
                  onChanged: (v) => setState(() => _code = v ?? _code),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: context.l10n.phoneLabel,
                    ),
                    onChanged: (v) => setState(() => _number = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: valid
                  ? () {
                      final local = _number.replaceFirst(RegExp('^0+'), '');
                      ref
                          .read(accountProvider.notifier)
                          .change((a) => a.copyWith(phone: '$_code$local'));
                      context.push(Routes.authOtp);
                    }
                  : null,
              child: Text(context.l10n.next),
            ),
          ],
        ),
      ),
    );
  }
}
