// lib/views/profile_view.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/admin_model.dart';
import '../models/customer_model.dart';
import '../services/user.dart';
import '../widgets/alert.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});
  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _isLoading = true;
  AdminModel? _admin;
  CustomerModel? _customer;
  String _role = '';
  String _token = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token') ?? '';
    _role = prefs.getString('role') ?? '';

    if (_role == 'ADMIN') {
      _admin = await UserService().getAdminProfile(_token);
    } else {
      _customer = await UserService().getCustomerProfile(_token);
    }
    if (mounted) setState(() => _isLoading = false);
  }

  String get _displayName =>
      _role == 'ADMIN' ? (_admin?.name ?? '-') : (_customer?.name ?? '-');

  String get _username => _role == 'ADMIN'
      ? (_admin?.username ?? '-')
      : (_customer?.username ?? '-');

  String get _phone =>
      _role == 'ADMIN' ? (_admin?.phone ?? '-') : (_customer?.phone ?? '-');

  String get _initials {
    final parts = _displayName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty)
      return parts[0][0].toUpperCase();
    return 'U';
  }

  // ── Logout ───────────────────────────────────────────────
  Future<void> _logout() async {
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            24,
            10,
            24,
            24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6D6D6),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),

              const SizedBox(height: 28),

              // Gambar
              const Image(
                image: AssetImage('assets/yakinkah.png'),
                width: 220,
                height: 220,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 20),

              const Text(
                'Yakin ingin keluar?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),

              const SizedBox(height: 12),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Anda akan keluar dari akun ini dan perlu masuk kembali untuk mengakses aplikasi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF666666),
                    height: 1.7,
                  ),
                ),
              ),

              const SizedBox(height: 36),

              // Tombol Keluar
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx, true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF44336),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Keluar',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Tombol Batal
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(ctx, false);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2962FF),
                    side: const BorderSide(
                      color: Color(0xFF2962FF),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Batal',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();

    // 🔥 PERBAIKAN: Hanya hapus key yang diperlukan, bukan clear()
    await prefs.remove('token');
    await prefs.remove('role');
    await prefs.remove('username');
    await prefs.setString('status', 'logged_out');

    // 🔥 JANGAN hapus 'onboarding_done'
    // await prefs.remove('onboarding_done'); // ← JANGAN lakukan ini

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  // ── Edit profil sheet ────────────────────────────────────
  void _showEditProfil() {
    AlertMessage().showAlert(context, 'Fitur edit profil segera hadir');
  }

  // ── Ganti password sheet ─────────────────────────────────
  void _showGantiPassword() {
    AlertMessage().showAlert(context, 'Fitur ganti password segera hadir');
  }

  // ── Bantuan ──────────────────────────────────────────────
  void _showBantuan() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text('Bantuan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            const Text(
              'Untuk bantuan teknis, silakan hubungi administrator PDAM setempat Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14, color: Color(0xFF888888), height: 1.6),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Mengerti'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xFF1A1A1A),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: Column(
                children: [
                  // ── Profile card ──────────────────────────
                  _buildProfileCard(),
                  const SizedBox(height: 16),

                  // ── Info card ─────────────────────────────
                  _buildInfoCard(),
                  const SizedBox(height: 16),

                  // ── Menu card ─────────────────────────────
                  _buildMenuCard(),
                  const SizedBox(height: 24),

                  // ── Logout button ─────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: _logout,
                      style: OutlinedButton.styleFrom(
                        foregroundColor:
                            const Color(0xFFEF4444), // Warna merah solid
                        side: const BorderSide(
                            color: Color(0xFFEF4444), width: 1.2),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Keluar dari akun',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ── Profile card widget ───────────────────────────────────
  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: const Color(0xFFE5E7EB),
            width: 1), // Sesuai garis luar tipis desain
      ),
      child: Column(
        children: [
          // Avatar (Menghapus badge biru dan border putih)
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(
                  0xFFFFC8C8), // Jika ingin pakai network image, ganti ini menggunakan DecorationImage
            ),
            child: Center(
              child: Text(
                _initials,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Name
          Text(
            _displayName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
            ),
          ),

          const SizedBox(height: 4),

          // @username
          Text(
            '@$_username',
            style: const TextStyle(
              fontSize: 14, // Diubah agar seimbang
              color: Color(0xFF888888),
              fontWeight: FontWeight.w400,
            ),
          ),

          const SizedBox(height: 16),

          // Role badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFDBE4FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _role == 'ADMIN' ? 'Admin' : 'Pelanggan',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF3B5BDB),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Info card widget ──────────────────────────────────────
  Widget _buildInfoCard() {
    final rows = [
      ('Nama Lengkap', _displayName),
      ('Username', _username),
      ('No. Telepon', _phone),
      if (_role == 'CUSTOMER') ...[
        ('No. Pelanggan', _customer?.nomorPelanggan ?? '-'),
        ('Alamat', _customer?.address ?? '-'),
      ],
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Akun',
              style: TextStyle(
                fontSize: 16, // Font size dinaikkan agar lebih persis design
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            ...rows.asMap().entries.map((entry) {
              final i = entry.key;
              final row = entry.value;
              return Column(
                children: [
                  if (i > 0) const Divider(height: 1, color: Color(0xFFF0F0F0)),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Text(
                          row.$1,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF888888),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            row.$2.toString(),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight
                                  .w600, // Menyesuaikan bold pada prototype
                              color: Color(0xFF1A1A1A),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  // ── Menu card widget ──────────────────────────────────────
  Widget _buildMenuCard() {
    final items = [
      (Icons.person_outline_rounded, 'Edit Profil', _showEditProfil),
      (Icons.key_rounded, 'Ganti Password', _showGantiPassword),
      (Icons.headset_mic_rounded, 'Bantuan', _showBantuan),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              if (i > 0)
                const Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: Color(0xFFF0F0F0)),
              InkWell(
                onTap: item.$3,
                borderRadius: BorderRadius.vertical(
                  top: i == 0 ? const Radius.circular(12) : Radius.zero,
                  bottom: i == items.length - 1
                      ? const Radius.circular(12)
                      : Radius.zero,
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDBE4FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.$1,
                            color: const Color(0xFF2563EB),
                            size: 22), // Size icon dinaikkan sedikit
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          item.$2,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight
                                .w600, // Menyesuaikan bold pada desain
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: Color(0xFFAAAAAA), size: 24),
                    ],
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
