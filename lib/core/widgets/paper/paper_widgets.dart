import 'package:flutter/material.dart';

import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/paper.dart';

/// Sayfa başlığı: dev, dar, büyük harf başlık + sağda mono bilgi satırları,
/// altında kalın çizgi. ("BINARIX  Sayı 341 / 7 Aralık Pzt")
class PaperMasthead extends StatelessWidget {
  final String title;
  final List<String> meta;
  final Widget? leading;
  final double size;

  /// Başlığın altında, çizginin üstünde gösterilen mono satır.
  final String? subtitle;

  const PaperMasthead({
    super.key,
    required this.title,
    this.meta = const [],
    this.leading,
    this.size = 50,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (leading != null) ...[leading!, const SizedBox(height: 8)],
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: Text(
                  title.toLocaleUpperCase(locale),
                  maxLines: 1,
                  style: PaperText.masthead(p.ink, size: size),
                ),
              ),
            ),
            if (meta.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final m in meta)
                      Text(m, style: PaperText.monoStyle(p.muted, size: 12)),
                  ],
                ),
              ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: PaperText.monoStyle(p.muted, size: 12.5)),
        ],
        const SizedBox(height: 10),
        PaperRule(color: p.ink),
      ],
    );
  }
}

extension on String {
  /// Türkçe'de "i" → "İ" dönüşümünü doğru yapan büyük harf.
  String toLocaleUpperCase(String tag) {
    if (tag.startsWith('tr')) {
      return replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
    }
    return toUpperCase();
  }
}

/// Yatay kalın çizgi.
class PaperRule extends StatelessWidget {
  final double thickness;
  final Color? color;
  const PaperRule({super.key, this.thickness = PaperMetrics.rule, this.color});

  @override
  Widget build(BuildContext context) => Container(
    height: thickness,
    color: color ?? PaperPalette.of(context).ink,
  );
}

/// Bölüm etiketi: küçük mono yazı + altında kalın çizgi ("Oyun", "Görünüm").
class PaperSectionLabel extends StatelessWidget {
  final String label;
  const PaperSectionLabel(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: PaperText.monoStyle(
            p.muted,
            size: 12,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        PaperRule(color: p.ink),
      ],
    );
  }
}

/// Dokunulduğunda hafif bastırılan, ses + haptik veren sarmalayıcı.
class PaperTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool sound;
  const PaperTap({
    super.key,
    required this.child,
    this.onTap,
    this.sound = true,
  });

  @override
  State<PaperTap> createState() => _PaperTapState();
}

class _PaperTapState extends State<PaperTap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _down = false);
                HapticService.instance.selectionClick();
                if (widget.sound) AudioService.instance.playButtonClick();
                widget.onTap!();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 90),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Büyük siyah buton — "Başla →", "Şimdi çöz →".
class PaperButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final IconData? trailingIcon;
  final double height;
  final bool center;

  const PaperButton({
    super.key,
    required this.label,
    this.onTap,
    this.filled = true,
    this.trailingIcon = Icons.arrow_forward,
    this.height = 46,
    this.center = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final enabled = onTap != null;
    final fg = filled ? p.onInk : (enabled ? p.ink : p.faint);
    final bg = filled ? (enabled ? p.ink : p.faint) : Colors.transparent;
    return PaperTap(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: PaperMetrics.br,
          border: filled
              ? null
              : Border.all(
                  color: enabled ? p.ink : p.faint,
                  width: PaperMetrics.border,
                ),
        ),
        child: Row(
          mainAxisAlignment: center
              ? MainAxisAlignment.center
              : MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PaperText.strong(fg, size: 16),
              ),
            ),
            if (trailingIcon != null) ...[
              SizedBox(width: center ? 10 : 8),
              Icon(trailingIcon, color: fg, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kare, kalın kenarlı ikon butonu ("+", "‹", "›").
class PaperSquareButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final String? semanticLabel;

  const PaperSquareButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 44,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final c = onTap != null ? p.ink : p.faint;
    return PaperTap(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: PaperMetrics.br,
          border: Border.all(color: c, width: PaperMetrics.border),
        ),
        child: Icon(
          icon,
          color: c,
          size: size * 0.42,
          semanticLabel: semanticLabel,
        ),
      ),
    );
  }
}

/// Kalın çerçeveli kart ("Yeni oyun" kutusu).
class PaperCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;

  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 12, 12),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: PaperMetrics.br,
        border: Border.all(color: p.ink, width: PaperMetrics.border),
      ),
      child: child,
    );
    return onTap == null ? box : PaperTap(onTap: onTap, child: box);
  }
}

/// Kare başparmaklı anahtar — açıkken siyah zemin + krem kare sağda,
/// kapalıyken krem zemin + siyah kare solda.
class PaperSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const PaperSwitch({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: onChanged == null
            ? null
            : () {
                HapticService.instance.selectionClick();
                onChanged!(!value);
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 52,
          height: 30,
          padding: const EdgeInsets.all(3.5),
          decoration: BoxDecoration(
            color: value ? p.ink : p.cell,
            borderRadius: PaperMetrics.br,
            border: Border.all(color: p.ink, width: PaperMetrics.border),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: value ? p.onInk : p.ink,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ayar satırı: kalın başlık + açıklama + sağda kontrol, altında ince çizgi.
class PaperSettingRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool divider;

  const PaperSettingRow({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.divider = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: PaperText.strong(p.ink, size: 17)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: PaperText.text(p.muted, size: 12.5, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 16), trailing!],
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        onTap == null ? row : PaperTap(onTap: onTap, child: row),
        if (divider) Container(height: 1, color: p.ink),
      ],
    );
  }
}

/// Kalın çerçeveli bölmeli seçici ("Adaçayı | Kâğıt | Lavanta").
///
/// [columns] verilirse seçenekler tek çerçeve içinde bu kadar sütunlu
/// satırlara bölünür; satırlar ince bir çizgiyle ayrılır.
class PaperSegmented<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final ValueChanged<T> onChanged;
  final Widget Function(BuildContext context, T value, bool selected) builder;

  /// Tek satırın yüksekliği.
  final double height;
  final int? columns;

  const PaperSegmented({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.builder,
    this.height = 46,
    this.columns,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final cols = columns ?? values.length;
    final rows = <List<T>>[
      for (var i = 0; i < values.length; i += cols)
        values.sublist(i, (i + cols).clamp(0, values.length)),
    ];
    return Container(
      decoration: BoxDecoration(
        color: p.cell,
        borderRadius: PaperMetrics.br,
        border: Border.all(color: p.ink, width: PaperMetrics.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PaperMetrics.radius - 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) Container(height: 1, color: p.ink),
              SizedBox(
                height: height,
                child: Row(
                  children: [
                    for (final v in rows[r])
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (v == selected) return;
                            HapticService.instance.selectionClick();
                            onChanged(v);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            color: v == selected ? p.ink : Colors.transparent,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: builder(context, v, v == selected),
                          ),
                        ),
                      ),
                    // Son satır eksikse hizayı koru.
                    for (var k = rows[r].length; k < cols; k++) const Spacer(),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Segment etiketi için yardımcı stil.
TextStyle paperSegmentLabel(BuildContext context, bool selected) {
  final p = PaperPalette.of(context);
  return PaperText.strong(selected ? p.onInk : p.ink, size: 14);
}
