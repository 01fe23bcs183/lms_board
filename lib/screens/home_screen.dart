import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/strings.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/widgets.dart';
import 'content_viewer_screen.dart';

/// Home screen - main navigation hub for the LMS
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // Status bar
              UsbStatusBar(
                isConnected: true,
                daysRemaining: provider.daysRemaining,
                isExpiringSoon: provider.isExpiringSoon,
                schoolName:
                    provider.customer?.schoolName ?? provider.customer?.name,
              ),

              // App bar
              _buildAppBar(provider),

              // Main content
              Expanded(child: _buildContent(provider)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar(AppProvider provider) {
    final canGoBack = provider.selectedBoard != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Back button
            if (canGoBack)
              IconButton(
                onPressed: () => provider.goBack(),
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
              )
            else
              const SizedBox(width: 48),

            // Title / Breadcrumb
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    _getTitle(provider),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (provider.breadcrumb.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      provider.breadcrumb,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            // Home button
            if (canGoBack)
              IconButton(
                onPressed: () => provider.goHome(),
                icon: const Icon(Icons.home, color: AppColors.textPrimary),
              )
            else
              const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }

  String _getTitle(AppProvider provider) {
    if (provider.selectedChapter != null) {
      return provider.selectedChapter!.name;
    }
    if (provider.selectedSubject != null) {
      return AppStrings.chapters;
    }
    if (provider.selectedClass != null) {
      return AppStrings.subjects;
    }
    if (provider.selectedMedium != null) {
      return AppStrings.classes;
    }
    if (provider.selectedBoard != null) {
      return AppStrings.mediums;
    }
    return AppStrings.selectBoard;
  }

  Widget _buildContent(AppProvider provider) {
    // Show contents if chapter selected
    if (provider.selectedChapter != null) {
      return _buildContentList(provider);
    }

    // Show chapters if subject selected
    if (provider.selectedSubject != null) {
      return _buildChapterList(provider);
    }

    // Show subjects if class selected
    if (provider.selectedClass != null) {
      return _buildSubjectGrid(provider);
    }

    // Show classes if medium selected
    if (provider.selectedMedium != null) {
      return _buildClassGrid(provider);
    }

    // Show mediums if board selected
    if (provider.selectedBoard != null) {
      return _buildMediumGrid(provider);
    }

    // Show boards
    return _buildBoardGrid(provider);
  }

  Widget _buildBoardGrid(AppProvider provider) {
    if (provider.boards.isEmpty) {
      return _buildEmptyState('No boards available');
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 16),
            child: Text(
              'Select Your Board',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: provider.boards.length,
              itemBuilder: (context, index) {
                final board = provider.boards[index];
                final color = AppColors
                    .subjectColors[index % AppColors.subjectColors.length];

                return SelectionCard(
                  title: board.name,
                  subtitle: board.code,
                  emoji: _getBoardEmoji(board.code),
                  color: color,
                  isLarge: true,
                  onTap: () => provider.selectBoard(board),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediumGrid(AppProvider provider) {
    if (provider.mediums.isEmpty) {
      return _buildEmptyState('No mediums available for this board');
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1.2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: provider.mediums.length,
        itemBuilder: (context, index) {
          final medium = provider.mediums[index];
          final color = AppColors
              .subjectColors[(index + 2) % AppColors.subjectColors.length];

          return SelectionCard(
            title: medium.name,
            emoji: '🗣️',
            color: color,
            isLarge: true,
            onTap: () => provider.selectMedium(medium),
          );
        },
      ),
    );
  }

  Widget _buildClassGrid(AppProvider provider) {
    if (provider.classes.isEmpty) {
      return _buildEmptyState('No classes available for this medium');
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 1.0,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: provider.classes.length,
        itemBuilder: (context, index) {
          final classModel = provider.classes[index];
          final color =
              AppColors.subjectColors[index % AppColors.subjectColors.length];

          return SelectionCard(
            title: classModel.name,
            emoji: _getGradeEmoji(classModel.gradeNumber),
            color: color,
            onTap: () => provider.selectClass(classModel),
          );
        },
      ),
    );
  }

  Widget _buildSubjectGrid(AppProvider provider) {
    if (provider.subjects.isEmpty) {
      return _buildEmptyState('No subjects available for this class');
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1.0,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: provider.subjects.length,
        itemBuilder: (context, index) {
          final subject = provider.subjects[index];
          final color =
              AppColors.subjectColors[index % AppColors.subjectColors.length];

          return SelectionCard(
            title: subject.name,
            emoji: _getSubjectEmoji(subject.name),
            color: color,
            onTap: () => provider.selectSubject(subject),
          );
        },
      ),
    );
  }

  Widget _buildChapterList(AppProvider provider) {
    if (provider.chapters.isEmpty) {
      return _buildEmptyState('No chapters available for this subject');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.chapters.length,
      itemBuilder: (context, index) {
        final chapter = provider.chapters[index];

        return ChapterTile(
          chapter: chapter,
          onTap: () => provider.selectChapter(chapter),
        );
      },
    );
  }

  Widget _buildContentList(AppProvider provider) {
    if (provider.contents.isEmpty) {
      return _buildEmptyState('No content available for this chapter');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.contents.length,
      itemBuilder: (context, index) {
        final content = provider.contents[index];

        return ContentTile(
          content: content,
          onTap: () => _openContent(content),
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox,
            size: 64,
            color: AppColors.textMuted.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _openContent(Content content) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ContentViewerScreen(content: content)),
    );
  }

  String _getBoardEmoji(String code) {
    switch (code.toUpperCase()) {
      case 'CBSE':
        return '📚';
      case 'ICSE':
        return '📖';
      case 'STATE':
        return '🏛️';
      default:
        return '📝';
    }
  }

  String _getGradeEmoji(int grade) {
    if (grade <= 5) return '🎨';
    if (grade <= 8) return '📐';
    if (grade <= 10) return '📊';
    return '🎓';
  }

  String _getSubjectEmoji(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('math')) return '🔢';
    if (lower.contains('science')) return '🔬';
    if (lower.contains('physics')) return '⚡';
    if (lower.contains('chemistry')) return '🧪';
    if (lower.contains('biology')) return '🧬';
    if (lower.contains('english')) return '📖';
    if (lower.contains('hindi')) return '📝';
    if (lower.contains('kannada')) return '📜';
    if (lower.contains('history')) return '🏛️';
    if (lower.contains('geography')) return '🌍';
    if (lower.contains('computer')) return '💻';
    if (lower.contains('art')) return '🎨';
    if (lower.contains('music')) return '🎵';
    if (lower.contains('physical') || lower.contains('pe')) return '⚽';
    return '📚';
  }
}
