import 'package:flutter/material.dart';

import '../screens/guide_screen.dart';
import '../screens/history_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/triage_screen.dart';
import '../services/app_controller.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.controller.isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading local records…'),
            ],
          ),
        ),
      );
    }

    final pages = [
      TriageScreen(controller: widget.controller),
      HistoryScreen(controller: widget.controller),
      GuideScreen(),
      SettingsScreen(controller: widget.controller),
    ];
    final destinations = const [
      NavigationDestination(icon: Icon(Icons.search), label: 'Diagnose'),
      NavigationDestination(icon: Icon(Icons.history), label: 'History'),
      NavigationDestination(
        icon: Icon(Icons.menu_book_outlined),
        label: 'Care guide',
      ),
      NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        label: 'Settings',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 840;
        final body = SafeArea(
          child: Column(
            children: [
              if (widget.controller.error != null)
                MaterialBanner(
                  content: Text(widget.controller.error!),
                  leading: const Icon(Icons.error_outline),
                  actions: [
                    TextButton(
                      onPressed: widget.controller.load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              Expanded(child: pages[_index]),
            ],
          ),
        );

        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (value) =>
                      setState(() => _index = value),
                  labelType: NavigationRailLabelType.all,
                  destinations: destinations
                      .map(
                        (destination) => NavigationRailDestination(
                          icon: destination.icon,
                          label: Text(destination.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() => _index = value),
            destinations: destinations,
          ),
        );
      },
    );
  }
}
