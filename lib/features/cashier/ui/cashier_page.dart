import 'package:flutter/material.dart';

class CashierPage extends StatelessWidget {
  const CashierPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cashier'),
      ),
      body: const Center(
        child: Text(
          'Cashier Page Ready 🚀',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
