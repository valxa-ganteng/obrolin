// /profile/:uid: profil kontak lain.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class ContactProfileScreen extends StatelessWidget {
  const ContactProfileScreen({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: context.l10n.contactProfileTitle,
    parameter: uid,
  );
}
