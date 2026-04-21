import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Üst ve Orta Kısım: Logo ve Zorluk Seçimi
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Binarix',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 40),
                  // Zorluk Grubu (Difficulty Group)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(child: _buildDifficultyButton(context, 'Başlangıç\nKolay')),
                            const SizedBox(width: 16),
                            Expanded(child: _buildDifficultyButton(context, 'Orta\nSeviye')),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildDifficultyButton(context, 'Zor\nSeviye')),
                            const SizedBox(width: 16),
                            Expanded(child: _buildDifficultyButton(context, 'Uzman\nZorlu')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Alt Kısım: Oyna Butonu (Alt menünün hemen üzerinde)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    // Seçilen zorluğa göre oyunu başlat
                  },
                  child: const Text(
                    'OYNA',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyButton(BuildContext context, String label) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(120, 70), // Genişlik 120, Min Yükseklik 70
        padding: const EdgeInsets.all(8),
      ),
      onPressed: () {
        // Seçilen zorluğa göre oyunu başlat
      },
      child: Text(
        label,
        textAlign: TextAlign.center, // Metni buton içinde ortalar
        style: const TextStyle(height: 1.2),
      ),
    );
  }
}