import 'package:material_ui/material_ui.dart';

import '../../profile/screens/my_profile_screen.dart';

class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context) => const MyProfileScreen(setup: true);
}
