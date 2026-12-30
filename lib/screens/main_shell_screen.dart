import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';
import '../core/widgets/pharma_bottom_nav.dart';
import 'billing/new_sale_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'inventory/inventory_screen.dart';
import 'reports/reports_screen.dart';

/// 4-tab bottom navigation shell preserving tab state with [IndexedStack].
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShellScreen> createState() => MainShellScreenState();
}

class MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  /// Switches the active navigation tab programmatically (e.g., from Dashboard).
  void switchTab(int index) {
    if (index < 0 || index > 3 || index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(onSwitchTab: switchTab),
      const InventoryScreen(),
      const NewSaleScreen(),
      const ReportsScreen(),
    ];

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: PharmaBottomNav(
        selectedIndex: _currentIndex,
        onDestinationSelected: switchTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: 'Inventory',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'New Sale',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
