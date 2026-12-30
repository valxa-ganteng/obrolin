import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Latar ruang chat. Kalau aset gagal dimuat, tinggal warna chatBg.
class ChatWallpaper extends StatelessWidget {
  const ChatWallpaper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.chatColors.chatBg,
        image: DecorationImage(
          image: const AssetImage('assets/images/chat_bg_doodle.png'),
          repeat: ImageRepeat.repeat,
          opacity: dark ? 0.4 : 0.06,
          onError: (_, _) {},
        ),
      ),
      child: child,
    );
  }
}
