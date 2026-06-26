// lib/views/service_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/service_provider.dart';
import '../models/service_model.dart';
import '../widgets/alert.dart';

// ─────────────────────────────────────────────────────────────
// Filter option enum
// ─────────────────────────────────────────────────────────────
enum _SortOption {
  none,
  priceAsc,
  priceDesc,
  nameAsc,
  nameDesc,
}

extension _SortOptionLabel on _SortOption {
  String get label {
    switch (this) {
      case _SortOption.none:       return 'Default';
      case _SortOption.priceAsc:   return 'Harga: Termurah';
      case _SortOption.priceDesc:  return 'Harga: Termahal';
      case _SortOption.nameAsc:    return 'Nama: A → Z';
      case _SortOption.nameDesc:   return 'Nama: Z → A';
    }
  }
}

// ─────────────────────────────────────────────────────────────
// Service list page
// ─────────────────────────────────────────────────────────────
class ServiceView extends StatefulWidget {
  const ServiceView({super.key});
  @override
  State<ServiceView> createState() => _ServiceViewState();
}

class _ServiceViewState extends State<ServiceView> {
  String _token = '';

  // ── Search & filter state ──────────────────────────────────
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  _SortOption _sortOption = _SortOption.none;

  @override
  void initState() {
    super.initState();
    _init();
    _searchCtrl.addListener(() {
      setState(() => _searchQuery = _searchCtrl.text.toLowerCase().trim());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token') ?? '';
    if (mounted) context.read<ServiceProvider>().loadServices(_token);
  }

  String _rupiah(double v) {
    final s = v.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp. ${buf.toString()}';
  }

  // ── Filter + sort logic ───────────────────────────────────
  List<ServiceModel> _applyFilters(List<ServiceModel> services) {
    // 1. Filter by search query
    List<ServiceModel> result = _searchQuery.isEmpty
        ? List.from(services)
        : services
            .where((s) => s.name.toLowerCase().contains(_searchQuery))
            .toList();

    // 2. Sort
    switch (_sortOption) {
      case _SortOption.none:
        break;
      case _SortOption.priceAsc:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case _SortOption.priceDesc:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case _SortOption.nameAsc:
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case _SortOption.nameDesc:
        result.sort((a, b) => b.name.compareTo(a.name));
        break;
    }
    return result;
  }

  // ── Filter bottom sheet ───────────────────────────────────
  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        _SortOption tempSort = _sortOption;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6D6D6),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Urutkan & Filter',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Sort options
                  ..._SortOption.values.map((opt) {
                    final selected = tempSort == opt;
                    return GestureDetector(
                      onTap: () => setSheetState(() => tempSort = opt),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFEEF2FF)
                              : const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF2563EB)
                                : const Color(0xFFE5E7EB),
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _sortIcon(opt),
                              size: 18,
                              color: selected
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFF888888),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              opt.label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: selected
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF1A1A1A),
                              ),
                            ),
                            const Spacer(),
                            if (selected)
                              const Icon(Icons.check_circle_rounded,
                                  size: 20, color: Color(0xFF2563EB)),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  // Apply button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() => _sortOption = tempSort);
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(
                        'Terapkan',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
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

  IconData _sortIcon(_SortOption opt) {
    switch (opt) {
      case _SortOption.none:       return Icons.sort_rounded;
      case _SortOption.priceAsc:   return Icons.arrow_upward_rounded;
      case _SortOption.priceDesc:  return Icons.arrow_downward_rounded;
      case _SortOption.nameAsc:    return Icons.sort_by_alpha_rounded;
      case _SortOption.nameDesc:   return Icons.sort_by_alpha_rounded;
    }
  }

  // ── Navigate to full-page form ───────────────────────────
  Future<void> _openForm({ServiceModel? existing}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ServiceFormPage(
          token: _token,
          existing: existing,
        ),
      ),
    );
    // Refresh list when returning
    if (mounted) context.read<ServiceProvider>().loadServices(_token);
  }

  Future<void> _confirmDelete(ServiceModel s) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD6D6D6),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 28),
            const Image(
              image: AssetImage('assets/yakinhapus.png'),
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 20),
            const Text(
              'Yakin ingin menghapus?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Layanan "${s.name}" akan dihapus permanen dan tidak dapat dikembalikan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF888888),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF44336),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Hapus',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2562FF),
                  side: const BorderSide(
                      color: Color(0xFF2562FF), width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Batal',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (ok != true) return;

    final deleted = await context
        .read<ServiceProvider>()
        .deleteService(_token, s.id);

    if (mounted) {
      AlertMessage().showAlert(
        context,
        deleted
            ? 'Layanan berhasil dihapus'
            : 'Gagal menghapus layanan',
        isError: !deleted,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isFiltered =
        _sortOption != _SortOption.none || _searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Kelola Layanan',
          style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: const Color(0xFF2563EB),
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: Consumer<ServiceProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final filtered = _applyFilters(provider.services);

          return Column(
            children: [
              // ── Search & filter bar ─────────────────────────
              Container(
                color: Colors.white,
                padding:
                    const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Row(
                  children: [
                    // Search field
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: TextField(
                          controller: _searchCtrl,
                          style: const TextStyle(
                              fontSize: 14, color: Color(0xFF1A1A1A)),
                          decoration: InputDecoration(
                            hintText: 'Cari layanan...',
                            hintStyle: const TextStyle(
                                fontSize: 14, color: Color(0xFFBBBBBB)),
                            prefixIcon: const Icon(Icons.search_rounded,
                                size: 20, color: Color(0xFF888888)),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? GestureDetector(
                                    onTap: () => _searchCtrl.clear(),
                                    child: const Icon(Icons.close_rounded,
                                        size: 18,
                                        color: Color(0xFF888888)),
                                  )
                                : null,
                            filled: true,
                            fillColor: const Color(0xFFF2F4F8),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: Color(0xFF2563EB), width: 1.5),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Filter button
                    GestureDetector(
                      onTap: _showFilterSheet,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isFiltered
                              ? const Color(0xFF2563EB)
                              : const Color(0xFFF2F4F8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: isFiltered
                                  ? Colors.white
                                  : const Color(0xFF555555),
                            ),
                            // Badge when filter active
                            if (_sortOption != _SortOption.none)
                              Positioned(
                                top: 7,
                                right: 7,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isFiltered
                                        ? Colors.white
                                        : const Color(0xFF2563EB),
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
              ),

              // ── Active filter chip (when sort is active) ────
              if (_sortOption != _SortOption.none)
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFFBFCEFF), width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _sortOption.label,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => setState(
                                  () => _sortOption = _SortOption.none),
                              child: const Icon(Icons.close_rounded,
                                  size: 14, color: Color(0xFF2563EB)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // ── List ────────────────────────────────────────
              Expanded(
                child: () {
                  if (provider.services.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.grid_view_rounded,
                              size: 64, color: Color(0xFFCCCCCC)),
                          SizedBox(height: 12),
                          Text('Belum ada layanan',
                              style: TextStyle(
                                  color: Color(0xFF888888), fontSize: 15)),
                        ],
                      ),
                    );
                  }

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off_rounded,
                              size: 64, color: Color(0xFFCCCCCC)),
                          const SizedBox(height: 12),
                          Text(
                            'Tidak ada hasil untuk "$_searchQuery"',
                            style: const TextStyle(
                                color: Color(0xFF888888), fontSize: 15),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () {
                              _searchCtrl.clear();
                              setState(
                                  () => _sortOption = _SortOption.none);
                            },
                            child: const Text(
                              'Reset pencarian',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF2563EB),
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView(
                    padding:
                        const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    children: [
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          filtered.length == provider.services.length
                              ? '${filtered.length} Layanan Terdaftar'
                              : '${filtered.length} dari ${provider.services.length} layanan',
                          style: const TextStyle(
                              fontSize: 13, color: Color(0xFF888888)),
                        ),
                      ),
                      ...filtered.map((s) => _ServiceCard(
                            service: s,
                            rupiah: _rupiah(s.price),
                            onEdit: () => _openForm(existing: s),
                            onDelete: () => _confirmDelete(s),
                          )),
                    ],
                  );
                }(),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Full-page Add / Edit form
// ─────────────────────────────────────────────────────────────
class _ServiceFormPage extends StatefulWidget {
  final String token;
  final ServiceModel? existing;

  const _ServiceFormPage({required this.token, this.existing});

  @override
  State<_ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<_ServiceFormPage> {
  final _formKey    = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;
  late final TextEditingController _priceCtrl;
  bool _isLoading = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl  = TextEditingController(text: widget.existing?.name ?? '');
    _minCtrl   = TextEditingController(
        text: widget.existing?.minUsage.toString() ?? '');
    _maxCtrl   = TextEditingController(
        text: widget.existing?.maxUsage.toString() ?? '');
    _priceCtrl = TextEditingController(
        text: widget.existing?.price.toInt().toString() ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _minCtrl.dispose();
    _maxCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final data = {
      'name': _nameCtrl.text.trim(),
      'min_usage': int.tryParse(_minCtrl.text) ?? 0,
      'max_usage': int.tryParse(_maxCtrl.text) ?? 0,
      'price': double.tryParse(_priceCtrl.text) ?? 0.0,
    };

    bool ok;
    if (_isEdit) {
      ok = await context
          .read<ServiceProvider>()
          .editService(widget.token, widget.existing!.id, data);
    } else {
      ok = await context
          .read<ServiceProvider>()
          .addService(widget.token, data);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    AlertMessage().showAlert(
      context,
      ok
          ? (_isEdit ? 'Layanan berhasil diperbarui' : 'Layanan berhasil ditambahkan')
          : 'Gagal menyimpan layanan',
      isError: !ok,
    );

    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit ? 'Edit Layanan' : 'Tambah Layanan',
          style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A)),
        ),
      ),
      body: Column(
        children: [
          // ── Scrollable fields ──────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Nama Layanan'),
                    const SizedBox(height: 8),
                    _Field(
                      controller: _nameCtrl,
                      hint: 'Contoh: Rumah Tangga A',
                      validator: (v) =>
                          v!.isEmpty ? 'Nama layanan wajib diisi' : null,
                    ),
                    const SizedBox(height: 20),
                    _FieldLabel('Min. Penggunaan'),
                    const SizedBox(height: 8),
                    _Field(
                      controller: _minCtrl,
                      hint: '0',
                      type: TextInputType.number,
                      validator: (v) =>
                          (int.tryParse(v ?? '') == null)
                              ? 'Masukkan angka'
                              : null,
                    ),
                    const SizedBox(height: 5),
                    const Text('Satuan: m³',
                        style: TextStyle(
                            fontSize: 12, color: Color(0xFF888888))),
                    const SizedBox(height: 20),
                    _FieldLabel('Max. Penggunaan'),
                    const SizedBox(height: 8),
                    _Field(
                      controller: _maxCtrl,
                      hint: '0',
                      type: TextInputType.number,
                      validator: (v) =>
                          (int.tryParse(v ?? '') == null)
                              ? 'Masukkan angka'
                              : null,
                    ),
                    const SizedBox(height: 5),
                    const Text('Satuan: m³',
                        style: TextStyle(
                            fontSize: 12, color: Color(0xFF888888))),
                    const SizedBox(height: 20),
                    _FieldLabel('Harga per m³ (Rp)'),
                    const SizedBox(height: 8),
                    _Field(
                      controller: _priceCtrl,
                      hint: '0',
                      type: TextInputType.number,
                      validator: (v) =>
                          (double.tryParse(v ?? '') == null)
                              ? 'Masukkan angka'
                              : null,
                    ),
                    const SizedBox(height: 5),
                    const Text('Tanpa titik/koma',
                        style: TextStyle(
                            fontSize: 12, color: Color(0xFF888888))),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom buttons (always visible) ────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            _isEdit ? 'Simpan Perubahan' : 'Tambah Layanan',
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2563EB),
                      side: const BorderSide(
                          color: Color(0xFF2563EB), width: 1.2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Batal',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500)),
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

// ─────────────────────────────────────────────────────────────
// Service list card
// ─────────────────────────────────────────────────────────────
class _ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final String rupiah;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ServiceCard({
    required this.service,
    required this.rupiah,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8ECF4), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(service.name,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A))),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('Aktif',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF16A34A))),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Penggunaan',
                            style: TextStyle(
                                fontSize: 11, color: Color(0xFF888888))),
                        const SizedBox(height: 2),
                        Text(
                            '${service.minUsage} - ${service.maxUsage} m³',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1A1A))),
                      ],
                    ),
                    const SizedBox(width: 28),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Harga / m³',
                            style: TextStyle(
                                fontSize: 11, color: Color(0xFF888888))),
                        const SizedBox(height: 2),
                        Text(rupiah,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2563EB))),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBE4FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.edit_rounded,
                      color: Color(0xFF2563EB), size: 18),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4E6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.delete_rounded,
                      color: Color(0xFFDC2626), size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Shared widgets
// ─────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1A1A1A),
        ),
      );
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType type;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.hint,
    this.type = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      validator: validator,
      style: const TextStyle(fontSize: 15, color: Color(0xFF1A1A1A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(fontSize: 15, color: Color(0xFFBBBBBB)),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Color(0xFF2563EB), width: 1.5),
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
      ),
    );
  }
}