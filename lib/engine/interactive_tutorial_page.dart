import 'package:flutter/material.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/text_styles.dart';

class InteractiveTutorialPage extends StatefulWidget {
  const InteractiveTutorialPage({super.key});

  @override
  State<InteractiveTutorialPage> createState() => _InteractiveTutorialPageState();
}

class _InteractiveTutorialPageState extends State<InteractiveTutorialPage> {
  int _step = 0;
  String _message = "Takuzu öğrenmeye hoş geldin! Hadi başlayalım.";
  bool _showSuccess = false;

  // Step 1: İkili Kuralı (1, 1, ?) -> 0 gelmeli
  // Step 2: Eşitlik Kuralı (0, 1, 0, ?) -> 1 gelmeli
  // Step 3: Eşsizlik Kuralı (Üst satır: 1010, Alt satır: 101?) -> 0 gelmeli

  void _handleCellTap(int value) {
    setState(() {
      if (_step == 0) {
        if (value == 0) {
          _step = 1;
          _message = "Harika! İkili Kuralı: 3 tane aynı rakam yan yana gelemez. Şimdi Eşitlik Kuralı'nı dene.";
          _showSuccess = true;
        } else {
          _message = "Dikkat! 1-1-1 yan yana gelemez. Buraya '0' koymalısın.";
          _showSuccess = false;
        }
      } else if (_step == 1) {
        if (value == 1) {
          _step = 2;
          _message = "Süper! Eşitlik Kuralı: Satırda 2 adet 0 ve 2 adet 1 olmalı. Son kural: Eşsizlik.";
          _showSuccess = true;
        } else {
          _message = "Hata! Satırda zaten iki tane '0' var. Dengeyi sağlamak için '1' koymalısın.";
          _showSuccess = false;
        }
      } else if (_step == 2) {
        if (value == 0) {
          _step = 3;
          _message = "Tebrikler! Eşsizlik Kuralı: Eğer '1' koysaydın üst satırla aynı olurdu. Artık hazırsın!";
          _showSuccess = true;
        } else {
          _message = "Olmaz! Eğer '1' koyarsan üst satırın aynısı olur. Her satır benzersiz olmalı.";
          _showSuccess = false;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Takuzu Deneme")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildProgressIndicator(),
            const SizedBox(height: 40),
            Text(
              _message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(
                color: _showSuccess ? Colors.green : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 40),
            _buildGameArea(),
            const SizedBox(height: 60),
            if (_step < 3) _buildControls(),
            if (_step == 3)
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Oyuna Başla"),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return Container(
          width: 40,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: index <= _step ? ColorTokens.primary : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildGameArea() {
    if (_step == 0) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _staticCell("1"),
          _staticCell("1"),
          _emptyCell(),
        ],
      );
    } else if (_step == 1) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _staticCell("0"),
          _staticCell("1"),
          _staticCell("0"),
          _emptyCell(),
        ],
      );
    } else {
      return Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _staticCell("1"), _staticCell("0"), _staticCell("1"), _staticCell("1")
          ]),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _staticCell("1"), _staticCell("0"), _staticCell("1"), _emptyCell()
          ]),
        ],
      );
    }
  }

  Widget _staticCell(String val) {
    return Container(
      width: 50,
      height: 50,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: val == "0" ? Colors.blue.shade100 : Colors.orange.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
      ),
      child: Center(child: Text(val, style: AppTextStyles.titleLarge)),
    );
  }

  Widget _emptyCell() {
    return Container(
      width: 50,
      height: 50,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ColorTokens.primary, width: 2),
      ),
      child: const Center(child: Icon(Icons.help_outline, color: ColorTokens.primary)),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _controlButton(0, Colors.blue),
        _controlButton(1, Colors.orange),
      ],
    );
  }

  Widget _controlButton(int val, Color color) {
    return InkWell(
      onTap: () => _handleCellTap(val),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Text(val.toString(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
      ),
    );
  }
}