import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Fake payment history data for demonstration
    final List<Map<String, dynamic>> payments = [
      {'title': 'Тренировка: Кроссфит', 'date': '24 Февраля 2026', 'amount': '5500 ₸', 'status': 'Төленді'},
      {'title': 'Абонемент: FitnessPro Premium', 'date': '01 Марта 2026', 'amount': '2500 ₸', 'status': 'Төленді'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        title: const Text('Төлемдер тарихы'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: payments.isEmpty
          ? Center(
              child: Text(
                'Төлемдер табылмады',
                style: TextStyle(color: Colors.grey[500], fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: payments.length,
              itemBuilder: (context, index) {
                final payment = payments[index];
                return Card(
                  color: Colors.white.withOpacity(0.05),
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.green,
                      child: Icon(Icons.check, color: Colors.white),
                    ),
                    title: Text(
                      payment['title'],
                      style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${payment['date']} • ${payment['status']}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing: Text(
                      payment['amount'],
                      style: const TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
