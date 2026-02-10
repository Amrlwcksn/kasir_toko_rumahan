import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/product.dart';
import '../../core/providers/cashier_provider.dart';
import '../../core/providers/cash_provider.dart';
import '../../core/repositories/kasir_repository.dart';
import '../../shared/theme.dart';

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ProductRepository _productRepo = ProductRepository();
  List<Product> _searchResults = [];
  bool _isLoading = false;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _searchFocusNode.requestFocus();
  }

  Future<void> _searchProducts(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _isLoading = true);
    final results = await _productRepo.getAllProducts();
    setState(() {
      _searchResults = results
          .where(
            (p) =>
                p.name.toLowerCase().contains(query.toLowerCase()) ||
                p.code.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
      _isLoading = false;
    });
  }

  void _handleCheckout() {
    final provider = context.read<CashierProvider>();
    if (provider.cart.isNotEmpty) {
      _showCheckoutDialog(context, provider);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f12): _handleCheckout,
        const SingleActivator(LogicalKeyboardKey.f1): () =>
            _searchFocusNode.requestFocus(),
        const SingleActivator(LogicalKeyboardKey.f2): _showManualItemDialog,
      },
      child: Focus(
        autofocus: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Side: Metrics, Search, and Products
            Expanded(
              flex: 8,
              child: Container(
                color: AppTheme.backgroundColor,
                child: Column(
                  children: [
                    _buildMetricsHeader(),
                    _buildSearchBar(),
                    Expanded(child: _buildProductGrid()),
                  ],
                ),
              ),
            ),
            // Right Side: Cart Sidebar
            const VerticalDivider(width: 1),
            Expanded(
              flex: 4,
              child: Container(
                color: Colors.white,
                child: Column(
                  children: [
                    _buildCartHeader(),
                    Expanded(child: _buildCartList()),
                    _buildCartFooter(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsHeader() {
    return Consumer2<CashProvider, CashierProvider>(
      builder: (context, cashProvider, cashierProvider, child) {
        final now = DateTime.now();
        final dailyMutations = cashProvider.mutations.where((m) {
          return m.date.year == now.year &&
              m.date.month == now.month &&
              m.date.day == now.day;
        }).toList();

        final modal = dailyMutations
            .where((m) => m.category == 'MODAL')
            .fold(0, (sum, m) => sum + m.amount);
        final expense = dailyMutations
            .where((m) => m.type == 'OUT')
            .fold(0, (sum, m) => sum + m.amount);
        final manualIn = dailyMutations
            .where((m) => m.type == 'IN' && m.category == 'MANUAL')
            .fold(0, (sum, m) => sum + m.amount);
        final omzet = cashierProvider.todayRevenue;
        final cashInHand = modal + omzet + manualIn - expense;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Row(
            children: [
              _buildMetricCard(
                'OMZET HARI INI',
                omzet,
                Icons.trending_up_rounded,
                AppTheme.primaryColor,
              ),
              const SizedBox(width: 16),
              _buildMetricCard(
                'SALDO LACI',
                cashInHand,
                Icons.account_balance_wallet_rounded,
                AppTheme.secondaryColor,
              ),
              const Spacer(),
              _buildActionIconButton(
                Icons.settings_suggest_rounded,
                'Manajemen',
                () => _showCashManagementDialog(context),
              ),
              const SizedBox(width: 8),
              _buildActionIconButton(
                Icons.history_rounded,
                'Riwayat',
                () => _showCashHistoryDialog(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetricCard(
    String label,
    int amount,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  currencyFormatter.format(amount),
                  style: GoogleFonts.inter(
                    color: AppTheme.textMain,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionIconButton(
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: AppTheme.softShadow,
      ),
      child: IconButton(
        icon: Icon(icon, color: AppTheme.textMain, size: 20),
        tooltip: label,
        onPressed: onTap,
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(color: AppTheme.borderColor),
                boxShadow: AppTheme.softShadow,
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _searchProducts,
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  hintText: 'Cari Produk / Barcode...',
                  hintStyle: GoogleFonts.inter(color: AppTheme.textMuted),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppTheme.primaryColor,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: AppTheme.textMain,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _searchProducts('');
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: _showManualItemDialog,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text('MANUAL (F2)'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: _searchController.text.isEmpty
          ? _buildQuickActions()
          : _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _searchResults.isEmpty
          ? const Center(child: Text('Produk tidak ditemukan'))
          : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 0.85,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final product = _searchResults[index];
                return ProductTile(
                  product: product,
                  onTap: () {
                    context.read<CashierProvider>().addToCart(product);
                    _searchController.clear();
                    _searchProducts('');
                    _searchFocusNode.requestFocus();
                  },
                );
              },
            ),
    );
  }

  Widget _buildCartHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.shopping_basket_rounded,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 10),
          Text(
            'KERANJANG',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMain,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () => context.read<CashierProvider>().clearCart(),
            child: Text(
              'BERSIHKAN',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartList() {
    return Consumer<CashierProvider>(
      builder: (context, provider, child) {
        if (provider.cart.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 48,
                  color: Colors.grey[200],
                ),
                const SizedBox(height: 12),
                Text(
                  'Keranjang Kosong',
                  style: GoogleFonts.inter(color: AppTheme.textMuted),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          itemCount: provider.cart.length,
          itemBuilder: (context, index) {
            final item = provider.cart[index];
            return CartRow(item: item);
          },
        );
      },
    );
  }

  Widget _buildCartFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.borderColor)),
      ),
      child: Consumer<CashierProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TOTAL PEMBAYARAN',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  Text(
                    currencyFormatter.format(provider.totalAmount),
                    style: GoogleFonts.outfit(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.cart.isEmpty ? null : _handleCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    elevation: 0,
                  ),
                  child: Text(
                    'BAYAR SEKARANG (F12)',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context, CashierProvider provider) {
    final TextEditingController paymentController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'PEMBAYARAN',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TOTAL TAGIHAN:',
              style: GoogleFonts.inter(
                fontSize: 10,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              currencyFormatter.format(provider.totalAmount),
              style: GoogleFonts.outfit(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: paymentController,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
              decoration: const InputDecoration(
                labelText: 'TUNAI DITERIMA',
                prefixText: 'Rp ',
              ),
              onSubmitted: (value) => _processPayment(context, provider, value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () =>
                _processPayment(context, provider, paymentController.text),
            child: const Text('KONFIRMASI'),
          ),
        ],
      ),
    );
  }

  void _processPayment(
    BuildContext context,
    CashierProvider provider,
    String amountStr,
  ) async {
    final cleanAmount = amountStr.replaceAll(RegExp(r'[^0-9]'), '');
    final pay = int.tryParse(cleanAmount) ?? 0;
    if (pay < provider.totalAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Uang kurang!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final totalBeforeCheckout = provider.totalAmount;
    final invoiceNumber = await provider.checkout(pay, 'cash');
    if (invoiceNumber != null) {
      if (context.mounted) {
        context.read<CashProvider>().addSale(
          totalBeforeCheckout,
          invoiceNumber,
        );

        Navigator.pop(context);
        _showChangeDialog(context, pay - totalBeforeCheckout);
      }
    }
  }

  void _showChangeDialog(BuildContext context, int change) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'TRANSAKSI BERHASIL',
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'KEMBALIAN:',
              style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
            ),
            Text(
              currencyFormatter.format(change),
              style: GoogleFonts.inter(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _searchFocusNode.requestFocus();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
                child: const Text('TRANSAKSI BARU (ESC)'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCashManagementDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'MANAJEMEN KAS',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Consumer2<CashProvider, CashierProvider>(
          builder: (context, cashProvider, cashierProvider, child) {
            final now = DateTime.now();
            final dailyMutations = cashProvider.mutations.where((m) {
              return m.date.year == now.year &&
                  m.date.month == now.month &&
                  m.date.day == now.day;
            }).toList();

            final modal = dailyMutations
                .where((m) => m.category == 'MODAL')
                .fold(0, (sum, m) => sum + m.amount);
            final expense = dailyMutations
                .where((m) => m.type == 'OUT')
                .fold(0, (sum, m) => sum + m.amount);
            final manualIn = dailyMutations
                .where((m) => m.type == 'IN' && m.category == 'MANUAL')
                .fold(0, (sum, m) => sum + m.amount);
            final omzet = cashierProvider.todayRevenue;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    children: [
                      _buildSummaryRow('Modal Awal', modal, Colors.blue),
                      _buildSummaryRow('Total Penjualan', omzet, Colors.green),
                      if (manualIn > 0)
                        _buildSummaryRow(
                          'Pemasukan Lain',
                          manualIn,
                          Colors.teal,
                        ),
                      _buildSummaryRow(
                        'Total Pengeluaran',
                        expense,
                        Colors.red,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Divider(color: AppTheme.borderColor),
                      ),
                      _buildSummaryRow(
                        'UANG DI LACI',
                        modal + omzet + manualIn - expense,
                        AppTheme.textMain,
                        isBold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildManagementItem(
                  Icons.account_balance_wallet_rounded,
                  'Input Modal Awal',
                  'Uang laci saat ini',
                  Colors.blue,
                  () {
                    Navigator.pop(context);
                    _showMutationDialog(context, 'MODAL', 'IN');
                  },
                ),
                _buildManagementItem(
                  Icons.add_circle_outline_rounded,
                  'Pemasukan Manual',
                  'Uang masuk selain jualan',
                  Colors.green,
                  () {
                    Navigator.pop(context);
                    _showMutationDialog(context, 'MANUAL', 'IN');
                  },
                ),
                _buildManagementItem(
                  Icons.remove_circle_outline_rounded,
                  'Pengeluaran Manual',
                  'Beli es, bensin, dll',
                  Colors.red,
                  () {
                    Navigator.pop(context);
                    _showMutationDialog(context, 'EXPENSE', 'OUT');
                  },
                ),
                const Divider(height: 32),
                ListTile(
                  leading: const Icon(
                    Icons.delete_forever_rounded,
                    color: Colors.red,
                  ),
                  title: Text(
                    'Reset Semua Data',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmResetHistory(context);
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildManagementItem(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(subtitle, style: GoogleFonts.inter(fontSize: 12)),
      onTap: onTap,
    );
  }

  Widget _buildSummaryRow(
    String label,
    int amount,
    Color color, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: AppTheme.textMuted,
            ),
          ),
          Text(
            currencyFormatter.format(amount),
            style: GoogleFonts.shareTechMono(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? color : AppTheme.textMain,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmResetHistory(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('KONFIRMASI RESET'),
        content: const Text(
          'Hapus semua riwayat transaksi dan mutasi kas? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<CashierProvider>().resetHistory();
              if (context.mounted) {
                await context.read<CashProvider>().resetBalance();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data berhasil direset'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('HAPUS DATA'),
          ),
        ],
      ),
    );
  }

  void _showCashHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'RIWAYAT KAS HARI INI',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 500,
          height: 600,
          child: Consumer<CashProvider>(
            builder: (context, provider, child) {
              final now = DateTime.now();
              final mutations = provider.mutations.where((m) {
                return m.date.year == now.year &&
                    m.date.month == now.month &&
                    m.date.day == now.day;
              }).toList();
              if (mutations.isEmpty) {
                return const Center(child: Text('Belum ada riwayat kas'));
              }
              return ListView.separated(
                itemCount: mutations.length,
                separatorBuilder: (context, index) =>
                    const Divider(color: AppTheme.borderColor),
                itemBuilder: (context, index) {
                  final m = mutations[index];
                  final isOut = m.type == 'OUT';
                  return ListTile(
                    leading: Icon(
                      isOut
                          ? Icons.arrow_outward_rounded
                          : Icons.south_west_rounded,
                      color: isOut ? Colors.red : Colors.green,
                    ),
                    title: Text(
                      m.note,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(DateFormat('HH:mm').format(m.date)),
                    trailing: Text(
                      '${isOut ? '-' : '+'} ${currencyFormatter.format(m.amount)}',
                      style: GoogleFonts.shareTechMono(
                        fontWeight: FontWeight.bold,
                        color: isOut ? Colors.red : Colors.green,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('TUTUP'),
          ),
        ],
      ),
    );
  }

  void _showMutationDialog(BuildContext context, String category, String type) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          category == 'MODAL'
              ? 'INPUT MODAL'
              : type == 'IN'
              ? 'PEMASUKAN'
              : 'PENGELUARAN',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah',
                prefixText: 'Rp ',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Keterangan'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () async {
              final cleanAmount = amountController.text.replaceAll(
                RegExp(r'[^0-9]'),
                '',
              );
              final amount = int.tryParse(cleanAmount) ?? 0;
              if (amount <= 0) return;

              await context.read<CashProvider>().addMutation(
                amount: amount,
                type: type,
                category: category,
                note: noteController.text.isEmpty
                    ? category
                    : noteController.text,
              );

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('SIMPAN'),
          ),
        ],
      ),
    );
  }

  void _showManualItemDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'BARANG MANUAL',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nama Barang'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Satuan',
                prefixText: 'Rp ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () {
              final price =
                  int.tryParse(
                    priceController.text.replaceAll(RegExp(r'[^0-9]'), ''),
                  ) ??
                  0;
              if (nameController.text.isNotEmpty && price > 0) {
                final now = DateTime.now();
                context.read<CashierProvider>().addToCart(
                  Product(
                    code: 'MANUAL-${now.millisecondsSinceEpoch}',
                    name: nameController.text.trim(),
                    price: price,
                    stock: 0,
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('TAMBAH'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.qr_code_scanner_rounded,
          size: 80,
          color: AppTheme.primaryColor.withOpacity(0.1),
        ),
        const SizedBox(height: 16),
        Text(
          'SIAP MELAYANI',
          style: GoogleFonts.outfit(
            fontSize: 24,
            color: AppTheme.textMuted,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Scan barcode atau cari produk untuk memulai',
          style: GoogleFonts.inter(color: AppTheme.textMuted.withOpacity(0.7)),
        ),
      ],
    );
  }
}

class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductTile({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: AppTheme.softShadow,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.code,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  product.name,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppTheme.textMain,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    currencyFormatter.format(product.price),
                    style: GoogleFonts.inter(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  if (product.stock < 10)
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                      size: 16,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartRow extends StatelessWidget {
  final CashierCartItem item;

  const CartRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: AppTheme.textMain,
                      ),
                    ),
                    Text(
                      '${currencyFormatter.format(item.product.price)} / unit',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  color: Colors.red,
                  size: 18,
                ),
                onPressed: () => context.read<CashierProvider>().removeFromCart(
                  item.product.id,
                  manualCode: item.product.id == null
                      ? item.product.code
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                currencyFormatter.format(item.product.price * item.quantity),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const Spacer(),
              _buildQtyControl(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQtyControl(BuildContext context) {
    final provider = context.read<CashierProvider>();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            icon: Icons.remove,
            onTap: () => provider.updateQuantity(
              item.product.id,
              -1,
              manualCode: item.product.id == null ? item.product.code : null,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '${item.quantity}',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          _QtyButton(
            icon: Icons.add,
            onTap: () => provider.updateQuantity(
              item.product.id,
              1,
              manualCode: item.product.id == null ? item.product.code : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 14, color: AppTheme.primaryColor),
      ),
    );
  }
}
