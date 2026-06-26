// lib/views/notification_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/dashboard_provider.dart';
import '../models/bill_model.dart';

class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  static const _blue = Color(0xFF2563EB);
  static const _navy = Color(0xFF1A237E);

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
    final topPad = MediaQuery.of(context).padding.top;

    return Consumer<DashboardProvider>(
      builder: (_, provider, __) {
        final allBills = provider.myBills;
        final unpaidBills = allBills
            .where((b) => b.status == 'UNPAID' || b.status == 'PENDING')
            .toList()
          ..sort((a, b) {
            if (a.year != b.year) return b.year.compareTo(a.year);
            return b.month.compareTo(a.month);
          });

        final totalUnpaid = allBills
            .where((b) => b.status == 'UNPAID')
            .fold<double>(0, (s, b) => s + b.totalPrice);

        return Scaffold(
          backgroundColor: const Color(0xFFF2F5FB),
          body: Column(
            children: [
              // ── HEADER ────────────────────────────────────────────────
              Container(
                color: _blue,
                padding: EdgeInsets.fromLTRB(4, topPad + 8, 16, 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const Expanded(
                      child: Text(
                        'Notifikasi Tagihan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (unpaidBills.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${unpaidBills.length} tagihan',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // ── CONTENT ───────────────────────────────────────────────
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: _blue))
                    : unpaidBills.isEmpty
                        ? _EmptyState()
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                            children: [
                              // Summary card jika ada yg belum bayar
                              if (allBills
                                  .any((b) => b.status == 'UNPAID')) ...[
                                _SummaryCard(
                                  unpaidCount: allBills
                                      .where((b) => b.status == 'UNPAID')
                                      .length,
                                  totalAmount: _rupiah(totalUnpaid),
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Label section
                              const _SectionLabel(
                                  label: 'Tagihan Perlu Perhatian'),
                              const SizedBox(height: 10),

                              // List kartu notifikasi
                              ...unpaidBills.map((bill) => _NotifCard(
                                    bill: bill,
                                    rupiah: _rupiah(bill.totalPrice),
                                  )),
                            ],
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Summary Card
// ─────────────────────────────────────────────────────────────────────────────
class _SummaryCard extends StatelessWidget {
  final int unpaidCount;
  final String totalAmount;
  const _SummaryCard(
      {required this.unpaidCount, required this.totalAmount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1A237E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.notifications_active_rounded,
                color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$unpaidCount tagihan belum dibayar',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total: $totalAmount',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              color: Colors.white54, size: 16),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Label
// ─────────────────────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Notification Card
// ─────────────────────────────────────────────────────────────────────────────
class _NotifCard extends StatelessWidget {
  final BillModel bill;
  final String rupiah;
  const _NotifCard({required this.bill, required this.rupiah});

  bool get _isPending => bill.status == 'PENDING';

  Color get _accentColor =>
      _isPending ? const Color(0xFFEA580C) : const Color(0xFFDC2626);

  Color get _accentBg =>
      _isPending ? const Color(0xFFFFEDD5) : const Color(0xFFFFE4E6);

  IconData get _icon => _isPending
      ? Icons.hourglass_top_rounded
      : Icons.receipt_long_rounded;

  String get _statusLabel =>
      _isPending ? 'Menunggu Verifikasi' : 'Belum Dibayar';

  String get _message => _isPending
      ? 'Bukti pembayaran sudah dikirim dan sedang menunggu konfirmasi admin.'
      : 'Tagihan bulan ${bill.monthName} ${bill.year} belum dibayar. Segera lakukan pembayaran.';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accentColor.withOpacity(0.25), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Left accent bar + content
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Accent bar kiri
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: _accentColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                    ),
                  ),
                ),
                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _accentBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(_icon, color: _accentColor, size: 20),
                        ),
                        const SizedBox(width: 12),
                        // Text
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${bill.monthName} ${bill.year}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF1A1A1A),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: _accentBg,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _statusLabel,
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: _accentColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _message,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF666666),
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Detail chips
                              Row(
                                children: [
                                  _Chip(
                                    icon: Icons.water_drop_outlined,
                                    label:
                                        '${bill.usageValue.toStringAsFixed(0)} m³',
                                  ),
                                  const SizedBox(width: 8),
                                  _Chip(
                                    icon: Icons.payments_outlined,
                                    label: rupiah,
                                    bold: true,
                                    color: const Color(0xFF2563EB),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool bold;
  final Color? color;
  const _Chip(
      {required this.icon,
      required this.label,
      this.bold = false,
      this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F5FB),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 11,
                color: color ?? const Color(0xFF888888)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight:
                    bold ? FontWeight.w700 : FontWeight.w500,
                color: color ?? const Color(0xFF555555),
              ),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF16A34A), size: 44),
            ),
            const SizedBox(height: 16),
            const Text(
              'Semua Tagihan Lunas!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tidak ada tagihan yang perlu dibayar\nsaat ini. Terima kasih!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF888888),
                height: 1.5,
              ),
            ),
          ],
        ),
      );
}