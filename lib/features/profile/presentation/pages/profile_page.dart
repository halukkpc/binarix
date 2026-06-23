import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/services/player_level_service.dart';
import 'package:binarix/core/sync/sync_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/level_icon.dart';
import 'package:binarix/features/auth/domain/entities/app_user.dart';
import 'package:binarix/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:binarix/features/auth/presentation/cubit/auth_state.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _syncing = false;

  Future<void> _sync(String uid) async {
    setState(() => _syncing = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      await di.sl<SyncService>().sync(uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.profileSyncSuccess),
          behavior: SnackBarBehavior.floating,
          backgroundColor: ColorTokens.successColor,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.profileSyncFailed),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n        = AppLocalizations.of(context)!;
    final prefs       = di.sl<SharedPreferences>();
    final totalSolved = prefs.getInt('ach_total_solved') ?? 0;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            final user = authState is AuthAuthenticated ? authState.user : null;
            return ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.lg,
                vertical: Spacing.xl,
              ),
              children: [
                _HeroCard(user: user),
                const SizedBox(height: Spacing.lg),
                _LevelCard(totalSolved: totalSolved, l10n: l10n),
                const SizedBox(height: Spacing.lg),
                _AuthSection(
                  user:    user,
                  syncing: _syncing,
                  l10n:    l10n,
                  onSync:  user != null ? () => _sync(user.uid) : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Hero kartı ────────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  final AppUser? user;

  const _HeroCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final surface   = isDark ? ColorTokens.surfaceDk   : ColorTokens.surface;
    final outline   = isDark ? ColorTokens.outlineDk   : ColorTokens.outline;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: Spacing.brMd,
        border: Border.all(color: outline),
        boxShadow: Spacing.cardShadow,
      ),
      child: Column(
        children: [
          _Avatar(photoUrl: user?.photoUrl, displayName: user?.displayName),
          const SizedBox(height: Spacing.md),
          Text(
            user?.displayName ?? AppLocalizations.of(context)!.profileGuest,
            style: AppTextStyles.titleMedium.copyWith(color: onSurface, fontWeight: FontWeight.w700),
          ),
          if (user != null) ...[
            const SizedBox(height: 2),
            Text(user!.email, style: AppTextStyles.bodySmall.copyWith(color: onVariant)),
          ],
        ],
      ),
    );
  }
}

// ── Seviye kartı ──────────────────────────────────────────────────────────────
//
// Başarım/unvan sisteminden bağımsız, sınırsız büyüyen ikinci bir ilerleme
// göstergesi — toplam çözülen bulmaca sayısına dayanır (bkz. PlayerLevelService).

class _LevelCard extends StatelessWidget {
  final int              totalSolved;
  final AppLocalizations l10n;

  const _LevelCard({required this.totalSolved, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final surface   = isDark ? ColorTokens.surfaceDk   : ColorTokens.surface;
    final outline   = isDark ? ColorTokens.outlineDk   : ColorTokens.outline;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final accent     = isDark ? ColorTokens.accentDk    : ColorTokens.accent;

    final level    = PlayerLevelService.levelFor(totalSolved);
    final toNext   = PlayerLevelService.puzzlesToNextLevel(totalSolved);
    final progress = level.progressFor(totalSolved);

    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: Spacing.brMd,
        border: Border.all(color: outline),
        boxShadow: Spacing.cardShadow,
      ),
      child: Row(
        children: [
          // Seviye sembolü — özel tasarım PNG varsa o, yoksa emoji.
          LevelIcon(level: level, size: 48),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.profileLevel} ${level.level}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color:      accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  level.name,
                  style: AppTextStyles.titleMedium.copyWith(
                    color:      onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  level.category,
                  style: AppTextStyles.bodySmall.copyWith(color: onVariant, fontSize: 11),
                ),
                const SizedBox(height: Spacing.sm),
                ClipRRect(
                  borderRadius: Spacing.brXs,
                  child: LinearProgressIndicator(
                    value:            progress,
                    minHeight:        6,
                    backgroundColor:  outline,
                    valueColor:       AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.nextLevelIn(toNext),
                  style: AppTextStyles.bodySmall.copyWith(color: onVariant, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Avatar ────────────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  final String? photoUrl;
  final String? displayName;

  const _Avatar({this.photoUrl, this.displayName});

  @override
  Widget build(BuildContext context) {
    const size = 72.0;

    if (photoUrl != null && photoUrl!.isNotEmpty) {
      return CircleAvatar(
        radius:           size / 2,
        backgroundImage:  NetworkImage(photoUrl!),
        backgroundColor:  ColorTokens.primaryLight,
      );
    }

    final initials = _initials(displayName);
    return CircleAvatar(
      radius:          size / 2,
      backgroundColor: ColorTokens.primary,
      child: Text(
        initials,
        style: const TextStyle(
          color:      ColorTokens.onPrimary,
          fontSize:   26,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _initials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts.last[0]).toUpperCase();
  }
}

// ── Giriş/Çıkış bölümü ───────────────────────────────────────────────────────

class _AuthSection extends StatelessWidget {
  final AppUser?         user;
  final bool             syncing;
  final AppLocalizations l10n;
  final VoidCallback?    onSync;

  const _AuthSection({
    required this.user,
    required this.syncing,
    required this.l10n,
    required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final outline = isDark ? ColorTokens.outlineDk : ColorTokens.outline;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: Spacing.brMd,
        border: Border.all(color: outline),
        boxShadow: Spacing.cardShadow,
      ),
      child: Column(
        children: [
          if (user != null) ...[
            _ActionTile(
              icon: syncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ColorTokens.primary,
                      ),
                    )
                  : const Icon(Icons.cloud_sync_rounded, color: ColorTokens.primary),
              label:       l10n.profileSyncNow,
              onTap:       syncing ? null : onSync,
              showDivider: true,
            ),
            _ActionTile(
              icon:        const Icon(Icons.logout_rounded, color: Colors.redAccent),
              label:       l10n.profileSignOut,
              labelColor:  Colors.redAccent,
              onTap:       () => context.read<AuthCubit>().signOut(),
              showDivider: false,
            ),
          ] else ...[
            _ActionTile(
              icon: Image.asset(
                'assets/icons/google.png',
                width:  20,
                height: 20,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.login_rounded, color: ColorTokens.primary),
              ),
              label:       l10n.profileSignIn,
              onTap:       () => context.read<AuthCubit>().signInWithGoogle(),
              showDivider: false,
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final Widget        icon;
  final String        label;
  final Color?        labelColor;
  final VoidCallback? onTap;
  final bool          showDivider;

  const _ActionTile({
    required this.icon,
    required this.label,
    this.labelColor,
    required this.onTap,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final outline   = isDark ? ColorTokens.outlineDk   : ColorTokens.outline;

    return Column(
      children: [
        InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticService.instance.selectionClick();
                  onTap!();
                },
          borderRadius: Spacing.brMd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.md),
            child: Row(
              children: [
                SizedBox(width: 24, height: 24, child: icon),
                const SizedBox(width: Spacing.md),
                Text(label, style: AppTextStyles.bodyMedium.copyWith(color: labelColor ?? onSurface, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, color: outline),
      ],
    );
  }
}
