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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Header & Search
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      onChanged: _searchProducts,
                      decoration: InputDecoration(
                        hintText: 'Cari Produk (F1) / Scan Barcode...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _searchProducts('');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Revenue Display
                  Flexible(
                    flex: 1,
                    child: Container(
                      height: 70,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        border: Border.all(color: AppTheme.primaryColor),
                        borderRadius: BorderRadius.circular(0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.trending_up,
                                size: 12,
                                color: AppTheme.textMuted,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'OMZET (TOTAL JUAL)',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Consumer<CashierProvider>(
                              builder: (context, provider, child) {
                                return Text(
                                  currencyFormatter.format(
                                    provider.todayRevenue,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                    fontFamily: 'Courier',
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Cash Balance Display
                  Flexible(
                    flex: 1,
                    child: Container(
                      height: 70,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FFF4),
                        border: Border.all(color: Colors.green.shade700),
                        borderRadius: BorderRadius.circular(0),
                      ),
                      child: InkWell(
                        onTap: () => _showCashManagementDialog(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.account_balance_wallet,
                                    size: 12,
                                    color: Colors.green.shade700,
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    'UANG DI LACI',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Consumer<CashProvider>(
                                  builder: (context, provider, child) {
                                    return Text(
                                      currencyFormatter.format(
                                        provider.balance,
                                      ),
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade900,
                                        fontFamily: 'Courier',
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Manual Item Button
                  SizedBox(
                    height: 70,
                    child: ElevatedButton.icon(
                      onPressed: _showManualItemDialog,
                      icon: const Icon(Icons.add_shopping_cart, size: 20),
                      label: const Text('MANUAL (F2)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: const RoundedRectangleBorder(
                          side: BorderSide(color: AppTheme.primaryColor),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Total Amount Display
                  Flexible(
                    flex: 2,
                    child: Container(
                      height: 70,
                      constraints: const BoxConstraints(minWidth: 150),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF102027),
                        borderRadius: BorderRadius.circular(0),
                        border: Border.all(
                          color: const Color(0xFF90A4AE),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(2, 2),
                          ),
                        ],
                      ),
                      child: Consumer<CashierProvider>(
                        builder: (context, provider, child) {
                          return Text(
                            currencyFormatter.format(provider.totalAmount),
                            style: GoogleFonts.shareTechMono(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: const Color(
                                0xFF00E676,
                              ), // Bright Neo Green
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Section: Product Grid
                    Expanded(
                      flex: 3,
                      child: _searchController.text.isEmpty
                          ? _buildQuickActions()
                          : _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _searchResults.isEmpty
                          ? const Center(child: Text('Produk tidak ditemukan'))
                          : GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    childAspectRatio: 1.4,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                              itemCount: _searchResults.length,
                              itemBuilder: (context, index) {
                                final product = _searchResults[index];
                                return ProductTile(
                                  product: product,
                                  onTap: () {
                                    context.read<CashierProvider>().addToCart(
                                      product,
                                    );
                                    _searchController.clear();
                                    _searchProducts('');
                                    _searchFocusNode.requestFocus();
                                  },
                                );
                              },
                            ),
                    ),
                    const SizedBox(width: 16),
                    // Right Section: Cart Table
                    Expanded(
                      flex: 4,
                      child: Card(
                        child: Column(
                          children: [
                            _buildCartHeader(),
                            Expanded(
                              child: Consumer<CashierProvider>(
                                builder: (context, provider, child) {
                                  return ListView.separated(
                                    itemCount: provider.cart.length,
                                    separatorBuilder: (context, index) =>
                                        const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final item = provider.cart[index];
                                      return CartRow(item: item);
                                    },
                                  );
                                },
                              ),
                            ),
                            _buildCartFooter(context),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.shopping_basket_outlined,
          size: 80,
          color: Color(0xFFE2E8F0),
        ),
        const SizedBox(height: 16),
        Text(
          'MENUNGGU SCAN...',
          style: GoogleFonts.outfit(
            fontSize: 24,
            color: AppTheme.textMuted,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildCartHeader() {
    return Container(
      color: AppTheme.primaryColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: const Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              'NAMA BARANG',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              'QTY',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'HARGA',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'TOTAL',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildCartFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          Consumer<CashierProvider>(
            builder: (context, provider, child) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TOTAL ITEM: ${provider.cart.length}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ElevatedButton(
                    onPressed: provider.cart.isEmpty ? null : _handleCheckout,
                    child: const Text('BAYAR (F12)'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context, CashierProvider provider) {
    final TextEditingController paymentController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('PROSES PEMBAYARAN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total yang harus dibayar:'),
            Text(
              currencyFormatter.format(provider.totalAmount),
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: paymentController,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                labelText: 'UANG TUNAI',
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
    // Clean input from non-numeric characters (except digits)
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
        // Record cash mutation for sale
        context.read<CashProvider>().addSale(
          totalBeforeCheckout,
          invoiceNumber,
        );

        Navigator.pop(context); // Close checkout dialog
        _showChangeDialog(context, pay - totalBeforeCheckout);
      }
    }
  }

  void _showChangeDialog(BuildContext context, int change) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.accentColor,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'KEMBALIAN',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              currencyFormatter.format(change),
              style: const TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _searchFocusNode.requestFocus();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.accentColor,
              ),
              child: const Text('TRANSAKSI BARU (ESC)'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    int amount,
    Color color, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            currencyFormatter.format(amount),
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
              fontFamily: 'Courier',
            ),
          ),
        ],
      ),
    );
  }

  void _showCashManagementDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('MANAJEMEN KAS'),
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
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.grey.shade300),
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
                      const Divider(),
                      _buildSummaryRow(
                        'UANG DI LACI',
                        modal + omzet + manualIn - expense,
                        Colors.black,
                        isBold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(
                    Icons.account_balance_wallet,
                    color: Colors.blue,
                  ),
                  title: const Text('Input Modal Awal'),
                  subtitle: const Text('Uang laci saat ini'),
                  onTap: () {
                    Navigator.pop(context);
                    _showMutationDialog(context, 'MODAL', 'IN');
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.green,
                  ),
                  title: const Text('Pemasukan Manual'),
                  subtitle: const Text('Uang masuk selain jualan'),
                  onTap: () {
                    Navigator.pop(context);
                    _showMutationDialog(context, 'MANUAL', 'IN');
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.remove_circle_outline,
                    color: Colors.red,
                  ),
                  title: const Text('Pengeluaran Manual'),
                  subtitle: const Text('Beli es, bensin, dll'),
                  onTap: () {
                    Navigator.pop(context);
                    _showMutationDialog(context, 'EXPENSE', 'OUT');
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.history, color: Colors.orange),
                  title: const Text('Lihat Riwayat Kas'),
                  subtitle: const Text('Daftar uang masuk/keluar'),
                  onTap: () {
                    Navigator.pop(context);
                    _showCashHistoryDialog(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text('Hapus Semua Riwayat'),
                  subtitle: const Text('Reset jualan & kas (Hati-hati)'),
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

  void _confirmResetHistory(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('KONFIRMASI RESET'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus SEMUA riwayat transaksi dan mutasi kas? Data yang dihapus tidak bisa dikembalikan.',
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
                      content: Text('Semua data berhasil direset!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'YA, HAPUS SEMUA',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showCashHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('RIWAYAT KAS'),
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
                return const Center(
                  child: Text('Belum ada data kas hari ini.'),
                );
              }
              return ListView.separated(
                itemCount: mutations.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final m = mutations[index];
                  final isOut = m.type == 'OUT';
                  return ListTile(
                    leading: Icon(
                      isOut ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isOut ? Colors.red : Colors.green,
                    ),
                    title: Text(m.note),
                    subtitle: Text(
                      DateFormat('HH:mm - dd/MM/y').format(m.date),
                    ),
                    trailing: Text(
                      '${isOut ? '-' : '+'} ${currencyFormatter.format(m.amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isOut ? Colors.red : Colors.green,
                        fontFamily: 'Courier',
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
              ? 'INPUT MODAL AWAL'
              : type == 'IN'
              ? 'PEMASUKAN MANUAL'
              : 'PENGELUARAN MANUAL',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Uang',
                prefixText: 'Rp ',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Catatan/Keterangan',
                hintText: 'Misal: Beli Es Batu',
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
            onPressed: () async {
              try {
                // Clean input from non-numeric characters (except digits)
                final cleanAmount = amountController.text.replaceAll(
                  RegExp(r'[^0-9]'),
                  '',
                );
                final amount = int.tryParse(cleanAmount) ?? 0;
                final note = noteController.text.trim();

                if (amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Jumlah uang harus diisi!')),
                  );
                  return;
                }

                await context.read<CashProvider>().addMutation(
                  amount: amount,
                  type: type,
                  category: category,
                  note: note.isEmpty ? category : note,
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Berhasil disimpan!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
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
        title: const Text('TAMBAH BARANG MANUAL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nama Barang',
                hintText: 'Contoh: Kopi Seduh',
              ),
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
              final name = nameController.text.trim();
              final cleanPrice = priceController.text.replaceAll(
                RegExp(r'[^0-9]'),
                '',
              );
              final price = int.tryParse(cleanPrice) ?? 0;
              if (name.isNotEmpty && price > 0) {
                final now = DateTime.now();
                final manualProduct = Product(
                  code: 'MANUAL-${now.millisecondsSinceEpoch}',
                  name: name,
                  price: price,
                  stock: 0,
                  createdAt: now,
                  updatedAt: now,
                );
                context.read<CashierProvider>().addToCart(manualProduct);
                Navigator.pop(context);
              }
            },
            child: const Text('TAMBAH KE KERANJANG'),
          ),
        ],
      ),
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

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              product.code,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currencyFormatter.format(product.price),
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const Icon(
                  Icons.add_circle,
                  color: AppTheme.primaryColor,
                  size: 24,
                ),
              ],
            ),
          ],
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
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  item.product.code,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    size: 20,
                    color: Colors.grey,
                  ),
                  onPressed: () =>
                      context.read<CashierProvider>().updateQuantity(
                        item.product.id ?? -1,
                        -1,
                        manualCode: item.product.id == null
                            ? item.product.code
                            : null,
                      ),
                ),
                Text(
                  '${item.quantity}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.add_circle_outline,
                    size: 20,
                    color: Colors.green,
                  ),
                  onPressed: () =>
                      context.read<CashierProvider>().updateQuantity(
                        item.product.id ?? -1,
                        1,
                        manualCode: item.product.id == null
                            ? item.product.code
                            : null,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              currencyFormatter.format(item.product.price),
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              currencyFormatter.format(item.subtotal),
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            width: 40,
            child: IconButton(
              icon: const Icon(
                Icons.delete_outline,
                size: 20,
                color: Colors.red,
              ),
              onPressed: () => context.read<CashierProvider>().removeFromCart(
                item.product.id,
                manualCode: item.product.id == null ? item.product.code : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
