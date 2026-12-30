import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          if (kDebugMode)
            IconButton(
              tooltip: l10n.devTitle,
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () => context.go(Routes.dev),
            ),
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          onTap: _onTap,
          tabs: [
            Tab(text: l10n.tabChats),
            Tab(text: l10n.tabStatus),
            Tab(text: l10n.tabCalls),
          ],
        ),
      ),
      body: widget.navigationShell,
    );
  }
}
