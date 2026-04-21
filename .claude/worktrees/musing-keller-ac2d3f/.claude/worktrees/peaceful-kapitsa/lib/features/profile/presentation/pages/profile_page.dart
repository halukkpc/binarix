import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/player_rank_service.dart';
import 'package:binarix/core/sync/sync_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_state.dart';
import 'package:binarix/features/auth/domain/entities/app_user.dart';
import 'package:binarix/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:binarix/features/auth/presentation/cubit/auth_state.dart';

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
    final l10n       = AppLocalizations.of(context)!;
    final isDark     = Theme.of(context).brightness == Brightness.dark;
    final prefs      = di.sl<SharedPreferences>();
    final totalSolved = prefs.getInt('ach_total_solved') ?? 0;
    final streak     = prefs.getInt('ach_streak') ?? 0;

    return Scaffold(
      backgroundColor: isDark ? ColorTokens.backgroundDk : ColorTokens.background,
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            final user = authState is AuthAuthenticated ? authState.user : null;
            return BlocBuilder<AchievementCubit, AchievementState>(
              buildWhen: (prev, curr) => prev.unlockedCount != curr.unlockedCount,
              builder: (context, achState) {
                final unlocked = achState.unlockedCount;
                final rank = PlayerRankService.rankFor(unlocked);
                final toNext = PlayerRankService.achievementsToNextRank(unlocked);

                return ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.lg,
                    vertical: Spacing.xl,
                  ),
                  children: [
                    _HeroCard(
                      user:    user,
                      rank:    rank,
                      unlocked: unlocked,
                      toNext:  toNext,
                      isDark:  isDark,
                    ),
                    const SizedBox(height: Spacing.lg),
                    _StatsRow(
                      totalSolved: totalSolved,
                      streak:      streak,
                      l10n:        l10n,
                      isDark:      isDark,
                    ),
                    const SizedBox(height: Spacing.lg),
                    _AuthSection(
                      user:    user,
                      syncing: _syncing,
                      l10n:    l10n,
                      isDark:  isDark,
                      onSync:  user != null ? () => _sync(user.uid) : null,
                    ),
                  ],
                );
              },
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
  final String   rank;
  final int      unlocked;
  final int      toNext;
  final bool     isDark;

  const _HeroCard({
    required this.user,
    required this.rank,
    required this.unlocked,
    required this.toNext,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final onSurf  = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final outline = isDark ? ColorTokens.outlineDk   : ColorTokens.outline;

    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(Spacing.radiusMd),
        border: Border.all(color: outline),
      ),
      child: Column(
        children: [
          // Avatar
          _Avatar(photoUrl: user?.photoUrl, displayName: user?.displayName),
          const SizedBox(height: Spacing.md),

          // İsim
          Text(
            user?.displayName ?? 'Misafir',
            style: AppTextStyles.titleMedium.copyWith(
              color: onSurf,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: 2),
            Text(
              user!.email,
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: Spacing.md),

          // Unvan rozeti
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: ColorTokens.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.military_tech_rounded,
                    size: 16, color: ColorTokens.primary),
                const SizedBox(width: 4),
                Text(
                  rank,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: ColorTokens.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          if (toNext > 0) ...[
            const SizedBox(height: Spacing.sm),
            Text(
              'Sonraki unvana $toNext başarım',
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant,
              ),
            ),
          ],

          // İlerleme çubuğu
          const SizedBox(height: Spacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (unlocked / 60).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: outline,
              valueColor: const AlwaysStoppedAnimation<Color>(ColorTokens.primary),
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$unlocked / 60',
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant,
                fontSize: 11,
              ),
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

// ── İstatistik satırı ─────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final int              totalSolved;
  final int              streak;
  final AppLocalizations l10n;
  final bool             isDark;

  const _StatsRow({
    required this.totalSolved,
    required this.streak,
    required this.l10n,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon:    Icons.grid_on_rounded,
            value:   '$totalSolved',
            label:   l10n.profileTotalSolved,
            isDark:  isDark,
          ),
        ),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: _StatCard(
            icon:    Icons.local_fire_department_rounded,
            value:   '$streak',
            label:   l10n.profileStreak,
            isDark:  isDark,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String   value;
  final String   label;
  final bool     isDark;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final onSurf  = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final outline = isDark ? ColorTokens.outlineDk   : ColorTokens.outline;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(Spacing.radiusMd),
        border: Border.all(color: outline),
      ),
      child: Column(
        children: [
          Icon(icon, color: ColorTokens.primary, size: 24),
          const SizedBox(height: Spacing.xs),
          Text(
            value,
            style: AppTextStyles.titleLarge.copyWith(
              color: onSurf,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Giriş/Çıkış bölümü ───────────────────────────────────────────────────────

class _AuthSection extends StatelessWidget {
  final AppUser?         user;
  final bool             syncing;
  final AppLocalizations l10n;
  final bool             isDark;
  final VoidCallback?    onSync;

  const _AuthSection({
    required this.user,
    required this.syncing,
    required this.l10n,
    required this.isDark,
    required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final onSurf  = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final outline = isDark ? ColorTokens.outlineDk   : ColorTokens.outline;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(Spacing.radiusMd),
        border: Border.all(color: outline),
      ),
      child: Column(
        children: [
          if (user != null) ...[
            _ActionTile(
              icon:    syncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ColorTokens.primary,
                      ),
                    )
                  : const Icon(Icons.cloud_sync_rounded, color: ColorTokens.primary),
              label:   l10n.profileSyncNow,
              onTap:   syncing ? null : onSync,
              onSurf:  onSurf,
              outline: outline,
              showDivider: true,
            ),
            _ActionTile(
              icon:    const Icon(Icons.logout_rounded, color: Colors.redAccent),
              label:   l10n.profileSignOut,
              labelColor: Colors.redAccent,
              onTap:   () => context.read<AuthCubit>().signOut(),
              onSurf:  onSurf,
              outline: outline,
              showDivider: false,
            ),
          ] else ...[
            _ActionTile(
              icon:    Image.asset(
                'assets/icons/google.png',
                width:  20,
                height: 20,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.login_rounded, color: ColorTokens.primary),
              ),
              label:   l10n.profileSignIn,
              onTap:   () => context.read<AuthCubit>().signInWithGoogle(),
              onSurf:  onSurf,
              outline: outline,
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
  final Color         onSurf;
  final Color         outline;
  final bool          showDivider;

  const _ActionTile({
    required this.icon,
    required this.label,
    this.labelColor,
    required this.onTap,
    required this.onSurf,
    required this.outline,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Spacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: Spacing.lg, vertical: Spacing.md),
            child: Row(
              children: [
                SizedBox(width: 24, height: 24, child: icon),
                const SizedBox(width: Spacing.md),
                Text(
                  label,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: labelColor ?? onSurf,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, color: outline),
      ],
    );
  }
}
