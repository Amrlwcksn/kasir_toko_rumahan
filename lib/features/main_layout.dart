import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../shared/theme.dart';
import 'cashier/cashier_screen.dart';
import 'inventory/inventory_screen.dart';
import 'history/history_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const CashierScreen(),
    const InventoryScreen(),
    const HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar (Enterprise Slate)
          NavigationRail(
            backgroundColor: AppTheme.sidebarColor,
            unselectedIconTheme: const IconThemeData(
              color: Colors.white60,
              size: 22,
            ),
            selectedIconTheme: const IconThemeData(
              color: Colors.white,
              size: 24,
            ),
            unselectedLabelTextStyle: GoogleFonts.inter(
              color: Colors.white60,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            selectedLabelTextStyle: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            indicatorColor: AppTheme.primaryColor.withOpacity(0.15),
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            labelType: NavigationRailLabelType.all,
            leading: Column(
              children: [
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  ),
                  child: const Icon(
                    Icons.point_of_sale_rounded,
                    size: 24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'KASIR PRO',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(Icons.grid_view_rounded),
                label: Text('KASIR'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2_rounded),
                label: Text('STOK'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.analytics_outlined),
                selectedIcon: Icon(Icons.analytics_rounded),
                label: Text('LAPORAN'),
              ),
            ],
          ),
          // Content Area
          Expanded(
            child: Container(
              color: AppTheme.backgroundColor,
              child: _screens[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }
}
