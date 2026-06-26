import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/bill_provider.dart';
import '../controllers/customer_provider.dart';
import '../models/bill_model.dart';
import '../models/customer_model.dart';

class AdminBillPage extends StatefulWidget {
  const AdminBillPage({super.key});

  @override
  State<AdminBillPage> createState() => _AdminBillPageState();
}

class _AdminBillPageState extends State<AdminBillPage>
    with SingleTickerProviderStateMixin {
  String _token = '';
  late final TabController _tabController;

  // ── Search & Filter state
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  int? _filterMonth;
  int? _filterYear;

  static const _blue = Color(0xFF2563EB);
  static const _bg = Color(0xFFF2F5FB);

  static const _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadToken();
    _searchCtrl.addListener(() {
      setState(() => _searchQuery = _searchCtrl.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _token = prefs.getString('token') ?? '');
    }
  }

  Future<void> _refresh() async {
    if (_token.isNotEmpty) {
      await context.read<BillProvider>().loadBills(_token);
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

  // ─────────────────────────────────────────────────────────────
  // Filter + Search logic
  // ─────────────────────────────────────────────────────────────
  List<BillModel> _filtered(List<BillModel> bills, String tabStatus) {
    // 1. Sort
    final sorted = [...bills]
      ..sort((a, b) {
        if (a.year != b.year) return b.year.compareTo(a.year);
        return b.month.compareTo(a.month);
      });

    // 2. Tab filter
    final byTab = tabStatus == 'Semua'
        ? sorted
        : sorted.where((b) => b.status == tabStatus).toList();

    // 3. Month filter
    final byMonth = _filterMonth == null
        ? byTab
        : byTab.where((b) => b.month == _filterMonth).toList();

    // 4. Year filter
    final byYear = _filterYear == null
        ? byMonth
        : byMonth.where((b) => b.year == _filterYear).toList();

    // 5. Search query
    if (_searchQuery.isEmpty) return byYear;
    return byYear.where((b) {
      final name = (b.customer?.name ?? '').toLowerCase();
      final nomor = (b.customer?.nomorPelanggan ?? '').toLowerCase();
      final monthName = b.monthName.toLowerCase();
      final year = b.year.toString();
      return name.contains(_searchQuery) ||
          nomor.contains(_searchQuery) ||
          monthName.contains(_searchQuery) ||
          year.contains(_searchQuery);
    }).toList();
  }

  bool get _hasActiveFilter =>
      _filterMonth != null || _filterYear != null || _searchQuery.isNotEmpty;

  void _clearAllFilters() {
    setState(() {
      _searchCtrl.clear();
      _searchQuery = '';
      _filterMonth = null;
      _filterYear = null;
    });
  }

  // ─────────────────────────────────────────────────────────────
  // Filter bottom sheet
  // ─────────────────────────────────────────────────────────────
  Future<void> _showFilterSheet(List<BillModel> allBills) async {
    // Collect unique years from bills
    final years = allBills.map((b) => b.year).toSet().toList()..sort((a, b) => b.compareTo(a));

    int? tempMonth = _filterMonth;
    int? tempYear = _filterYear;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 20),
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDDDDD),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF3FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.filter_list_rounded, color: _blue, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Filter Tagihan',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          Text('Pilih bulan dan tahun',
                              style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
                        ],
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempMonth = null;
                            tempYear = null;
                          });
                        },
                        child: const Text('Reset',
                            style: TextStyle(color: _blue, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Filter Bulan
                  const Text('Bulan',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF444444))),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(12, (i) {
                      final m = i + 1;
                      final selected = tempMonth == m;
                      return GestureDetector(
                        onTap: () => setSheetState(
                            () => tempMonth = selected ? null : m),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected ? _blue : const Color(0xFFF4F6FF),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected ? _blue : const Color(0xFFE0E6FF),
                            ),
                          ),
                          child: Text(
                            _months[i],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : const Color(0xFF4A5568),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  // Filter Tahun
                  const Text('Tahun',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF444444))),
                  const SizedBox(height: 10),
                  years.isEmpty
                      ? const Text('Tidak ada data',
                          style: TextStyle(color: Color(0xFF888888), fontSize: 13))
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: years.map((y) {
                            final selected = tempYear == y;
                            return GestureDetector(
                              onTap: () => setSheetState(
                                  () => tempYear = selected ? null : y),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 8),
                                decoration: BoxDecoration(
                                  color: selected ? _blue : const Color(0xFFF4F6FF),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: selected ? _blue : const Color(0xFFE0E6FF),
                                  ),
                                ),
                                child: Text(
                                  '$y',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected ? Colors.white : const Color(0xFF4A5568),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                  const SizedBox(height: 24),

                  // Apply button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _filterMonth = tempMonth;
                          _filterYear = tempYear;
                        });
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Terapkan Filter',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Add bill, verify, reject, delete, proof (tidak berubah)
  // ─────────────────────────────────────────────────────────────
  Future<void> _showAddBillSheet() async {
    final customerProv = context.read<CustomerProvider>();
    if (customerProv.customers.isEmpty) {
      await customerProv.loadCustomers(_token);
    }
    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddBillSheet(
        token: _token,
        customers: customerProv.customers,
        onSaved: () async {
          await context.read<BillProvider>().loadBills(_token);
          if (mounted) _showSnack('Tagihan berhasil dibuat');
        },
      ),
    );
  }

  Future<void> _verifyPayment(int paymentId) async {
    final confirmed = await _showConfirmDialog(
      title: 'Verifikasi Pembayaran',
      message: 'Konfirmasi bahwa pembayaran ini valid?',
      confirmLabel: 'Verifikasi',
      confirmColor: const Color(0xFF16A34A),
    );
    if (!confirmed || !mounted) return;

    final ok = await context.read<BillProvider>().acceptPayment(_token, paymentId);
    if (mounted) {
      _showSnack(ok == true ? 'Pembayaran berhasil diverifikasi' : 'Gagal verifikasi',
          isError: ok != true);
    }
  }

  Future<void> _rejectPayment(int paymentId) async {
    final confirmed = await _showConfirmDialog(
      title: 'Tolak Pembayaran',
      message: 'Yakin ingin menolak pembayaran ini?',
      confirmLabel: 'Tolak',
      confirmColor: const Color(0xFFDC2626),
    );
    if (!confirmed || !mounted) return;

    final ok = await context.read<BillProvider>().rejectPayment(_token, paymentId);
    if (mounted) {
      _showSnack(ok == true ? 'Pembayaran ditolak' : 'Gagal menolak', isError: ok != true);
    }
  }

  Future<void> _deleteBill(int billId) async {
    final confirmed = await _showConfirmDialog(
      title: 'Hapus Tagihan',
      message: 'Data tagihan akan dihapus permanen. Lanjutkan?',
      confirmLabel: 'Hapus',
      confirmColor: const Color(0xFFDC2626),
    );
    if (!confirmed || !mounted) return;

    final result = await context.read<BillProvider>().deleteBill(_token, billId);
    if (mounted) {
      final success = result['success'] == true;
      _showSnack(success ? 'Tagihan dihapus' : (result['message'] ?? 'Gagal hapus'),
          isError: !success);
    }
  }

  void _viewProof(String proofFileName) {
    if (proofFileName.isEmpty) return;

    const baseUrl = 'https://learn.smktelkom-mlg.sch.id/pdam';
    final url = proofFileName.startsWith('http')
        ? proofFileName
        : proofFileName.startsWith('/')
            ? '$baseUrl$proofFileName'
            : '$baseUrl/payment-proof/$proofFileName';

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, progress) {
                  if (progress == null) return child;
                  return const SizedBox(
                      height: 200,
                      child: Center(
                          child: CircularProgressIndicator(color: Colors.white)));
                },
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: Colors.grey.shade800,
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
                        SizedBox(height: 8),
                        Text('Gagal memuat gambar',
                            style: TextStyle(color: Colors.white54)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Colors.white, size: 18),
              label: const Text('Tutup', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF888888))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(confirmLabel, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  // ─────────────────────────────────────────────────────────────
  // Search Bar widget
  // ─────────────────────────────────────────────────────────────
  Widget _buildSearchBar(List<BillModel> allBills) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          // Search field
          Expanded(
            child: SizedBox(
              height: 42,
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Cari nama, nomor, atau periode...',
                  hintStyle:
                      const TextStyle(color: Color(0xFFBBBBBB), fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: Color(0xFF888888), size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? GestureDetector(
                          onTap: () => _searchCtrl.clear(),
                          child: const Icon(Icons.close_rounded,
                              color: Color(0xFF888888), size: 18),
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  filled: true,
                  fillColor: const Color(0xFFF4F6FF),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE8ECFF)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: _blue, width: 1.5),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Filter button
          GestureDetector(
            onTap: () => _showFilterSheet(allBills),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (_filterMonth != null || _filterYear != null)
                    ? _blue
                    : const Color(0xFFF4F6FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (_filterMonth != null || _filterYear != null)
                      ? _blue
                      : const Color(0xFFE8ECFF),
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 20,
                    color: (_filterMonth != null || _filterYear != null)
                        ? Colors.white
                        : const Color(0xFF555555),
                  ),
                  // Badge dot jika ada filter aktif
                  if (_filterMonth != null || _filterYear != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFBBF24),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Active Filter Chips
  // ─────────────────────────────────────────────────────────────
  Widget _buildActiveFilterChips() {
    if (!_hasActiveFilter) return const SizedBox.shrink();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Row(
        children: [
          // Chips kiri (scroll jika banyak)
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (_searchQuery.isNotEmpty)
                    _FilterChip(
                      label: '"$_searchQuery"',
                      icon: Icons.search_rounded,
                      color: const Color(0xFF6366F1),
                      onRemove: () => _searchCtrl.clear(),
                    ),
                  if (_filterMonth != null)
                    _FilterChip(
                      label: _months[_filterMonth! - 1],
                      icon: Icons.calendar_month_rounded,
                      color: const Color(0xFF0EA5E9),
                      onRemove: () => setState(() => _filterMonth = null),
                    ),
                  if (_filterYear != null)
                    _FilterChip(
                      label: '$_filterYear',
                      icon: Icons.event_rounded,
                      color: const Color(0xFF10B981),
                      onRemove: () => setState(() => _filterYear = null),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Hapus semua
          GestureDetector(
            onTap: _clearAllFilters,
            child: const Text(
              'Hapus semua',
              style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BillProvider>(
      builder: (_, prov, __) {
        final bills = prov.bills;
        final pendingCount = bills.where((b) => b.status == 'PENDING').length;
        final unpaidCount = bills.where((b) => b.status == 'UNPAID').length;
        final verifiedCount = bills.where((b) => b.status == 'VERIFIED').length;

        return Scaffold(
          backgroundColor: _bg,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddBillSheet,
            backgroundColor: _blue,
            foregroundColor: Colors.white,
            elevation: 3,
            icon: const Icon(Icons.add_rounded, size: 22),
            label: const Text(
              'Tambah Tagihan',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          body: NestedScrollView(
            headerSliverBuilder: (ctx, _) => [
              // ── Sliver 1: Title bar + TabBar (selalu pinned di atas)
              SliverAppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                pinned: true,
                automaticallyImplyLeading: false,
                titleSpacing: 0,
                title: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      const Text(
                        'Tagihan',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A1A)),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _refresh,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F4FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: prov.isLoading
                              ? const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: _blue),
                                )
                              : const Icon(Icons.refresh_rounded,
                                  color: _blue, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(48),
                  child: Container(
                    color: Colors.white,
                    child: TabBar(
                      controller: _tabController,
                      labelColor: _blue,
                      unselectedLabelColor: const Color(0xFF888888),
                      labelStyle: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
                      unselectedLabelStyle:
                          const TextStyle(fontSize: 12),
                      indicatorColor: _blue,
                      indicatorWeight: 2.5,
                      tabs: [
                        Tab(text: 'Semua (${bills.length})'),
                        Tab(text: 'Pending ($pendingCount)'),
                        Tab(text: 'Belum ($unpaidCount)'),
                        Tab(text: 'Lunas ($verifiedCount)'),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Sliver 2: Search bar + filter chips (scroll ikut konten)
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildSearchBar(bills),
                      _buildActiveFilterChips(),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ],
            body: prov.isLoading && bills.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: _blue))
                : prov.errorMessage != null
                    ? _ErrorView(
                        message: prov.errorMessage!, onRetry: _refresh)
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _BillListAdmin(
                            bills: _filtered(bills, 'Semua'),
                            rupiah: _rupiah,
                            onRefresh: _refresh,
                            onVerify: _verifyPayment,
                            onReject: _rejectPayment,
                            onDelete: _deleteBill,
                            onViewProof: _viewProof,
                            emptyLabel: _hasActiveFilter
                                ? 'Tidak ada tagihan yang cocok'
                                : 'Belum ada tagihan',
                          ),
                          _BillListAdmin(
                            bills: _filtered(bills, 'PENDING'),
                            rupiah: _rupiah,
                            onRefresh: _refresh,
                            onVerify: _verifyPayment,
                            onReject: _rejectPayment,
                            onDelete: _deleteBill,
                            onViewProof: _viewProof,
                            emptyLabel: _hasActiveFilter
                                ? 'Tidak ada tagihan pending yang cocok'
                                : 'Tidak ada tagihan pending',
                          ),
                          _BillListAdmin(
                            bills: _filtered(bills, 'UNPAID'),
                            rupiah: _rupiah,
                            onRefresh: _refresh,
                            onVerify: _verifyPayment,
                            onReject: _rejectPayment,
                            onDelete: _deleteBill,
                            onViewProof: _viewProof,
                            emptyLabel: _hasActiveFilter
                                ? 'Tidak ada tagihan belum bayar yang cocok'
                                : 'Tidak ada tagihan belum bayar',
                          ),
                          _BillListAdmin(
                            bills: _filtered(bills, 'VERIFIED'),
                            rupiah: _rupiah,
                            onRefresh: _refresh,
                            onVerify: _verifyPayment,
                            onReject: _rejectPayment,
                            onDelete: _deleteBill,
                            onViewProof: _viewProof,
                            emptyLabel: _hasActiveFilter
                                ? 'Tidak ada tagihan lunas yang cocok'
                                : 'Belum ada tagihan lunas',
                          ),
                        ],
                      ),
          ),
        );
      },
    );
  }
}

extension on Object {
  toLowerCase() {}
}

// ─────────────────────────────────────────────────────────────
// ✅ Filter chip widget
// ─────────────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onRemove;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close_rounded, size: 13, color: color),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Error view
// ─────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 60, color: Color(0xFFCCCCCC)),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF888888), fontSize: 14)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Daftar tagihan admin
// ─────────────────────────────────────────────────────────────
class _BillListAdmin extends StatelessWidget {
  final List<BillModel> bills;
  final String Function(double) rupiah;
  final Future<void> Function() onRefresh;
  final Future<void> Function(int) onVerify;
  final Future<void> Function(int) onReject;
  final Future<void> Function(int) onDelete;
  final void Function(String) onViewProof;
  final String emptyLabel;

  const _BillListAdmin({
    required this.bills,
    required this.rupiah,
    required this.onRefresh,
    required this.onVerify,
    required this.onReject,
    required this.onDelete,
    required this.onViewProof,
    required this.emptyLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (bills.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined,
                size: 60, color: Color(0xFFCCCCCC)),
            const SizedBox(height: 12),
            Text(emptyLabel,
                style:
                    const TextStyle(color: Color(0xFF888888), fontSize: 15)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF2563EB),
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
        itemCount: bills.length,
        itemBuilder: (_, i) {
          final b = bills[i];
          return _AdminBillCard(
            key: ValueKey('${b.id}-${b.status}'),
            bill: b,
            rupiah: rupiah(b.totalPrice),
            onVerify: b.paymentId != null ? () => onVerify(b.paymentId!) : null,
            onReject: b.paymentId != null ? () => onReject(b.paymentId!) : null,
            onDelete: () => onDelete(b.id),
            onViewProof: b.payments?.paymentProof.isNotEmpty == true
                ? () => onViewProof(b.payments!.paymentProof)
                : null,
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Kartu tagihan individual (admin view) — tidak ada perubahan
// ─────────────────────────────────────────────────────────────
class _AdminBillCard extends StatelessWidget {
  final BillModel bill;
  final String rupiah;
  final VoidCallback? onVerify;
  final VoidCallback? onReject;
  final VoidCallback onDelete;
  final VoidCallback? onViewProof;

  const _AdminBillCard({
    super.key,
    required this.bill,
    required this.rupiah,
    this.onVerify,
    this.onReject,
    required this.onDelete,
    this.onViewProof,
  });

  Color get _statusColor {
    switch (bill.status) {
      case 'VERIFIED': return const Color(0xFF16A34A);
      case 'PENDING':  return const Color(0xFFEA580C);
      case 'REJECTED': return const Color(0xFFDC2626);
      default:         return const Color(0xFFDC2626);
    }
  }

  Color get _statusBg {
    switch (bill.status) {
      case 'VERIFIED': return const Color(0xFFDCFCE7);
      case 'PENDING':  return const Color(0xFFFFEDD5);
      case 'REJECTED': return const Color(0xFFFFE4E6);
      default:         return const Color(0xFFFFE4E6);
    }
  }

  String get _statusLabel {
    switch (bill.status) {
      case 'VERIFIED': return 'Lunas';
      case 'PENDING':  return 'Menunggu';
      case 'REJECTED': return 'Ditolak';
      default:         return 'Belum Bayar';
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = bill.customer?.name ?? 'Pelanggan #${bill.customerId}';
    final initials = name
        .trim()
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0F0F0), width: 1),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFFDBE4FF),
                  child: Text(initials,
                      style: const TextStyle(
                          color: Color(0xFF3B5BDB),
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A1A)),
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text('${bill.monthName} ${bill.year}',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF888888))),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(rupiah,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A))),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                          color: _statusBg,
                          borderRadius: BorderRadius.circular(10)),
                      child: Text(_statusLabel,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _statusColor)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (bill.status == 'PENDING' &&
              onVerify != null &&
              onReject != null) ...[
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.close_rounded, size: 15),
                          label: const Text('Tolak',
                              style: TextStyle(fontSize: 12)),
                          onPressed: onReject,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFDC2626),
                            side: const BorderSide(
                                color: Color(0xFFDC2626)),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding:
                                const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.check_rounded, size: 15),
                          label: const Text('Verifikasi',
                              style: TextStyle(fontSize: 12)),
                          onPressed: onVerify,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding:
                                const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (onViewProof != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.image_search_rounded,
                            size: 15),
                        label: const Text('Lihat Bukti Pembayaran',
                            style: TextStyle(fontSize: 12)),
                        onPressed: onViewProof,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFEA580C),
                          side: const BorderSide(
                              color: Color(0xFFEA580C)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          if (bill.status == 'VERIFIED' && onViewProof != null) ...[
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.receipt_rounded, size: 15),
                  label: const Text('Lihat Bukti Pembayaran',
                      style: TextStyle(fontSize: 12)),
                  onPressed: onViewProof,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF16A34A),
                    side: const BorderSide(color: Color(0xFF16A34A)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding:
                        const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ),
          ],

          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.delete_outline_rounded,
                  size: 14, color: Color(0xFF888888)),
              label: const Text('Hapus',
                  style:
                      TextStyle(fontSize: 12, color: Color(0xFF888888))),
              onPressed: onDelete,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Bottom Sheet: Form Tambah Tagihan Baru — tidak ada perubahan
// ─────────────────────────────────────────────────────────────
class _AddBillSheet extends StatefulWidget {
  final String token;
  final List<CustomerModel> customers;
  final VoidCallback onSaved;

  const _AddBillSheet({
    required this.token,
    required this.customers,
    required this.onSaved,
  });

  @override
  State<_AddBillSheet> createState() => _AddBillSheetState();
}

class _AddBillSheetState extends State<_AddBillSheet> {
  static const _blue = Color(0xFF2563EB);

  final _formKey = GlobalKey<FormState>();
  final _nomorMeterCtrl = TextEditingController();
  final _usageCtrl = TextEditingController();

  CustomerModel? _selectedCustomer;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  bool _isLoading = false;

  static const _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  List<int> get _years {
    final now = DateTime.now().year;
    return List.generate(5, (i) => now - 2 + i);
  }

  @override
  void dispose() {
    _nomorMeterCtrl.dispose();
    _usageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null) {
      _showError('Pilih pelanggan terlebih dahulu');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await context.read<BillProvider>().createBill(
        token: widget.token,
        customerId: _selectedCustomer!.id,
        month: _selectedMonth,
        year: _selectedYear,
        measurementNumber: _nomorMeterCtrl.text.trim(),
        usageValue: double.parse(_usageCtrl.text.trim()),
      );

      if (!mounted) return;
      if (result['success'] == true) {
        Navigator.pop(context);
        widget.onSaved();
      } else {
        _showError(result['message'] ?? 'Gagal membuat tagihan');
      }
    } catch (e) {
      if (mounted) _showError('Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: const Color(0xFFDC2626),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFDDDDDD),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF3FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long_rounded,
                      color: _blue, size: 20),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Buat Tagihan Baru',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    Text('Isi data tagihan pelanggan',
                        style: TextStyle(
                            fontSize: 12, color: Color(0xFF888888))),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded,
                      color: Color(0xFF888888)),
                ),
              ],
            ),
          ),
          const Divider(height: 24, indent: 20, endIndent: 20),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Pelanggan'),
                    const SizedBox(height: 6),
                    widget.customers.isEmpty
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F8F8),
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: const Color(0xFFE0E0E0)),
                            ),
                            child: const Row(
                              children: [
                                SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: _blue)),
                                SizedBox(width: 10),
                                Text('Memuat daftar pelanggan…',
                                    style: TextStyle(
                                        color: Color(0xFF888888),
                                        fontSize: 13)),
                              ],
                            ),
                          )
                        : DropdownButtonFormField<CustomerModel>(
                            value: _selectedCustomer,
                            hint: const Text('Pilih pelanggan',
                                style: TextStyle(
                                    color: Color(0xFFAAAAAA), fontSize: 14)),
                            decoration: _inputDeco(),
                            isExpanded: true,
                            items: widget.customers.map((c) {
                              return DropdownMenuItem<CustomerModel>(
                                value: c,
                                child: Text(
                                  '${c.name} • ${c.nomorPelanggan}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                            onChanged: (v) =>
                                setState(() => _selectedCustomer = v),
                            validator: (_) => _selectedCustomer == null
                                ? 'Pilih pelanggan'
                                : null,
                          ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('Bulan'),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<int>(
                                value: _selectedMonth,
                                decoration: _inputDeco(),
                                items: List.generate(12, (i) => i + 1)
                                    .map((m) {
                                  return DropdownMenuItem(
                                    value: m,
                                    child: Text(_months[m - 1],
                                        style: const TextStyle(fontSize: 13)),
                                  );
                                }).toList(),
                                onChanged: (v) {
                                  if (v != null)
                                    setState(() => _selectedMonth = v);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('Tahun'),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<int>(
                                value: _selectedYear,
                                decoration: _inputDeco(),
                                items: _years.map((y) {
                                  return DropdownMenuItem(
                                    value: y,
                                    child: Text('$y',
                                        style:
                                            const TextStyle(fontSize: 13)),
                                  );
                                }).toList(),
                                onChanged: (v) {
                                  if (v != null)
                                    setState(() => _selectedYear = v);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _label('Nomor Meteran'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nomorMeterCtrl,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontSize: 14),
                      decoration: _inputDeco(hint: 'cth. MTR-00123'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Nomor meteran wajib diisi'
                              : null,
                    ),
                    const SizedBox(height: 14),
                    _label('Pemakaian (m³)'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _usageCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'))
                      ],
                      textInputAction: TextInputAction.done,
                      style: const TextStyle(fontSize: 14),
                      decoration:
                          _inputDeco(hint: 'cth. 12.5', suffix: 'm³'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty)
                          return 'Pemakaian wajib diisi';
                        final val = double.tryParse(v.trim());
                        if (val == null || val <= 0)
                          return 'Masukkan angka yang valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4FF),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: const Color(0xFFDBE4FF)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              color: _blue, size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Harga tagihan dihitung otomatis berdasarkan tarif layanan pelanggan.',
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF3B5BDB)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _blue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              const Color(0xFFB3C6F0),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation(
                                      Colors.white),
                                ),
                              )
                            : const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.save_rounded, size: 18),
                                  SizedBox(width: 8),
                                  Text('Buat Tagihan',
                                      style: TextStyle(
                                          fontSize: 15,
                                          fontWeight:
                                              FontWeight.w700)),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF444444)),
      );

  InputDecoration _inputDeco({String? hint, String? suffix}) =>
      InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(color: Color(0xFFBBBBBB), fontSize: 13),
        suffixText: suffix,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        filled: true,
        fillColor: const Color(0xFFF8F9FF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _blue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDC2626)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Color(0xFFDC2626), width: 1.5),
        ),
      );
}