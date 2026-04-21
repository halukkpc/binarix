import 'package:flutter/material.dart';

import 'package:binarix/core/painters/felt_painter.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';

/// Geçici buton stili karşılaştırma sayfası.
/// 10 farklı görsel efekt — renk ve şekil sabittir.
class DenemePage extends StatelessWidget {
  const DenemePage({super.key});

  @override
  Widget build(BuildContext context) {
    const styles = _ButtonStyle.values;

    return BinarixScaffold(
      title: 'Deneme',
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.lg,
        ),
        itemCount: styles.length,
        separatorBuilder: (_, __) => const SizedBox(height: Spacing.lg),
        itemBuilder: (context, i) => _ButtonShowcase(style: styles[i]),
      ),
    );
  }
}

// ── Stil enum ────────────────────────────────────────────────────────────────

enum _ButtonStyle {
  keceDoku('1 · Keçe Doku'),
  duzFlat('2 · Düz Flat'),
  derinGolge('3 · Derin Gölge'),
  ucBoyutlu('4 · 3D Kabartma'),
  camGlossy('5 · Cam / Glossy'),
  neonGlow('6 · Neon Glow'),
  outline('7 · Outline'),
  neumorphic('8 · Neumorphic'),
  gradient('9 · Gradient'),
  innerShadow('10 · Inner Shadow');

  final String label;
  const _ButtonStyle(this.label);
}

// ── Showcase satırı ─────────────────────────────────────────────────────────

class _ButtonShowcase extends StatelessWidget {
  final _ButtonStyle style;
  const _ButtonShowcase({required this.style});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          style.label,
          style: AppTextStyles.labelLarge.copyWith(
            color: ColorTokens.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        _DenemeButton(style: style),
      ],
    );
  }
}

// ── Ana buton widget'ı ──────────────────────────────────────────────────────

class _DenemeButton extends StatefulWidget {
  final _ButtonStyle style;
  const _DenemeButton({required this.style});

  @override
  State<_DenemeButton> createState() => _DenemeButtonState();
}

class _DenemeButtonState extends State<_DenemeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) => _ctrl.reverse(),
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: _buildButton(widget.style),
      ),
    );
  }

  Widget _buildButton(_ButtonStyle style) {
    switch (style) {
      case _ButtonStyle.keceDoku:
        return _KeceDokuButton();
      case _ButtonStyle.duzFlat:
        return _FlatButton();
      case _ButtonStyle.derinGolge:
        return _DeepShadowButton();
      case _ButtonStyle.ucBoyutlu:
        return _ThreeDButton();
      case _ButtonStyle.camGlossy:
        return _GlossyButton();
      case _ButtonStyle.neonGlow:
        return _NeonGlowButton();
      case _ButtonStyle.outline:
        return _OutlineButton();
      case _ButtonStyle.neumorphic:
        return _NeumorphicButton();
      case _ButtonStyle.gradient:
        return _GradientButton();
      case _ButtonStyle.innerShadow:
        return _InnerShadowButton();
    }
  }
}

// ── Paylaşılan sabitler ──────────────────────────────────────────────────────

const _kHeight = 52.0;
const _kRadius = Spacing.radiusMd; // 12dp
final _kBorderRadius = BorderRadius.circular(_kRadius);
const _kLabel = 'DENEME';
const _kPrimary = ColorTokens.primary;         // #5F91B8
const _kPrimaryLight = ColorTokens.primaryLight; // #BAD9F1
const _kPrimaryDark = ColorTokens.primaryDark;  // #4A8EC4
const _kOnPrimary = ColorTokens.onPrimary;      // #FFFFFF

Widget _baseText({Color color = _kOnPrimary}) => Text(
      _kLabel,
      style: AppTextStyles.labelLarge.copyWith(color: color),
    );

// ── 1. Keçe Doku ─────────────────────────────────────────────────────────────

class _KeceDokuButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kHeight,
      decoration: BoxDecoration(
        borderRadius: _kBorderRadius,
        boxShadow: [
          BoxShadow(
            color: _kPrimary.withValues(alpha: 0.44),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _kBorderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(
              painter: FeltPainter(
                color: _kPrimary,
                intensity: 0.7,
                seed: 42,
              ),
            ),
            Center(child: _baseText()),
          ],
        ),
      ),
    );
  }
}

// ── 2. Düz Flat ──────────────────────────────────────────────────────────────

class _FlatButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kHeight,
      decoration: BoxDecoration(
        color: _kPrimary,
        borderRadius: _kBorderRadius,
      ),
      alignment: Alignment.center,
      child: _baseText(),
    );
  }
}

// ── 3. Derin Gölge ───────────────────────────────────────────────────────────

class _DeepShadowButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kHeight,
      decoration: BoxDecoration(
        color: _kPrimary,
        borderRadius: _kBorderRadius,
        boxShadow: [
          BoxShadow(
            color: _kPrimary.withValues(alpha: 0.55),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: _baseText(),
    );
  }
}

// ── 4. 3D Kabartma ───────────────────────────────────────────────────────────
// Alt kenarda koyu "kama" + üst kenarda ince beyaz highlight

class _ThreeDButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _kHeight + 4, // alt kama için ekstra yükseklik
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Alt kama (koyu)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: _kPrimaryDark,
                borderRadius: _kBorderRadius,
              ),
            ),
          ),
          // Üst yüzey
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _kHeight,
            child: Container(
              decoration: BoxDecoration(
                color: _kPrimary,
                borderRadius: _kBorderRadius,
                border: const Border(
                  top: BorderSide(
                    color: Color(0x55FFFFFF), // ince beyaz highlight
                    width: 1.5,
                  ),
                ),
              ),
              alignment: Alignment.center,
              child: _baseText(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 5. Cam / Glossy ──────────────────────────────────────────────────────────

class _GlossyButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kHeight,
      decoration: BoxDecoration(
        color: _kPrimary,
        borderRadius: _kBorderRadius,
        boxShadow: [
          BoxShadow(
            color: _kPrimary.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _kBorderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Üst yarı cam parlaması
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                height: _kHeight * 0.5,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x55FFFFFF),
                      Color(0x00FFFFFF),
                    ],
                  ),
                ),
              ),
            ),
            Center(child: _baseText()),
          ],
        ),
      ),
    );
  }
}

// ── 6. Neon Glow ─────────────────────────────────────────────────────────────

class _NeonGlowButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kHeight,
      decoration: BoxDecoration(
        color: _kPrimary,
        borderRadius: _kBorderRadius,
        boxShadow: [
          // Geniş dış hale
          BoxShadow(
            color: _kPrimary.withValues(alpha: 0.60),
            blurRadius: 18,
            spreadRadius: 4,
            offset: Offset.zero,
          ),
          // Yakın parlak çekirdek
          BoxShadow(
            color: _kPrimaryLight.withValues(alpha: 0.45),
            blurRadius: 6,
            spreadRadius: 1,
            offset: Offset.zero,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: _baseText(),
    );
  }
}

// ── 7. Outline ───────────────────────────────────────────────────────────────

class _OutlineButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kHeight,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: _kBorderRadius,
        border: Border.all(color: _kPrimary, width: 2),
      ),
      alignment: Alignment.center,
      child: _baseText(color: _kPrimary),
    );
  }
}

// ── 8. Neumorphic ─────────────────────────────────────────────────────────────
// Açık arka plan + çift gölge (koyu sağ-alt, beyaz sol-üst)

class _NeumorphicButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Neumorphic buton arka planı mevcut scaffold arka planıyla (F2F3F5) uyumlu olmalı
    const bgColor = ColorTokens.background;
    return Container(
      height: _kHeight,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: _kBorderRadius,
        boxShadow: const [
          // Koyu gölge (sağ-alt)
          BoxShadow(
            color: Color(0xFFCBCDD4),
            blurRadius: 10,
            offset: Offset(5, 5),
          ),
          // Beyaz ışık (sol-üst)
          BoxShadow(
            color: Color(0xFFFFFFFF),
            blurRadius: 10,
            offset: Offset(-5, -5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: _baseText(color: _kPrimary),
    );
  }
}

// ── 9. Gradient ──────────────────────────────────────────────────────────────

class _GradientButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kHeight,
      decoration: BoxDecoration(
        borderRadius: _kBorderRadius,
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [_kPrimaryLight, _kPrimary, _kPrimaryDark],
          stops: [0.0, 0.5, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: _kPrimary.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: _baseText(),
    );
  }
}

// ── 10. Inner Shadow (Sunken) ────────────────────────────────────────────────
// Yüzey üstten koyulaşan overlay ile "basılmış" his

class _InnerShadowButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kHeight,
      decoration: BoxDecoration(
        color: _kPrimary,
        borderRadius: _kBorderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _kBorderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // İç gölge: üstten aşağıya doğru kararan overlay
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x44000000), // üst — koyu
                    Color(0x00000000), // orta — şeffaf
                    Color(0x22FFFFFF), // alt — hafif aydınlık
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),
            Center(child: _baseText()),
          ],
        ),
      ),
    );
  }
}
