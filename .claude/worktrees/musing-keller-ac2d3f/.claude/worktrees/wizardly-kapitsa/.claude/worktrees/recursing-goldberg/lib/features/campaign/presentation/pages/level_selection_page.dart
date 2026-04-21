import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/app/routes.dart';
import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/constants/game_levels.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/campaign/presentation/pages/bloc/campaign_cubit.dart';
import 'package:binarix/features/campaign/presentation/pages/bloc/campaign_state.dart';
import 'package:binarix/features/campaign/presentation/widgets/level_card.dart';

class LevelSelectionPage extends StatefulWidget {
  const LevelSelectionPage({super.key});

  @override
  State<LevelSelectionPage> createState() => _LevelSelectionPageState();
}

class _LevelSelectionPageState extends State<LevelSelectionPage> {
  @override
  void initState() {
    super.initState();
    context.read<CampaignCubit>().loadProgress();
  }

  void _onLevelTap(int gridSize, int levelIndex) {
    final seed = GameLevels.getSeed(gridSize, levelIndex);
    
    Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'gridSize':     gridSize,
        'difficulty':   _getDifficultyForSize(gridSize).name,
        'seed':         seed,
        'isCampaign':   true,
        'campaignLevel': levelIndex,
      },
    ).then((_) {
      // Oyundan dönünce ilerlemeyi yenile
      if (mounted) {
        context.read<CampaignCubit>().loadProgress();
      }
    });
  }

  TakuzuDifficulty _getDifficultyForSize(int size) {
    if (size <= 4) return TakuzuDifficulty.easy;
    if (size <= 6) return TakuzuDifficulty.medium;
    if (size <= 8) return TakuzuDifficulty.hard;
    return TakuzuDifficulty.expert;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bölüm Seç'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: '4×4'),
              Tab(text: '6×6'),
              Tab(text: '8×8'),
              Tab(text: '10×10'),
              Tab(text: '12×12'),
              Tab(text: '14×14'),
            ],
          ),
        ),
        body: BlocBuilder<CampaignCubit, CampaignState>(
          builder: (context, state) {
            if (state is CampaignLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is CampaignError) {
              return Center(child: Text(state.message));
            }
            if (state is CampaignLoaded) {
              return Column(
                children: [
                  // Toplam İlerleme Barı
                  _ProgressHeader(totalProgress: state.totalProgress),

                  Expanded(
                    child: TabBarView(
                      children: [
                        _LevelGrid(
                          gridSize:        4,
                          currentProgress: state.progress[4]  ?? 0,
                          onLevelTap:      (i) => _onLevelTap(4, i),
                        ),
                        _LevelGrid(
                          gridSize:        6,
                          currentProgress: state.progress[6]  ?? 0,
                          onLevelTap:      (i) => _onLevelTap(6, i),
                        ),
                        _LevelGrid(
                          gridSize:        8,
                          currentProgress: state.progress[8]  ?? 0,
                          onLevelTap:      (i) => _onLevelTap(8, i),
                        ),
                        _LevelGrid(
                          gridSize:        10,
                          currentProgress: state.progress[10] ?? 0,
                          onLevelTap:      (i) => _onLevelTap(10, i),
                        ),
                        _LevelGrid(
                          gridSize:        12,
                          currentProgress: state.progress[12] ?? 0,
                          onLevelTap:      (i) => _onLevelTap(12, i),
                        ),
                        _LevelGrid(
                          gridSize:        14,
                          currentProgress: state.progress[14] ?? 0,
                          onLevelTap:      (i) => _onLevelTap(14, i),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  final double totalProgress;

  const _ProgressHeader({required this.totalProgress});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, 2),
            blurRadius: 4,
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Toplam İlerleme',
                style: theme.textTheme.titleSmall,
              ),
              Text(
                '%${totalProgress.toStringAsFixed(1)}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: totalProgress / 100,
              minHeight: 8,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelGrid extends StatelessWidget {
  final int                     gridSize;
  final int                     currentProgress;
  final ValueChanged<int>       onLevelTap;

  const _LevelGrid({
    required this.gridSize,
    required this.currentProgress,
    required this.onLevelTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: AppConstants.spacingS,
        crossAxisSpacing: AppConstants.spacingS,
        childAspectRatio: 1,
      ),
      itemCount: 125,
      itemBuilder: (context, index) {
        LevelStatus status;
        if (index < currentProgress) {
          status = LevelStatus.completed;
        } else if (index == currentProgress) {
          status = LevelStatus.active;
        } else {
          status = LevelStatus.locked;
        }

        return LevelCard(
          levelIndex: index,
          status: status,
          onTap: () => onLevelTap(index),
        );
      },
    );
  }
}
