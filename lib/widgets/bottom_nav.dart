// widgets/bottom_nav.dart
import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  final String role;
  final ValueChanged<int> onTap;

  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.role,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = role == 'ADMIN' ? _adminItems : _customerItems;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2563EB),
        unselectedItemColor: const Color(0xFFAAAAAA),
        backgroundColor: Colors.white,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w400,
        ),
        elevation: 0,
        items: items,
      ),
    );
  }
}

const List<BottomNavigationBarItem> _adminItems = [
  BottomNavigationBarItem(
    icon: Icon(Icons.home_outlined),
    activeIcon: Icon(Icons.home_rounded),
    label: 'Beranda',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.grid_view_outlined),
    activeIcon: Icon(Icons.grid_view_rounded),
    label: 'Layanan',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.people_outline_rounded),
    activeIcon: Icon(Icons.people_rounded),
    label: 'Pelanggan',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.receipt_long_outlined),
    activeIcon: Icon(Icons.receipt_long_rounded),
    label: 'Tagihan',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.person_outline_rounded),
    activeIcon: Icon(Icons.person_rounded),
    label: 'Profil',
  ),
];

const List<BottomNavigationBarItem> _customerItems = [
  BottomNavigationBarItem(
    icon: Icon(Icons.home_outlined),
    activeIcon: Icon(Icons.home_rounded),
    label: 'Beranda',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.payment_outlined),
    activeIcon: Icon(Icons.payment_rounded),
    label: 'Pembayaran',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.person_outline_rounded),
    activeIcon: Icon(Icons.person_rounded),
    label: 'Profil',
  ),
];