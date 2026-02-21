import 'package:consult/src/pages/complete_profile_screen.dart';
import 'package:consult/src/pages/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:consult/src/utils/helper.dart';

class ActivatePage extends StatelessWidget {
  const ActivatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFE),
      appBar: AppBar(
        title: const Text(
          'Activate Premium', 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black), 
          onPressed: () => pushReplacement(context, const Dashboard())
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _buildHeroCard(),
            const SizedBox(height: 32),
            const Text(
              "Select Payment Method", 
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))
            ),
            const SizedBox(height: 16),
            _buildPaymentTile(Icons.apple, "Apple Pay", "One-tap activation", true),
            _buildPaymentTile(Icons.credit_card_rounded, "Credit Card", "Ends in **** 8892", false),
            const SizedBox(height: 32),
            _buildSummarySection(),
            const SizedBox(height: 40),
            _buildActionButton(context),
            const SizedBox(height: 20),
            _buildTrustFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F46E5).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome, color: Colors.white, size: 32),
          SizedBox(height: 16),
          Text(
            "Lifetime Access",
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            "Unlock all pro features, Get Specific Jobs, and priority support forever.",
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTile(IconData icon, String title, String subtitle, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? const Color(0xFF4F46E5) : Colors.grey.shade200,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF4F46E5).withOpacity(0.1) : Colors.grey.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: isSelected ? const Color(0xFF4F46E5) : Colors.grey),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
            ],
          ),
          const Spacer(),
          Radio(
            value: isSelected,
            groupValue: true,
            activeColor: const Color(0xFF4F46E5),
            onChanged: (val) {},
          )
        ],
      ),
    );
  }

  Widget _buildSummarySection() {

    final String formattedTotal = NumberFormat.currency(
    symbol: '₦', 
    decimalDigits: 0
  ).format(5000);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child:  Column(
        children: [
          _summaryRow("One-time payment", formattedTotal),
        const Divider(height: 24),
        _summaryRow("Total", formattedTotal, isBold: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String amount, {bool isBold = false}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: TextStyle(color: isBold ? Colors.black : Colors.grey, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
      Text(amount, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isBold ? 18 : 14, color: isBold ? const Color(0xFF4F46E5) : Colors.black)),
    ],
  );
}

  Widget _buildActionButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ElevatedButton(
        onPressed: () => pushReplacement(context, const CompleteProfileScreen()),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
        child: const Text(
          "Confirm & Activate", 
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
        ),
      ),
    );
  }

  Widget _buildTrustFooter() {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline, size: 14, color: Colors.grey),
          SizedBox(width: 4),
          Text(
            "Secured by SSL Encryption", 
            style: TextStyle(color: Colors.grey, fontSize: 12)
          ),
        ],
      ),
    );
  }
}