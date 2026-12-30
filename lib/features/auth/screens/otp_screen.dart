// Mock: 6 digit apa pun diterima.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/routes.dart';
import '../../../core/extensions/context_extensions.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpState();
}

class _OtpState extends State<OtpScreen> {
  static const _wait = 60;

  Timer? _timer;
  int _left = _wait;
  String _code = '';

  @override
  void initState() {
    super.initState();
    _countdown();
  }

  void _countdown() {
    _timer?.cancel();
    _left = _wait;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _left--);
      if (_left <= 0) {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.otpTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Stack(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < 6; i++)
                      Container(
                        width: 40,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: context.colors.outline),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          i < _code.length ? _code[i] : '',
                          style: context.textTheme.headlineSmall,
                        ),
                      ),
                  ],
                ),
                // TextField transparan di atas kotak untuk menerima input.
                Positioned.fill(
                  child: Opacity(
                    opacity: 0,
                    child: TextField(
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      onChanged: (v) {
                        setState(() => _code = v);
                        if (v.length == 6) {
                          context.go(Routes.authProfileSetup);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: _left > 0 ? null : () => setState(_countdown),
              child: Text(_left > 0 ? '${l10n.resend} ($_left)' : l10n.resend),
            ),
          ],
        ),
      ),
    );
  }
}
