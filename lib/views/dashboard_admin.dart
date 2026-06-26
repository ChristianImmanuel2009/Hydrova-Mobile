// lib/views/dashboard_admin.dart
//
// ✅ FIX Bug #1: _pages[3] sebelumnya berisi Scaffold statis dengan teks
// "Halaman Tagihan" — bukan widget yang sesungguhnya. Diganti dengan
// AdminBillPage() yang merupakan halaman tagihan lengkap.
//
// ✅ FIX Bug #2 & #4: Setelah BillModel.dart diperbaiki (getter status,
// totalPrice, monthName ditambahkan), kode di _AdminHome dan _PendingCard
// yang mengakses b.status / b.totalPrice / b.monthName sekarang valid.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/bill_provider.dart';
import '../controllers/customer_provider.dart';
import '../controllers/service_provider.dart';
import '../models/bill_model.dart';
import '../views/service_view.dart';
import '../views/customer_view.dart';
import '../views/profile_view.dart';
import '../views/admin_bill.dart'; // ✅ FIX Bug #1: import halaman tagihan yang benar
import '../widgets/bottom_nav.dart';

// ─────────────────────────────────────────────────────────────
// Shell
// ─────────────────────────────────────────────────────────────
class DashboardAdmin extends StatefulWidget {
  const DashboardAdmin({super.key});
  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin> {
  int _currentIndex = 0;
  String _token = '';

  // ✅ FIX Bug #1: _pages[3] sekarang adalah AdminBillPage(),
  // bukan Scaffold kosong yang hanya menampilkan teks statis.
  final List<Widget> _pages = const [
    _AdminHome(),
    ServiceView(),
    CustomerView(),
    AdminBillPage(), // ✅ Halaman tagihan yang sesungguhnya
    ProfileView(),
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token') ?? '';
    if (mounted) {
      context.read<ServiceProvider>().loadServices(_token);
      context.read<CustomerProvider>().loadCustomers(_token);
      context.read<BillProvider>().loadBills(_token);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        role: 'ADMIN',
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Home tab — fully scrollable
// ─────────────────────────────────────────────────────────────
class _AdminHome extends StatefulWidget {
  const _AdminHome();
  @override
  State<_AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<_AdminHome> {
  String _name = 'Admin';

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _name = prefs.getString('username') ?? 'Admin');
  }

  void _goToTab(int i) {
    final shell = context.findAncestorStateOfType<_DashboardAdminState>();
    shell?.setState(() => shell._currentIndex = i);
  }

  static const double _overlap = 48.0;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer3<CustomerProvider, BillProvider, ServiceProvider>(
        builder: (_, cProv, bProv, sProv, __) {
          // ✅ FIX Bug #2: b.status sekarang valid karena BillModel sudah punya getter status
          final pending = bProv.bills.where((b) => b.status == 'PENDING').toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      padding: EdgeInsets.fromLTRB(20, topPad + 16, 20, _overlap + 24),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Selamat Datang',
                                  style: TextStyle(color: Colors.white70, fontSize: 13),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.notifications_sharp, color: Colors.white, size: 28),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: -_overlap - 20,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.people_alt_rounded,
                              iconColor: const Color(0xFF3B5BDB),
                              iconBg: const Color(0xFFDBE4FF),
                              value: cProv.customers.length.toString(),
                              label: 'Total Pelanggan',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.grid_view_rounded,
                              iconColor: const Color(0xFF16A34A),
                              iconBg: const Color(0xFFDCFCE7),
                              value: sProv.services.length.toString(),
                              label: 'Layanan Aktif',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.donut_large_rounded,
                              iconColor: const Color(0xFFEA580C),
                              iconBg: const Color(0xFFFFEDD5),
                              value: bProv.pendingCount.toString(),
                              label: 'Perlu Verifikasi',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: _overlap + 30)),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text(
                    'Aksi Cepat',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _QuickAction(
                              icon: Icons.person_add_alt_1_rounded,
                              label: 'Tambah\nPelanggan',
                              onTap: () => _goToTab(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickAction(
                              icon: Icons.note_add_rounded,
                              label: 'Buat Tagihan',
                              onTap: () => _goToTab(3), // ✅ sekarang membuka AdminBillPage
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickAction(
                              icon: Icons.tune_rounded,
                              label: 'Kelola Layanan',
                              onTap: () => _goToTab(1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickAction(
                              icon: Icons.verified_rounded,
                              label: 'Verifikasi',
                              onTap: () => _goToTab(3), // ✅ sekarang membuka AdminBillPage
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: _IncomeChart(bills: bProv.bills),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Perlu Verifikasi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)),
                      ),
                      GestureDetector(
                        onTap: () => _goToTab(3),
                        child: const Text(
                          'Lihat Semua',
                          style: TextStyle(fontSize: 13, color: Color(0xFFEA580C), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // ✅ FIX Bug #3: errorMessage ditampilkan jika gagal load
              if (bProv.errorMessage != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE4E6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFCA5A5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              bProv.errorMessage!,
                              style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (bProv.isLoading)
                const SliverToBoxAdapter(
                  child: Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())),
                )
              else if (pending.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/sudahdiproses.png',
                          height: 180,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 80,
                            color: Color(0xFFCCCCCC),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Semua Pembayaran\nSudah Diproses',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A), height: 1.3),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Tidak ada pembayaran yang perlu diverifikasi saat ini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Color(0xFF888888), height: 1.6),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _PendingCard(bill: pending[i]),
                      childCount: pending.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Widgets pendukung (tidak berubah secara fungsional)
// ─────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor, iconBg;
  final String value, label;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8ECF4), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A))),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Color(0xFF888888), height: 1.3),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE8ECF4), width: 1.2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: const Color(0xFFDBE4FF), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: const Color(0xFF3B5BDB), size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A), height: 1.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  final BillModel bill;
  const _PendingCard({required this.bill});

  String _rupiah(double v) {
    if (v <= 0) return 'Rp 0';
    final s = v.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  @override
  Widget build(BuildContext context) {
    // ✅ FIX Bug #2: bill.customer, bill.monthName, bill.totalPrice
    // sekarang valid karena BillModel sudah punya getter tersebut
    final name = bill.customer?.name ?? 'Pelanggan #${bill.customerId}';
    final initials = name.trim().split(' ').take(2).map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF0F0F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFDBE4FF),
            child: Text(initials, style: const TextStyle(color: Color(0xFF3B5BDB), fontWeight: FontWeight.w700, fontSize: 14)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${bill.monthName} ${bill.year}', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_rupiah(bill.totalPrice), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: const Color(0xFFFFEDD5), borderRadius: BorderRadius.circular(10)),
                child: const Text('Menunggu', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFEA580C))),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IncomeChart extends StatelessWidget {
  final List<BillModel> bills;

  const _IncomeChart({required this.bills});

  @override
  Widget build(BuildContext context) {
    final Map<String, double> monthlyIncome = {};

    for (final bill in bills) {
      // ✅ FIX Bug #2: bill.status sekarang valid karena BillModel punya getter status
      if (bill.status == 'VERIFIED') {
        final key = '${bill.monthName.substring(0, 3)} ${bill.year}';
        monthlyIncome[key] = (monthlyIncome[key] ?? 0) + bill.totalPrice;
      }
    }

    final maxIncome = monthlyIncome.values.isEmpty ? 1.0 : monthlyIncome.values.reduce((a, b) => a > b ? a : b);
    const maxBarHeight = 150.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Grafik Penghasilan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: monthlyIncome.isEmpty
                ? const Center(child: Text('Belum ada data pembayaran'))
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: monthlyIncome.entries.map((entry) {
                        final height = (entry.value / maxIncome) * maxBarHeight;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                _rupiah(entry.value),
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 40,
                                height: height,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3B5BDB),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                entry.key,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  String _rupiah(double v) {
    if (v <= 0) return 'Rp 0';
    final s = v.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }
}