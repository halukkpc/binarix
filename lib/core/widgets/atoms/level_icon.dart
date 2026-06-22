import 'package:flutter/material.dart';

import 'package:binarix/core/services/player_level_service.dart';

/// Seviye sembolünü gösterir — [LevelInfo.iconAssetPath]'teki özel tasarım
/// PNG'yi dener; dosya henüz hazırlanmadıysa (eksik asset) otomatik olarak
/// [LevelInfo.emoji]'ye döner. Tasarımlar tek tek tamamlandıkça hiçbir kod
/// değişikliği gerekmeden devreye girer.
class LevelIcon extends StatelessWidget {
  final LevelInfo level;
  final double    size;

  const LevelIcon({super.key, required this.level, required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      level.iconAssetPath,
      width:  size,
      height: size,
      errorBuilder: (context, error, stackTrace) =>
          Text(level.emoji, style: TextStyle(fontSize: size)),
    );
  }
}
