// lib/views/dashboard_customer.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/dashboard_provider.dart';
import '../models/bill_model.dart';
import '../services/url.dart';
import '../views/notification_view.dart';
import '../views/payment_view.dart';
import '../views/profile_view.dart';
import '../widgets/bottom_nav.dart';

class DashboardCustomer extends StatefulWidget {
  const DashboardCustomer({super.key});
  @override
  State<DashboardCustomer> createState() => _DashboardCustomerState();
}

class _DashboardCustomerState extends State<DashboardCustomer> {
  int _currentIndex = 0;
  String _token = '';

  final List<Widget> _pages = const [
    _CustomerHome(),
    PaymentView(),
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
    if (mounted && _token.isNotEmpty) {
      await context.read<DashboardProvider>().loadAllCustomerData(_token);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        role: 'CUSTOMER',
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class _CustomerHome extends StatefulWidget {
  const _CustomerHome();
  @override
  State<_CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<_CustomerHome> {
  String _name = '';
  String _token = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _name = prefs.getString('username') ?? 'Pelanggan';
        _token = prefs.getString('token') ?? '';
      });
    }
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

  void _goToPaymentTab() {
    final shell =
        context.findAncestorStateOfType<_DashboardCustomerState>();
    shell?.setState(() => shell._currentIndex = 1);
  }

  // ✅ NEW: Buka halaman notifikasi
  void _openNotifications(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationView()),
    );
  }

  void _viewProof(BuildContext ctx, String fileName) {
    if (fileName.isEmpty) return;
    const baseUrl = 'https://learn.smktelkom-mlg.sch.id/pdam';
    final url = fileName.startsWith('http')
        ? fileName
        : fileName.startsWith('/')
            ? '$baseUrl$fileName'
            : '$baseUrl/file/$fileName';
    showDialog(
      context: ctx,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              url,
              fit: BoxFit.contain,
              loadingBuilder: (_, child, prog) => prog == null
                  ? child
                  : const SizedBox(
                      height: 200,
                      child: Center(
                          child: CircularProgressIndicator(
                              color: Colors.white))),
              errorBuilder: (_, __, ___) => Container(
                height: 120,
                color: Colors.grey.shade800,
                child: const Center(
                    child: Icon(Icons.broken_image_outlined,
                        color: Colors.white54, size: 48)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => Navigator.pop(ctx),
            icon: const Icon(Icons.close, color: Colors.white, size: 18),
            label: const Text('Tutup',
                style: TextStyle(color: Colors.white)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Consumer<DashboardProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading && provider.myBills.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final bills = provider.myBills;
          final unpaidBills =
              bills.where((b) => b.status == 'UNPAID').toList();
          final verifiedBills =
              bills.where((b) => b.status == 'VERIFIED').toList();
          final pendingBills =
              bills.where((b) => b.status == 'PENDING').toList();

          // Jumlah tagihan yang perlu perhatian (UNPAID + PENDING) untuk badge
          final notifCount = unpaidBills.length + pendingBills.length;

          final totalTagihanUnpaid = unpaidBills.fold<double>(
            0,
            (sum, b) => sum + b.totalPrice,
          );

          final firstUnpaidBill =
              unpaidBills.isNotEmpty ? unpaidBills.first : null;

          final top5RecentBills = ([...bills]
                ..sort((a, b) {
                  if (a.year != b.year) return b.year.compareTo(a.year);
                  return b.month.compareTo(a.month);
                }))
              .take(5)
              .toList();

          return RefreshIndicator(
            onRefresh: () => provider.refreshData(_token),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: topPad + 140,
                        width: double.infinity,
                        padding:
                            EdgeInsets.fromLTRB(20, topPad + 16, 20, 0),
                        decoration: const BoxDecoration(
                            color: Color(0xFF2563EB)),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text('Halo, yang mulia',
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(_name,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            // ✅ ICON NOTIFIKASI DENGAN BADGE
                            GestureDetector(
                              onTap: () => _openNotifications(context),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: Colors.white
                                          .withOpacity(0.2),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.notifications_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                  // Badge merah jika ada tagihan perlu perhatian
                                  if (notifCount > 0)
                                    Positioned(
                                      top: -4,
                                      right: -4,
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFDC2626),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            notifCount > 9
                                                ? '9+'
                                                : '$notifCount',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight:
                                                  FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: -110,
                        child: _MainBillCard(
                          bill: firstUnpaidBill,
                          totalTagihan: totalTagihanUnpaid,
                          unpaidCount: unpaidBills.length,
                          rupiah: _rupiah,
                          onPayNow: _goToPaymentTab,
                        ),
                      ),
                    ],
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.receipt_long,
                          iconBg: const Color(0xFFFFEDD5),
                          iconColor: const Color(0xFFEA580C),
                          value: unpaidBills.length.toString(),
                          label: 'Belum Bayar',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.check_box_outlined,
                          iconBg: const Color(0xFFDCFCE7),
                          iconColor: const Color(0xFF16A34A),
                          value: verifiedBills.length.toString(),
                          label: 'Sudah Lunas',
                        ),
                      ),
                    ]),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                if (pendingBills.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child:
                          _PendingBanner(count: pendingBills.length),
                    ),
                  ),
                SliverToBoxAdapter(child: _ChartCard(bills: bills)),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tagihan Terbaru',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A))),
                        GestureDetector(
                          onTap: _goToPaymentTab,
                          child: const Text('Lihat Semua',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFEA580C),
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                ),
                if (provider.isLoading && top5RecentBills.isEmpty)
                  const SliverToBoxAdapter(
                    child: Center(
                        child: Padding(
                            padding: EdgeInsets.all(32),
                            child: CircularProgressIndicator())),
                  )
                else if (top5RecentBills.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('Belum ada tagihan',
                            style: TextStyle(
                                color: Color(0xFF888888),
                                fontSize: 15)),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) {
                          final bill = top5RecentBills[i];
                          return _BillItemCard(
                            bill: bill,
                            rupiah: _rupiah(bill.totalPrice),
                            onPayNow: bill.status == 'UNPAID'
                                ? _goToPaymentTab
                                : null,
                            onViewProof: bill.payments?.paymentProof
                                        .isNotEmpty ==
                                    true
                                ? () => _viewProof(context,
                                    bill.payments!.paymentProof)
                                : null,
                          );
                        },
                        childCount: top5RecentBills.length,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _PendingBanner
// ─────────────────────────────────────────────────────────────────────────────
class _PendingBanner extends StatelessWidget {
  final int count;
  const _PendingBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Row(children: [
        const Icon(Icons.hourglass_top_rounded,
            color: Color(0xFFEA580C), size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '$count tagihan menunggu verifikasi admin.',
            style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFEA580C),
                fontWeight: FontWeight.w500),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _MainBillCard
// ─────────────────────────────────────────────────────────────────────────────
class _MainBillCard extends StatelessWidget {
  final BillModel? bill;
  final double totalTagihan;
  final int unpaidCount;
  final String Function(double) rupiah;
  final VoidCallback onPayNow;

  const _MainBillCard({
    required this.bill,
    required this.totalTagihan,
    required this.unpaidCount,
    required this.rupiah,
    required this.onPayNow,
  });

  String get _statusLabel {
    switch (bill?.status) {
      case 'PENDING':
        return 'Menunggu Verifikasi';
      case 'UNPAID':
        return 'Belum Dibayar';
      default:
        return 'Lunas';
    }
  }

  Color get _statusColor {
    switch (bill?.status) {
      case 'PENDING':
        return const Color(0xFF2563EB);
      case 'UNPAID':
        return const Color(0xFFEA580C);
      default:
        return const Color(0xFF16A34A);
    }
  }

  Color get _statusBg {
    switch (bill?.status) {
      case 'PENDING':
        return const Color(0xFFDBEAFE);
      case 'UNPAID':
        return const Color(0xFFFFEDD5);
      default:
        return const Color(0xFFDCFCE7);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasBill = bill != null;
    final monthName = bill?.monthName ?? 'Bulan';
    final year = bill?.year ?? DateTime.now().year;
    final usage = bill?.usageValue.toStringAsFixed(0) ?? '0';
    final displayAmount = rupiah(totalTagihan);
    final subtitle = hasBill
        ? (unpaidCount > 1
            ? '$unpaidCount tagihan belum bayar · $monthName $year'
            : '$monthName $year  ${usage}m³')
        : 'Tidak ada tagihan';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tagihan Bulan Ini',
                    style: TextStyle(
                        color: Color(0xFF6B7280), fontSize: 13)),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: hasBill
                        ? _statusBg
                        : const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    hasBill ? _statusLabel : 'Lunas',
                    style: TextStyle(
                        color: hasBill
                            ? _statusColor
                            : const Color(0xFF16A34A),
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              hasBill ? displayAmount : 'Rp 0',
              style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827)),
            ),
            if (hasBill && unpaidCount > 1) ...[
              const SizedBox(height: 2),
              Text(
                'Total dari $unpaidCount tagihan',
                style: const TextStyle(
                    fontSize: 11, color: Color(0xFF9CA3AF)),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    subtitle,
                    style: const TextStyle(
                        color: Color(0xFF9CA3AF), fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (hasBill && bill!.status == 'UNPAID')
                  ElevatedButton(
                    onPressed: onPayNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 0),
                      minimumSize: const Size(0, 36),
                      elevation: 0,
                    ),
                    child: const Text('Bayar Sekarang',
                        style: TextStyle(
                            fontSize: 13, color: Colors.white)),
                  ),
                if (hasBill && bill!.status == 'PENDING')
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Sedang Diproses',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _StatCard
// ─────────────────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg, iconColor;
  final String value, label;

  const _StatCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF6B7280))),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827))),
              ]),
        ]),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// _ChartCard
// ─────────────────────────────────────────────────────────────────────────────
class _ChartCard extends StatelessWidget {
  final List<BillModel> bills;
  const _ChartCard({required this.bills});

  String _monthLabel(int month) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return m[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final last6 = List.generate(6, (i) {
      final d = DateTime(now.year, now.month - i, 1);
      return {
        'month': d.month,
        'year': d.year,
        'name': _monthLabel(d.month)
      };
    }).reversed.toList();

    final Map<String, double> totals = {};
    for (final b in bills) {
      final k = '${b.month}-${b.year}';
      totals[k] = (totals[k] ?? 0) + b.totalPrice;
    }
    final maxVal = totals.values.isEmpty
        ? 1.0
        : totals.values.reduce((a, b) => a > b ? a : b);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Tagihan Perbulan',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                Text('6 Bulan Terakhir',
                    style: TextStyle(
                        color: Color(0xFFEA580C), fontSize: 12)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: Stack(children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                      4,
                      (_) => const Divider(
                          color: Color(0xFFF3F4F6),
                          thickness: 1)),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: last6.map((md) {
                    final k = '${md['month']}-${md['year']}';
                    final val = totals[k] ?? 0;
                    final h = maxVal > 0
                        ? (val / maxVal).clamp(0.05, 1.0)
                        : 0.05;
                    final isCurrent = md['month'] == now.month &&
                        md['year'] == now.year;
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 38,
                          height: 90 * h,
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? const Color(0xFF2563EB)
                                : const Color(0xFFBFDBFE),
                            borderRadius:
                                const BorderRadius.vertical(
                                    top: Radius.circular(4)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(md['name'] as String,
                            style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280))),
                      ],
                    );
                  }).toList(),
                ),
              ]),
            ),
          ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _BillItemCard
// ─────────────────────────────────────────────────────────────────────────────
class _BillItemCard extends StatelessWidget {
  final BillModel bill;
  final String rupiah;
  final VoidCallback? onPayNow;
  final VoidCallback? onViewProof;

  const _BillItemCard({
    required this.bill,
    required this.rupiah,
    this.onPayNow,
    this.onViewProof,
  });

  Color get _statusColor {
    switch (bill.status) {
      case 'VERIFIED':
        return const Color(0xFF16A34A);
      case 'PENDING':
        return const Color(0xFF2563EB);
      default:
        return const Color(0xFFEA580C);
    }
  }

  Color get _statusBg {
    switch (bill.status) {
      case 'VERIFIED':
        return const Color(0xFFDCFCE7);
      case 'PENDING':
        return const Color(0xFFDBEAFE);
      default:
        return const Color(0xFFFFEDD5);
    }
  }

  String get _statusLabel {
    switch (bill.status) {
      case 'VERIFIED':
        return 'Lunas';
      case 'PENDING':
        return 'Menunggu Verifikasi';
      default:
        return 'Belum Dibayar';
    }
  }

  bool get _hasProof =>
      bill.payments != null && bill.payments!.paymentProof.isNotEmpty;

  IconData get _statusIcon {
    switch (bill.status) {
      case 'VERIFIED':
        return Icons.check_circle_rounded;
      case 'PENDING':
        return Icons.hourglass_top_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: _statusBg,
                        borderRadius: BorderRadius.circular(10)),
                    child:
                        Icon(_statusIcon, color: _statusColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${bill.monthName} ${bill.year}',
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF111827))),
                          const SizedBox(height: 3),
                          Text(
                              'Penggunaan: ${bill.usageValue.toStringAsFixed(0)} m³',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6B7280))),
                        ]),
                  ),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(rupiah,
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827))),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                              color: _statusBg,
                              borderRadius:
                                  BorderRadius.circular(20)),
                          child: Text(_statusLabel,
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: _statusColor)),
                        ),
                      ]),
                ],
              ),
            ),
            if (bill.status != 'VERIFIED') ...[
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              _ProofStrip(
                status: bill.status,
                hasProof: _hasProof,
                onPayNow: onPayNow,
                onViewProof: onViewProof,
              ),
            ],
            if (bill.status == 'VERIFIED' && _hasProof) ...[
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Row(children: [
                  const Icon(Icons.verified_rounded,
                      color: Color(0xFF16A34A), size: 14),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                        'Pembayaran telah diverifikasi admin.',
                        style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF16A34A))),
                  ),
                  if (onViewProof != null)
                    GestureDetector(
                      onTap: onViewProof,
                      child: const Text('Lihat Bukti',
                          style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF16A34A),
                              fontWeight: FontWeight.w700,
                              decoration:
                                  TextDecoration.underline)),
                    ),
                ]),
              ),
            ],
          ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _ProofStrip
// ─────────────────────────────────────────────────────────────────────────────
class _ProofStrip extends StatelessWidget {
  final String status;
  final bool hasProof;
  final VoidCallback? onPayNow;
  final VoidCallback? onViewProof;

  const _ProofStrip({
    required this.status,
    required this.hasProof,
    this.onPayNow,
    this.onViewProof,
  });

  @override
  Widget build(BuildContext context) {
    if (status == 'UNPAID' && !hasProof) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
                color: Color(0xFFEA580C), shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Belum ada bukti pembayaran dikirim.',
                style: TextStyle(
                    fontSize: 11, color: Color(0xFF6B7280))),
          ),
          if (onPayNow != null)
            GestureDetector(
              onTap: onPayNow,
              child: const Text('Bayar Sekarang',
                  style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline)),
            ),
        ]),
      );
    }

    if (status == 'PENDING' && hasProof) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: Color(0xFF2563EB)),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
                'Bukti dikirim · Menunggu verifikasi admin.',
                style: TextStyle(
                    fontSize: 11, color: Color(0xFF2563EB))),
          ),
          if (onViewProof != null)
            GestureDetector(
              onTap: onViewProof,
              child: const Text('Lihat Bukti',
                  style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline)),
            ),
        ]),
      );
    }

    if (status == 'PENDING' && !hasProof) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFFEA580C), size: 14),
          const SizedBox(width: 6),
          const Expanded(
            child: Text('Menunggu verifikasi admin.',
                style: TextStyle(
                    fontSize: 11, color: Color(0xFFEA580C))),
          ),
        ]),
      );
    }

    return const SizedBox.shrink();
  }
}