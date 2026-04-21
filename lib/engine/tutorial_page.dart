import 'package:flutter/material.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/text_styles.dart';

class TutorialPage extends StatelessWidget {
  const TutorialPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nasıl Oynanır?'),
        centerTitle: true,
        automaticallyImplyLeading: true, 
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionTitle('Temel Takuzu Kuralları'),
          _buildRuleCard(
            'K1: Eşit Sayıda Rakam',
            'Her satırda ve her sütunda eşit sayıda 0 ve 1 (veya mavi ve turuncu kare) bulunmalıdır.',
            Icons.balance_rounded,
            ColorTokens.primary,
          ),
          _buildRuleCard(
            'K2: İkili Kuralı',
            'Aynı renkten (veya sayıdan) en fazla iki tanesi yan yana veya alt alta gelebilir. Üçüncü bir benzer kare kural ihlalidir.',
            Icons.close_rounded,
            const Color(0xFFF5A623), // ColorTokens.cellError equivalent
          ),
          _buildRuleCard(
            'K3: Eşsizlik Kuralı',
            'Hiçbir satır veya sütun bir diğerinin tamamen aynısı olamaz. Her dizilim benzersiz olmalıdır.',
            Icons.fingerprint_rounded,
            Colors.blueGrey,
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Binarix+ Kısıtları'),
          _buildConstraintInfo(
            '=',
            'Eşit Kısıtı',
            'Bu sembolün ayırdığı iki hücre aynı değere sahip olmalıdır.',
            const Color(0xFF4CAF50), // ColorTokens._success
          ),
          _buildConstraintInfo(
            '×',
            'Farklı Kısıtı',
            'Bu sembolün ayırdığı iki hücre birbirinden farklı değerlere sahip olmalıdır.',
            Colors.deepPurpleAccent,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Text(
        title,
        style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildRuleCard(String title, String desc, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(desc),
      ),
    );
  }

  Widget _buildConstraintInfo(String symbol, String title, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(
            symbol,
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(desc, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}