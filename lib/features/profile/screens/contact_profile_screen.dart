import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_contacts.dart';
import '../../../shared/widgets/avatar.dart';

class ContactProfileScreen extends StatelessWidget {
  const ContactProfileScreen({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final name = mockContacts[uid] ?? uid;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.contactProfileTitle)),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 24),
            Avatar(name: name, size: 140),
            const SizedBox(height: 12),
            Text(name, style: context.textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
