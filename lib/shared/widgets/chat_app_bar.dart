import 'package:material_ui/material_ui.dart';

import '../../core/extensions/context_extensions.dart';
import 'avatar.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({
    super.key,
    required this.name,
    this.subtitle,
    this.photoUrl,
    this.onTitleTap,
    this.onCall,
    this.onVideoCall,
    this.onMore,
  });

  final String name;
  final String? subtitle;
  final String? photoUrl;
  final VoidCallback? onTitleTap;
  final VoidCallback? onCall;
  final VoidCallback? onVideoCall;
  final VoidCallback? onMore;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final status = subtitle;
    return AppBar(
      titleSpacing: 0,
      title: InkWell(
        onTap: onTitleTap,
        child: Row(
          children: [
            Avatar(name: name, photoUrl: photoUrl, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17),
                  ),
                  if (status != null)
                    Text(
                      status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          onPressed: onVideoCall,
          tooltip: context.l10n.videoCall,
          icon: const Icon(Icons.videocam),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: onCall,
          tooltip: context.l10n.voiceCall,
          icon: const Icon(Icons.call),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: onMore,
          tooltip: context.l10n.more,
          icon: const Icon(Icons.more_vert),
        ),
      ],
    );
  }
}
