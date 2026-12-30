import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/constants/routes.dart';
import '../../core/extensions/context_extensions.dart';

/// App bar + tab bar bersama untuk Chat, Status, dan Panggilan.
class HomeShell extends StatefulWidget {
  const HomeShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 3,
    vsync: this,
    initialIndex: widget.navigationShell.currentIndex,
  );

  @override
  void didUpdateWidget(HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = widget.navigationShell.currentIndex;
    if (_tabs.index != index) {
      _tabs.index = index;
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _onTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.chatColors;
    final current = widget.navigationShell.currentIndex;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          if (kDebugMode)
            IconButton(
              tooltip: l10n.devTitle,
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () => context.go(Routes.dev),
            ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          onTap: _onTap,
          indicatorColor: colors.headerFg,
          indicatorWeight: 3,
          labelColor: colors.headerFg,
          unselectedLabelColor: colors.headerFg.withValues(alpha: 0.7),
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          tabs: [
            for (final (index, icon, label) in [
              (0, Icons.chat_bubble_outline, l10n.tabChats),
              (1, Icons.donut_large, l10n.tabStatus),
              (2, Icons.call_outlined, l10n.tabCalls),
            ])
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 22,
                      color: index == current
                          ? colors.headerFg
                          : colors.headerFg.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 6),
                    Text(label),
                  ],
                ),
              ),
          ],
        ),
      ),
      body: widget.navigationShell,
    );
  }
}
