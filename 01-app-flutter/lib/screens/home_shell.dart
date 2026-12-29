import 'dart:io' show Platform;

import 'package:cupertino_native/cupertino_native.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../services/report_service.dart';
import '../ui/glass.dart';
import '../services/session.dart';
import '../services/user_service.dart';
import 'profile_screen.dart';
import 'reports_list_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0; // 0 = Lista, 2 = Perfil (1 = Crear abre una ruta)
  int _listRefresh = 0;
  int _profileRefresh = 0;

  void _bumpList() => setState(() => _listRefresh++);

  Future<void> _openCreate() async {
    final result = await Navigator.of(context).pushNamed(Routes.create);
    if (result == true) _bumpList();
  }

  Future<void> _openReport(int id) async {
    final result = await Navigator.of(context).pushNamed(Routes.detail, arguments: id);
    if (result == true) _bumpList();
  }

  Future<void> _logout() async {
    await context.read<Session>().clear();
  }

  void _onTab(int i) {
    if (i == 1) {
      _openCreate();
    } else if (i == 2) {
      setState(() {
        _profileRefresh++;
        _index = i;
      });
    } else {
      setState(() => _index = i);
    }
  }

  // En iOS se usa el UITabBar nativo; en el resto (y en tests), el dock propio.
  Widget _buildNav(BuildContext context) {
    if (!kIsWeb && Platform.isIOS) {
      return CNTabBar(
        items: const [
          CNTabBarItem(label: 'Lista', icon: CNSymbol('square.grid.2x2')),
          CNTabBarItem(label: 'Crear', icon: CNSymbol('plus.circle.fill')),
          CNTabBarItem(label: 'Perfil', icon: CNSymbol('person.fill')),
        ],
        currentIndex: _index,
        onTap: _onTab,
        tint: Theme.of(context).colorScheme.primary,
      );
    }
    return GlassDock(
      child: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _onTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Lista',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Crear',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.read<Session>();
    final reportService = context.read<ReportService>();
    final userService = context.read<UserService>();

    final pages = [
      ReportsListScreen(
        reportService: reportService,
        session: session,
        onOpenReport: _openReport,
        onCreate: _openCreate,
        refreshSignal: _listRefresh,
      ),
      ProfileScreen(userService: userService, onLogout: _logout, refreshSignal: _profileRefresh),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index == 2 ? 1 : 0, children: pages),
      bottomNavigationBar: _buildNav(context),
    );
  }
}
