import 'package:flutter/material.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';

class StorePage extends StatelessWidget {
  const StorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BinarixScaffold(
      title: 'Mağaza',
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: ColorTokens.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: Spacing.md),
            Text(
              'Yakında',
              style: AppTextStyles.titleMedium.copyWith(
                color: ColorTokens.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
