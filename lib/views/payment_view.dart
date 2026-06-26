// lib/views/payment_view.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/dashboard_provider.dart';
import '../models/bill_model.dart';
import '../services/url.dart';
import '../widgets/alert.dart';

class PaymentView extends StatefulWidget {
  const PaymentView({super.key});
  @override
  State<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView>
    with SingleTickerProviderStateMixin {
  String _token = '';
  late final TabController _tabController;
  final _picker = ImagePicker();
  final Map<int, File> _selectedImages = {};
  int? _expandedBillId;
  int? _uploadingBillId;

  static const _blue = Color(0xFF2563EB);
  static const _bg = Color(0xFFF2F5FB);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _init();
  }

  @override
  void dispose() {
    _selectedImages.clear();
    _tabController.dispose();
    super.dispose();
  }

  // ✅ FIX Bug #4: _init() hanya menyimpan token.
  // loadAllCustomerData() TIDAK dipanggil lagi di sini karena sudah
  // dipanggil oleh DashboardCustomer._init() sebelum halaman ini dirender.
  // Memanggil ulang menyebabkan: double request API + race condition + flicker.
  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _token = prefs.getString('token') ?? '';
      });
    }
  }

  // _refresh tetap ada untuk pull-to-refresh manual oleh user
  Future<void> _refresh() async {
    if (_token.isNotEmpty) {
      await context.read<DashboardProvider>().loadAllCustomerData(_token);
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

  List<BillModel> _filtered(List<BillModel> bills, String tabStatus) {
    final sorted = [...bills]
      ..sort((a, b) {
        if (a.year != b.year) return b.year.compareTo(a.year);
        return b.month.compareTo(a.month);
      });
    if (tabStatus == 'Semua') return sorted;
    return sorted.where((b) => b.status == tabStatus).toList();
  }

  Future<void> _pickImage(int billId) async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        final file = File(picked.path);
        
        // Validasi file type
        final ext = picked.path.split('.').last.toLowerCase();
        const allowedExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp'];
        
        if (!allowedExtensions.contains(ext)) {
          AlertMessage().showAlert(
            context, 
            'Format file tidak didukung. Gunakan: JPG, JPEG, PNG, GIF, BMP',
            isError: true
          );
          return;
        }
        
        setState(() {
          _selectedImages[billId] = file;
        });
        debugPrint('✅ Image selected for bill $billId: ${picked.path}');
        AlertMessage().showAlert(context, 'Foto berhasil dipilih');
      }
    } catch (e) {
      debugPrint('❌ Error picking image: $e');
      AlertMessage()
          .showAlert(context, 'Gagal memilih foto', isError: true);
    }
  }

  // ✅ FIX: _submitPayment kembali delegasi ke DashboardProvider.submitPayment()
  // yang sudah diperbaiki untuk kirim multipart/form-data dengan benar.
  // Guard token dan file cek dilakukan di sini sebelum memanggil provider.
  Future<void> _submitPayment(BillModel bill) async {
    if (_token.isEmpty) {
      AlertMessage().showAlert(
          context, 'Sesi tidak valid, coba login ulang',
          isError: true);
      return;
    }

    final img = _selectedImages[bill.id];
    if (img == null) {
      AlertMessage().showAlert(
          context, 'Pilih foto bukti pembayaran terlebih dahulu',
          isError: true);
      return;
    }

    if (!await img.exists()) {
      AlertMessage().showAlert(
          context, 'File foto tidak ditemukan, silakan pilih ulang',
          isError: true);
      setState(() => _selectedImages.remove(bill.id));
      return;
    }

    // Validasi file extension sebelum upload
    final ext = img.path.split('.').last.toLowerCase();
    const allowedExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp'];
    if (!allowedExtensions.contains(ext)) {
      AlertMessage().showAlert(
          context, 'Format file tidak didukung. Gunakan: JPG, JPEG, PNG, GIF, BMP',
          isError: true);
      setState(() => _selectedImages.remove(bill.id));
      return;
    }

    setState(() => _uploadingBillId = bill.id);

    try {
      final isSuccess = await context
          .read<DashboardProvider>()
          .submitPayment(_token, bill.id, img);

      if (!mounted) return;

      setState(() {
        _uploadingBillId = null;
        if (isSuccess) {
          _selectedImages.remove(bill.id);
          _expandedBillId = null;
        }
      });

      AlertMessage().showAlert(
        context,
        isSuccess
            ? 'Bukti berhasil dikirim! Menunggu verifikasi admin.'
            : 'Gagal mengirim bukti pembayaran. Coba lagi.',
        isError: !isSuccess,
      );

      if (isSuccess) await _refresh();
    } catch (e) {
      debugPrint('❌ Error submitting payment: $e');
      if (mounted) {
        setState(() => _uploadingBillId = null);
        AlertMessage().showAlert(
          context, 'Terjadi kesalahan: ${e.toString()}',
          isError: true,
        );
      }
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
                      child: CircularProgressIndicator(
                          color: Colors.white),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: Colors.grey.shade800,
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.broken_image_outlined,
                            color: Colors.white54, size: 48),
                        SizedBox(height: 8),
                        Text('Gagal memuat gambar',
                            style:
                                TextStyle(color: Colors.white54)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon:
                  const Icon(Icons.close, color: Colors.white, size: 18),
              label: const Text('Tutup',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (_, provider, __) {
        final bills = provider.myBills;
        final unpaid = bills.where((b) => b.status == 'UNPAID').length;
        final pending = bills.where((b) => b.status == 'PENDING').length;
        final verified = bills.where((b) => b.status == 'VERIFIED').length;
        final totalTagihan = bills
            .where((b) => b.status == 'UNPAID')
            .fold<double>(0, (s, b) => s + b.totalPrice);

        return Scaffold(
          backgroundColor: _bg,
          body: NestedScrollView(
            headerSliverBuilder: (ctx, _) => [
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
                          color: Color(0xFF1A1A1A),
                        ),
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
                          child: provider.isLoading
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
                  preferredSize: const Size.fromHeight(148),
                  child: Column(
                    children: [
                      Container(
                        color: Colors.white,
                        padding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Row(
                          children: [
                            _SummaryTile(
                              icon: Icons.receipt_long_rounded,
                              label: 'Belum Bayar',
                              count: unpaid,
                              sub: unpaid > 0
                                  ? _rupiah(totalTagihan)
                                  : '',
                              color: const Color(0xFFDC2626),
                              bg: const Color(0xFFFFE4E6),
                            ),
                            const SizedBox(width: 8),
                            _SummaryTile(
                              icon: Icons.hourglass_top_rounded,
                              label: 'Menunggu',
                              count: pending,
                              color: const Color(0xFFEA580C),
                              bg: const Color(0xFFFFEDD5),
                            ),
                            const SizedBox(width: 8),
                            _SummaryTile(
                              icon: Icons.check_circle_rounded,
                              label: 'Lunas',
                              count: verified,
                              sub: bills.isEmpty
                                  ? ''
                                  : '${(verified / bills.length * 100).toStringAsFixed(0)}%',
                              color: const Color(0xFF16A34A),
                              bg: const Color(0xFFDCFCE7),
                            ),
                            const SizedBox(width: 8),
                            _SummaryTile(
                              icon: Icons.folder_outlined,
                              label: 'Total',
                              count: bills.length,
                              color: _blue,
                              bg: const Color(0xFFEFF6FF),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        color: Colors.white,
                        child: TabBar(
                          controller: _tabController,
                          labelColor: _blue,
                          unselectedLabelColor:
                              const Color(0xFF888888),
                          labelStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                          unselectedLabelStyle:
                              const TextStyle(fontSize: 12),
                          indicatorColor: _blue,
                          indicatorWeight: 2.5,
                          tabs: [
                            Tab(text: 'Semua (${bills.length})'),
                            Tab(text: 'Belum ($unpaid)'),
                            Tab(text: 'Proses ($pending)'),
                            Tab(text: 'Lunas ($verified)'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            body: provider.isLoading && bills.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: _blue),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _BillList(
                        bills: _filtered(bills, 'Semua'),
                        rupiah: _rupiah,
                        selectedImages: _selectedImages,
                        expandedBillId: _expandedBillId,
                        uploadingBillId: _uploadingBillId,
                        isLoading: provider.isLoading,
                        onToggle: (id) => setState(() {
                          _expandedBillId =
                              _expandedBillId == id ? null : id;
                        }),
                        onPick: _pickImage,
                        onSubmit: _submitPayment,
                        onViewProof: _viewProof,
                        onRefresh: _refresh,
                        emptyLabel: 'Belum ada tagihan',
                      ),
                      _BillList(
                        bills: _filtered(bills, 'UNPAID'),
                        rupiah: _rupiah,
                        selectedImages: _selectedImages,
                        expandedBillId: _expandedBillId,
                        uploadingBillId: _uploadingBillId,
                        isLoading: provider.isLoading,
                        onToggle: (id) => setState(() {
                          _expandedBillId =
                              _expandedBillId == id ? null : id;
                        }),
                        onPick: _pickImage,
                        onSubmit: _submitPayment,
                        onViewProof: _viewProof,
                        onRefresh: _refresh,
                        emptyLabel: 'Tidak ada tagihan belum bayar',
                      ),
                      _BillList(
                        bills: _filtered(bills, 'PENDING'),
                        rupiah: _rupiah,
                        selectedImages: _selectedImages,
                        expandedBillId: _expandedBillId,
                        uploadingBillId: _uploadingBillId,
                        isLoading: provider.isLoading,
                        onToggle: (id) => setState(() {
                          _expandedBillId =
                              _expandedBillId == id ? null : id;
                        }),
                        onPick: _pickImage,
                        onSubmit: _submitPayment,
                        onViewProof: _viewProof,
                        onRefresh: _refresh,
                        emptyLabel: 'Tidak ada tagihan dalam proses',
                      ),
                      _BillList(
                        bills: _filtered(bills, 'VERIFIED'),
                        rupiah: _rupiah,
                        selectedImages: _selectedImages,
                        expandedBillId: _expandedBillId,
                        uploadingBillId: _uploadingBillId,
                        isLoading: provider.isLoading,
                        onToggle: (id) => setState(() {
                          _expandedBillId =
                              _expandedBillId == id ? null : id;
                        }),
                        onPick: _pickImage,
                        onSubmit: _submitPayment,
                        onViewProof: _viewProof,
                        onRefresh: _refresh,
                        emptyLabel: 'Belum ada tagihan lunas',
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _BillList extends StatelessWidget {
  final List<BillModel> bills;
  final String Function(double) rupiah;
  final Map<int, File> selectedImages;
  final int? expandedBillId;
  final int? uploadingBillId;
  final bool isLoading;
  final void Function(int) onToggle;
  final void Function(int) onPick;
  final Future<void> Function(BillModel) onSubmit;
  final void Function(String) onViewProof;
  final Future<void> Function() onRefresh;
  final String emptyLabel;

  const _BillList({
    required this.bills,
    required this.rupiah,
    required this.selectedImages,
    required this.expandedBillId,
    required this.uploadingBillId,
    required this.isLoading,
    required this.onToggle,
    required this.onPick,
    required this.onSubmit,
    required this.onViewProof,
    required this.onRefresh,
    required this.emptyLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (bills.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.water_drop_outlined,
                size: 60, color: Color(0xFFCCCCCC)),
            const SizedBox(height: 12),
            Text(
              emptyLabel,
              style: const TextStyle(
                  color: Color(0xFF888888), fontSize: 15),
            ),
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
          final isUploadingThis = uploadingBillId == b.id;
          return _BillCard(
            key: ValueKey('${b.id}-${b.status}'),
            bill: b,
            rupiah: rupiah(b.totalPrice),
            selectedImage: selectedImages[b.id],
            isExpanded: expandedBillId == b.id,
            isSubmitting: isUploadingThis,
            onToggle: () => onToggle(b.id),
            onPick: () => onPick(b.id),
            onSubmit: () => onSubmit(b),
            onViewProof:
                b.payments?.paymentProof.isNotEmpty == true
                    ? () => onViewProof(b.payments!.paymentProof)
                    : null,
          );
        },
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  final BillModel bill;
  final String rupiah;
  final File? selectedImage;
  final bool isExpanded;
  final bool isSubmitting;
  final VoidCallback onToggle;
  final VoidCallback onPick;
  final VoidCallback onSubmit;
  final VoidCallback? onViewProof;

  const _BillCard({
    super.key,
    required this.bill,
    required this.rupiah,
    this.selectedImage,
    required this.isExpanded,
    required this.isSubmitting,
    required this.onToggle,
    required this.onPick,
    required this.onSubmit,
    this.onViewProof,
  });

  Color get _color {
    switch (bill.status) {
      case 'VERIFIED':
        return const Color(0xFF16A34A);
      case 'PENDING':
        return const Color(0xFFEA580C);
      default:
        return const Color(0xFFDC2626);
    }
  }

  Color get _colorBg {
    switch (bill.status) {
      case 'VERIFIED':
        return const Color(0xFFDCFCE7);
      case 'PENDING':
        return const Color(0xFFFFEDD5);
      default:
        return const Color(0xFFFFE4E6);
    }
  }

  String get _label {
    switch (bill.status) {
      case 'VERIFIED':
        return 'Lunas';
      case 'PENDING':
        return 'Menunggu Verifikasi';
      default:
        return 'Belum Dibayar';
    }
  }

  IconData get _icon {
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isExpanded
              ? _color.withOpacity(0.4)
              : const Color(0xFFE8ECF4),
          width: isExpanded ? 1.5 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(14),
              bottom: Radius.circular(isExpanded ? 0 : 14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: _colorBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_icon, color: _color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${bill.monthName} ${bill.year}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Text(
                              rupiah,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            const Text(
                              '  ·  ',
                              style:
                                  TextStyle(color: Color(0xFFCCCCCC)),
                            ),
                            Text(
                              '${bill.usageValue.toStringAsFixed(0)} m³',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _colorBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _color,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: const Color(0xFF999999),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Tagihan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _DetailItem(
                          icon: Icons.calendar_month_outlined,
                          label: 'Periode',
                          value: '${bill.monthName} ${bill.year}',
                        ),
                      ),
                      Expanded(
                        child: _DetailItem(
                          icon: Icons.water_drop_outlined,
                          label: 'Penggunaan',
                          value:
                              '${bill.usageValue.toStringAsFixed(0)} m³',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _DetailItem(
                          icon: Icons.speed_outlined,
                          label: 'No. Meteran',
                          value: bill.measurementNumber.isEmpty
                              ? '-'
                              : bill.measurementNumber,
                        ),
                      ),
                      Expanded(
                        child: _DetailItem(
                          icon: Icons.payments_outlined,
                          label: 'Total Tagihan',
                          value: rupiah,
                          valueColor: const Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
            if (bill.status == 'UNPAID') ...[
              const Divider(height: 1, color: Color(0xFFF0F0F0)),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.upload_file_rounded,
                            color: Color(0xFF2563EB), size: 15),
                        SizedBox(width: 6),
                        Text(
                          'Upload Bukti Pembayaran',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Foto/screenshot bukti transfer atau pembayaran Anda.',
                      style: TextStyle(
                          fontSize: 11, color: Color(0xFF888888)),
                    ),
                    const SizedBox(height: 12),
                    if (selectedImage != null)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              selectedImage!,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius:
                                    BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Preview',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Container(
                        height: 72,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFFDDE4F5)),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.image_outlined,
                                  size: 26,
                                  color: Color(0xFFAAAAAA)),
                              SizedBox(height: 4),
                              Text(
                                'Belum ada foto dipilih',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFFAAAAAA)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 15),
                            label: Text(
                              selectedImage == null
                                  ? 'Pilih Foto'
                                  : 'Ganti Foto',
                              style:
                                  const TextStyle(fontSize: 12),
                            ),
                            onPressed: onPick,
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  const Color(0xFF2563EB),
                              side: const BorderSide(
                                  color: Color(0xFF2563EB)),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 11),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: isSubmitting
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white))
                                : const Icon(Icons.send_rounded,
                                    size: 15),
                            label: const Text(
                              'Kirim Bukti',
                              style: TextStyle(fontSize: 12),
                            ),
                            onPressed: isSubmitting ? null : onSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 11),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ],
            if (bill.status == 'PENDING') ...[
              const Divider(height: 1, color: Color(0xFFF0F0F0)),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: const Color(0xFFFED7AA)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.hourglass_top_rounded,
                              color: Color(0xFFEA580C), size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Bukti pembayaran sudah dikirim. Menunggu verifikasi admin.',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFEA580C),
                                  height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onViewProof != null) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(
                              Icons.image_search_rounded,
                              size: 15),
                          label: const Text(
                              'Lihat Bukti Pembayaran',
                              style: TextStyle(fontSize: 12)),
                          onPressed: onViewProof,
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                const Color(0xFFEA580C),
                            side: const BorderSide(
                                color: Color(0xFFEA580C)),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (bill.status == 'VERIFIED') ...[
              const Divider(height: 1, color: Color(0xFFF0F0F0)),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFFBBF7D0)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified_rounded,
                              color: Color(0xFF16A34A), size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pembayaran telah diverifikasi admin. Tagihan ini lunas.',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF16A34A),
                                  height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onViewProof != null) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.receipt_rounded,
                              size: 15),
                          label: const Text(
                              'Lihat Bukti Pembayaran',
                              style: TextStyle(fontSize: 12)),
                          onPressed: onViewProof,
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                const Color(0xFF16A34A),
                            side: const BorderSide(
                                color: Color(0xFF16A34A)),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final String sub;
  final Color color, bg;

  const _SummaryTile({
    required this.icon,
    required this.label,
    required this.count,
    this.sub = '',
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(
              vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 15),
              const SizedBox(height: 5),
              Text(
                count.toString(),
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: color),
              ),
              Text(
                label,
                style: const TextStyle(
                    fontSize: 9, color: Color(0xFF666666)),
              ),
              if (sub.isNotEmpty)
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: color),
                ),
            ],
          ),
        ),
      );
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color? valueColor;

  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
                color: const Color(0xFFF0F4FF),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 15, color: const Color(0xFF2563EB)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 10, color: Color(0xFF888888)),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: valueColor ?? const Color(0xFF1A1A1A)),
                ),
              ],
            ),
          ),
        ],
      );
}