// lib/views/customer_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/customer_provider.dart';
import '../controllers/service_provider.dart';
import '../models/customer_model.dart';
import '../models/service_model.dart';
import '../widgets/alert.dart';

// ─────────────────────────────────────────────────────────────
// Sort option enum
// ─────────────────────────────────────────────────────────────
enum _SortOption {
  none,
  nameAsc,
  nameDesc,
  nomorAsc,
  nomorDesc,
}

extension _SortOptionLabel on _SortOption {
  String get label {
    switch (this) {
      case _SortOption.none:      return 'Default';
      case _SortOption.nameAsc:   return 'Nama: A → Z';
      case _SortOption.nameDesc:  return 'Nama: Z → A';
      case _SortOption.nomorAsc:  return 'No. Pelanggan: Terkecil';
      case _SortOption.nomorDesc: return 'No. Pelanggan: Terbesar';
    }
  }

  IconData get icon {
    switch (this) {
      case _SortOption.none:      return Icons.sort_rounded;
      case _SortOption.nameAsc:   return Icons.sort_by_alpha_rounded;
      case _SortOption.nameDesc:  return Icons.sort_by_alpha_rounded;
      case _SortOption.nomorAsc:  return Icons.arrow_upward_rounded;
      case _SortOption.nomorDesc: return Icons.arrow_downward_rounded;
    }
  }
}

// ─────────────────────────────────────────────────────────────
// Customer list page
// ─────────────────────────────────────────────────────────────
class CustomerView extends StatefulWidget {
  const CustomerView({super.key});
  @override
  State<CustomerView> createState() => _CustomerViewState();
}

class _CustomerViewState extends State<CustomerView> {
  String _token = '';

  // ── Search & filter state ──────────────────────────────────
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  _SortOption _sortOption = _SortOption.none;
  String? _filterServiceId; // null = semua layanan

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
    if (mounted) {
      context.read<CustomerProvider>().loadCustomers(_token);
      context.read<ServiceProvider>().loadServices(_token);
    }
  }

  // ── Filter + sort logic ───────────────────────────────────
  List<CustomerModel> _applyFilters(List<CustomerModel> customers) {
    List<CustomerModel> result = List.from(customers);

    // 1. Filter by service
    if (_filterServiceId != null) {
      result = result.where((c) => c.serviceId == _filterServiceId).toList();
    }

    // 2. Filter by search query (nama atau nomor pelanggan)
    if (_searchQuery.isNotEmpty) {
      result = result.where((c) {
        final name  = c.name.toLowerCase();
        final nomor = c.nomorPelanggan.toString().toLowerCase();
        return name.contains(_searchQuery) || nomor.contains(_searchQuery);
      }).toList();
    }

    // 3. Sort
    switch (_sortOption) {
      case _SortOption.none:
        break;
      case _SortOption.nameAsc:
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case _SortOption.nameDesc:
        result.sort((a, b) => b.name.compareTo(a.name));
        break;
      case _SortOption.nomorAsc:
        result.sort((a, b) =>
            a.nomorPelanggan.toString().compareTo(b.nomorPelanggan.toString()));
        break;
      case _SortOption.nomorDesc:
        result.sort((a, b) =>
            b.nomorPelanggan.toString().compareTo(a.nomorPelanggan.toString()));
        break;
    }

    return result;
  }

  bool get _isFiltered =>
      _sortOption != _SortOption.none ||
      _filterServiceId != null ||
      _searchQuery.isNotEmpty;

  // ── Filter bottom sheet ───────────────────────────────────
  void _showFilterSheet(List<ServiceModel> services) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        _SortOption tempSort    = _sortOption;
        String? tempServiceId   = _filterServiceId;

        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 50, height: 5,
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
                      fontSize: 17, fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),

                  // ── Urutkan ───────────────────────────────
                  const SizedBox(height: 14),
                  const Text('Urutkan',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                          color: Color(0xFF555555))),
                  const SizedBox(height: 8),
                  ..._SortOption.values.map((opt) {
                    final selected = tempSort == opt;
                    return GestureDetector(
                      onTap: () => setSheetState(() => tempSort = opt),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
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
                        child: Row(children: [
                          Icon(opt.icon, size: 18,
                              color: selected
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFF888888)),
                          const SizedBox(width: 10),
                          Text(opt.label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: selected
                                    ? FontWeight.w600 : FontWeight.w400,
                                color: selected
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF1A1A1A),
                              )),
                          const Spacer(),
                          if (selected)
                            const Icon(Icons.check_circle_rounded,
                                size: 18, color: Color(0xFF2563EB)),
                        ]),
                      ),
                    );
                  }),

                  // ── Filter Layanan ────────────────────────
                  if (services.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    const Text('Filter Layanan',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                            color: Color(0xFF555555))),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // "Semua" chip
                        _FilterChipOption(
                          label: 'Semua',
                          selected: tempServiceId == null,
                          onTap: () => setSheetState(() => tempServiceId = null),
                        ),
                        ...services.map((s) => _FilterChipOption(
                          label: s.name,
                          selected: tempServiceId == s.id,
                          onTap: () =>
                              setSheetState(() => tempServiceId = s.id as String?),
                        )),
                      ],
                    ),
                  ],

                  const SizedBox(height: 20),
                  // Terapkan button
                  SizedBox(
                    width: double.infinity, height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _sortOption     = tempSort;
                          _filterServiceId = tempServiceId;
                        });
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white, elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Terapkan',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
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

  Future<void> _openForm({CustomerModel? existing}) async {
    final services = context.read<ServiceProvider>().services;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _CustomerFormPage(
          token: _token,
          existing: existing,
          services: services,
        ),
      ),
    );
    if (mounted) context.read<CustomerProvider>().loadCustomers(_token);
  }

  Future<void> _confirmDelete(CustomerModel c) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50, height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD6D6D6),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 28),
            Image.asset(
              'assets/yakinhapus.png',
              width: 200, height: 200, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                  Icons.warning_amber_rounded, size: 80, color: Colors.red),
            ),
            const SizedBox(height: 20),
            const Text(
              'Yakin ingin menghapus?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A)),
            ),
            const SizedBox(height: 10),
            Text(
              'Pelanggan "${c.name}" akan dihapus permanen dan tidak dapat dikembalikan.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFF888888),
                  height: 1.6),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF44336),
                  foregroundColor: Colors.white, elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Hapus',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity, height: 56,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2962FF),
                  side: const BorderSide(color: Color(0xFF2962FF), width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Batal',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );

    if (ok != true) return;
    final result =
        await context.read<CustomerProvider>().deleteCustomer(_token, c.id);
    if (mounted) {
      AlertMessage().showAlert(
        context,
        result['success'] == true
            ? 'Pelanggan berhasil dihapus'
            : (result['message']?.isNotEmpty == true
                ? result['message']
                : 'Gagal menghapus pelanggan'),
        isError: result['success'] != true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0, centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text('Kelola Pelanggan',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A))),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: const Color(0xFF2563EB),
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: Consumer2<CustomerProvider, ServiceProvider>(
        builder: (_, customerProvider, serviceProvider, __) {
          if (customerProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final filtered = _applyFilters(customerProvider.customers);
          final services = serviceProvider.services;

          return Column(
            children: [
              // ── Search & filter bar ─────────────────────────
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Row(children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _searchCtrl,
                        style: const TextStyle(
                            fontSize: 14, color: Color(0xFF1A1A1A)),
                        decoration: InputDecoration(
                          hintText: 'Cari nama atau no. pelanggan...',
                          hintStyle: const TextStyle(
                              fontSize: 14, color: Color(0xFFBBBBBB)),
                          prefixIcon: const Icon(Icons.search_rounded,
                              size: 20, color: Color(0xFF888888)),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? GestureDetector(
                                  onTap: () => _searchCtrl.clear(),
                                  child: const Icon(Icons.close_rounded,
                                      size: 18, color: Color(0xFF888888)),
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
                    onTap: () => _showFilterSheet(services),
                    child: Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: _isFiltered
                            ? const Color(0xFF2563EB)
                            : const Color(0xFFF2F4F8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(Icons.tune_rounded, size: 20,
                              color: _isFiltered
                                  ? Colors.white
                                  : const Color(0xFF555555)),
                          if (_sortOption != _SortOption.none ||
                              _filterServiceId != null)
                            Positioned(
                              top: 7, right: 7,
                              child: Container(
                                width: 8, height: 8,
                                decoration: BoxDecoration(
                                  color: _isFiltered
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
                ]),
              ),

              // ── Active filter chips ─────────────────────────
              if (_sortOption != _SortOption.none || _filterServiceId != null)
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Row(
                    children: [
                      // Sort chip
                      if (_sortOption != _SortOption.none)
                        _ActiveChip(
                          label: _sortOption.label,
                          onRemove: () =>
                              setState(() => _sortOption = _SortOption.none),
                        ),
                      if (_sortOption != _SortOption.none &&
                          _filterServiceId != null)
                        const SizedBox(width: 6),
                      // Service filter chip
                      if (_filterServiceId != null)
                        _ActiveChip(
                          label: services
                              .firstWhere((s) => s.id == _filterServiceId,
                                  orElse: () => services.first)
                              .name,
                          onRemove: () =>
                              setState(() => _filterServiceId = null),
                        ),
                    ],
                  ),
                ),

              // ── List ────────────────────────────────────────
              Expanded(
                child: () {
                  if (customerProvider.customers.isEmpty) {
                    return const Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.people_outline_rounded,
                            size: 64, color: Color(0xFFCCCCCC)),
                        SizedBox(height: 12),
                        Text('Belum ada pelanggan',
                            style: TextStyle(
                                color: Color(0xFF888888), fontSize: 15)),
                      ]),
                    );
                  }

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.search_off_rounded,
                            size: 64, color: Color(0xFFCCCCCC)),
                        const SizedBox(height: 12),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'Tidak ada hasil untuk "$_searchQuery"'
                              : 'Tidak ada pelanggan yang sesuai filter',
                          style: const TextStyle(
                              color: Color(0xFF888888), fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            setState(() {
                              _sortOption     = _SortOption.none;
                              _filterServiceId = null;
                            });
                          },
                          child: const Text('Reset pencarian',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF2563EB),
                                  fontWeight: FontWeight.w500)),
                        ),
                      ]),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          filtered.length ==
                                  customerProvider.customers.length
                              ? '${filtered.length} Pelanggan Terdaftar'
                              : '${filtered.length} dari ${customerProvider.customers.length} pelanggan',
                          style: const TextStyle(
                              fontSize: 13, color: Color(0xFF888888)),
                        ),
                      ),
                      ...filtered.map((c) => _CustomerCard(
                            customer: c,
                            onEdit: () => _openForm(existing: c),
                            onDelete: () => _confirmDelete(c),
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
// Active filter chip widget
// ─────────────────────────────────────────────────────────────
class _ActiveChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _ActiveChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFCEFF), width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2563EB))),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: onRemove,
          child: const Icon(Icons.close_rounded,
              size: 14, color: Color(0xFF2563EB)),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Filter chip option in bottom sheet
// ─────────────────────────────────────────────────────────────
class _FilterChipOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChipOption(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEEF2FF) : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 13,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? const Color(0xFF2563EB)
                    : const Color(0xFF1A1A1A))),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Full-page form
// ─────────────────────────────────────────────────────────────
class _CustomerFormPage extends StatefulWidget {
  final String token;
  final CustomerModel? existing;
  final List<ServiceModel> services;
  const _CustomerFormPage(
      {required this.token, this.existing, required this.services});
  @override
  State<_CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends State<_CustomerFormPage> {
  final _formKey      = GlobalKey<FormState>();
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _nomorCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  ServiceModel? _selectedService;
  bool _isLoading = false;
  bool _obscure   = true;
  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _usernameCtrl = TextEditingController(text: widget.existing?.username ?? '');
    _passwordCtrl = TextEditingController();
    _nomorCtrl    = TextEditingController(
        text: widget.existing?.nomorPelanggan.toString() ?? '');
    _nameCtrl     = TextEditingController(text: widget.existing?.name ?? '');
    _phoneCtrl    = TextEditingController(text: widget.existing?.phone ?? '');
    _addressCtrl  = TextEditingController(text: widget.existing?.address ?? '');

    if (widget.services.isNotEmpty) {
      if (widget.existing != null) {
        _selectedService = widget.services.firstWhere(
          (s) => s.id == widget.existing!.serviceId,
          orElse: () => widget.services.first,
        );
      } else {
        _selectedService = widget.services.first;
      }
    }
  }

  @override
  void dispose() {
    _usernameCtrl.dispose(); _passwordCtrl.dispose(); _nomorCtrl.dispose();
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final nomorString = _nomorCtrl.text.trim();
    final data = <String, dynamic>{
      'username':        _usernameCtrl.text.trim(),
      'nomor_pelanggan': nomorString,
      'customer_number': nomorString,
      'name':            _nameCtrl.text.trim(),
      'phone':           _phoneCtrl.text.trim(),
      'address':         _addressCtrl.text.trim(),
      'service_id':      _selectedService?.id,
    };
    if (!_isEdit) {
      data['password'] = _passwordCtrl.text;
    } else if (_passwordCtrl.text.isNotEmpty) {
      data['password'] = _passwordCtrl.text;
    }

    final result = _isEdit
        ? await context
            .read<CustomerProvider>()
            .editCustomer(widget.token, widget.existing!.id, data)
        : await context.read<CustomerProvider>().addCustomer(widget.token, data);

    if (!mounted) return;
    setState(() => _isLoading = false);

    final success = result['success'] == true;
    AlertMessage().showAlert(
      context,
      success
          ? (_isEdit
              ? 'Pelanggan berhasil diperbarui'
              : 'Pelanggan berhasil ditambahkan')
          : (result['message']?.isNotEmpty == true
              ? result['message']
              : 'Gagal menyimpan pelanggan'),
      isError: !success,
    );
    if (success) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0, centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEdit ? 'Edit Pelanggan' : 'Tambah Pelanggan',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A))),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionBanner(
                      title: 'Akun Login',
                      subtitle: 'Digunakan pelanggan untuk login ke aplikasi',
                    ),
                    const SizedBox(height: 16),
                    _FL('Username'),
                    const SizedBox(height: 8),
                    _TF(
                        ctrl: _usernameCtrl,
                        hint: 'Masukkan Username',
                        validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
                    const SizedBox(height: 16),
                    _FL('Password'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: _obscure,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Masukkan Password',
                        hintStyle:
                            const TextStyle(color: Color(0xFFBBBBBB)),
                        filled: true, fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                            color: const Color(0xFF888888),
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                        border: _border(),
                        enabledBorder: _border(),
                        focusedBorder: _focusBorder(),
                        errorBorder: _errorBorder(),
                        focusedErrorBorder: _errorBorder(),
                      ),
                      validator: _isEdit
                          ? null
                          : (v) => v!.length < 8
                              ? 'Password minimal 8 karakter'
                              : null,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isEdit
                          ? 'Kosongkan jika tidak ingin mengubah password'
                          : 'Password minimal 8 karakter',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF888888)),
                    ),
                    const SizedBox(height: 20),
                    _SectionBanner(title: 'Data Pelanggan'),
                    const SizedBox(height: 16),
                    _FL('No. Pelanggan'),
                    const SizedBox(height: 8),
                    _TF(
                        ctrl: _nomorCtrl,
                        hint: 'Contoh: PDAM-001',
                        validator: (v) {
                          if (v!.isEmpty) return 'Wajib diisi';
                          if (v.length > 20) return 'Maksimal 20 karakter';
                          return null;
                        }),
                    const SizedBox(height: 16),
                    _FL('Nama Lengkap'),
                    const SizedBox(height: 8),
                    _TF(
                        ctrl: _nameCtrl,
                        hint: 'Masukkan Nama Lengkap Pelanggan',
                        validator: (v) =>
                            v!.isEmpty ? 'Wajib diisi' : null),
                    const SizedBox(height: 16),
                    _FL('No. Telepon'),
                    const SizedBox(height: 8),
                    _TF(
                        ctrl: _phoneCtrl,
                        hint: 'Masukkan Nomor Telepon Pelanggan',
                        type: TextInputType.phone,
                        validator: (v) =>
                            v!.isEmpty ? 'Wajib diisi' : null),
                    const SizedBox(height: 16),
                    _FL('Alamat'),
                    const SizedBox(height: 8),
                    _TF(
                        ctrl: _addressCtrl,
                        hint: 'Masukkan Alamat Lengkap Pelanggan',
                        validator: (v) =>
                            v!.isEmpty ? 'Wajib diisi' : null),
                    const SizedBox(height: 16),
                    _FL('Jenis Layanan'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<ServiceModel>(
                      value: _selectedService,
                      hint: const Text('Pilih Jenis Layanan',
                          style: TextStyle(
                              fontSize: 15, color: Color(0xFFBBBBBB))),
                      decoration: InputDecoration(
                        filled: true, fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        border: _border(),
                        enabledBorder: _border(),
                        focusedBorder: _focusBorder(),
                      ),
                      items: widget.services
                          .map((s) => DropdownMenuItem(
                              value: s, child: Text(s.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedService = v),
                      validator: (_) =>
                          _selectedService == null ? 'Pilih layanan' : null,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Column(children: [
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white, elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(
                          _isEdit ? 'Simpan Perubahan' : 'Tambah Pelanggan',
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity, height: 52,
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
            ]),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _border() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB)));
  OutlineInputBorder _focusBorder() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5));
  OutlineInputBorder _errorBorder() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFDC2626)));
}

// ─────────────────────────────────────────────────────────────
// Customer card
// ─────────────────────────────────────────────────────────────
class _CustomerCard extends StatelessWidget {
  final CustomerModel customer;
  final VoidCallback onEdit, onDelete;
  const _CustomerCard(
      {required this.customer, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final initials = customer.name.trim().split(' ').take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8ECF4), width: 1.2),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0xFFDBE4FF),
          child: Text(initials,
              style: const TextStyle(color: Color(0xFF3B5BDB),
                  fontWeight: FontWeight.w700, fontSize: 14)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.name,
                    style: const TextStyle(fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A)),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('No. ${customer.nomorPelanggan}',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF888888))),
                if (customer.service != null)
                  Text(customer.service!.name,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF2563EB))),
              ]),
        ),
        Column(children: [
          _Btn(
              icon: Icons.edit_rounded,
              bg: const Color(0xFFDBE4FF),
              color: const Color(0xFF2563EB),
              onTap: onEdit),
          const SizedBox(height: 8),
          _Btn(
              icon: Icons.delete_rounded,
              bg: const Color(0xFFFFE4E6),
              color: const Color(0xFFDC2626),
              onTap: onDelete),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Shared micro widgets
// ─────────────────────────────────────────────────────────────
class _SectionBanner extends StatelessWidget {
  final String title;
  final String? subtitle;
  const _SectionBanner({required this.title, this.subtitle});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFE8ECF4),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A))),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF888888))),
              ],
            ]),
      );
}

class _FL extends StatelessWidget {
  final String t;
  const _FL(this.t);
  @override
  Widget build(BuildContext context) => Text(t,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
          color: Color(0xFF1A1A1A)));
}

class _TF extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final TextInputType type;
  final String? Function(String?)? validator;
  const _TF(
      {required this.ctrl,
      required this.hint,
      this.type = TextInputType.text,
      this.validator});
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: ctrl,
        keyboardType: type,
        validator: validator,
        style: const TextStyle(fontSize: 15, color: Color(0xFF1A1A1A)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFFBBBBBB)),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFDC2626))),
          focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: Color(0xFFDC2626), width: 1.5)),
        ),
      );
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final Color bg, color;
  final VoidCallback onTap;
  const _Btn(
      {required this.icon,
      required this.bg,
      required this.color,
      required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
              color: bg, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 18),
        ),
      );
}