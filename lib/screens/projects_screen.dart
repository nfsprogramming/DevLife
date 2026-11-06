import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/project_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_sheet_modal.dart';
import '../widgets/custom_card.dart';
import '../widgets/progress_bar.dart';
import '../widgets/smooth_pill_bar.dart';
import '../widgets/status_badge.dart';

class ProjectsScreen extends StatefulWidget {
  final AppState appState;

  const ProjectsScreen({super.key, required this.appState});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showProjectDetail(ProjectModel project) {
    int currentProgress = project.progress;
    String currentStatus = project.status;

    DevBottomSheet.show(
      context: context,
      title: project.name,
      actionLabel: 'Save Changes',
      onAction: () {
        widget.appState.updateProject(
          project.copyWith(
            progress: currentProgress,
            status: currentProgress == 100 ? 'Completed' : currentStatus,
          ),
        );
      },
      content: StatefulBuilder(
        builder: (context, setModalState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${project.subtitle} · ${project.techStack}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
                ),
              ),
              if (project.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  project.description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: isDark ? AppColors.textDark : AppColors.ink,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.mutedDark
                          : AppColors.mutedLight,
                    ),
                  ),
                  Text(
                    '$currentProgress%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.lime : AppColors.ink,
                    ),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: isDark ? AppColors.lime : AppColors.ink,
                  inactiveTrackColor: isDark
                      ? const Color(0xFF2E2F29)
                      : const Color(0xFFE4E4DC),
                  thumbColor: isDark ? AppColors.lime : AppColors.ink,
                  trackHeight: 6,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 9,
                  ),
                ),
                child: Slider(
                  value: currentProgress.toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 20, // 5% increments
                  onChanged: (val) {
                    setModalState(() {
                      currentProgress = val.round();
                      if (currentProgress == 100) {
                        currentStatus = 'Completed';
                      }
                    });
                  },
                ),
              ),
              if (project.lastAudited.isNotEmpty ||
                  project.progressConfidence != 'Estimated') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1F201C)
                        : const Color(0xFFF4F4EE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF2E2F29)
                          : const Color(0xFFE4E4DC),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        project.isVerified
                            ? Icons.verified_rounded
                            : Icons.pending_actions_rounded,
                        size: 18,
                        color: project.isVerified
                            ? (isDark ? AppColors.lime : AppColors.statusLive)
                            : (isDark
                                  ? AppColors.statusBuilding
                                  : const Color(0xFFB45309)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.isVerified
                                  ? 'Verified Progress'
                                  : 'Doc-Audited (${project.progressConfidence} confidence)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.textDark
                                    : AppColors.ink,
                              ),
                            ),
                            if (project.lastAudited.isNotEmpty)
                              Text(
                                'Audited: ${project.lastAudited}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.mutedDark
                                      : AppColors.mutedLight,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: currentStatus,
                dropdownColor: isDark ? AppColors.surfaceDark : Colors.white,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textDark : AppColors.ink,
                ),
                decoration: InputDecoration(
                  labelText: 'Status',
                  labelStyle: TextStyle(
                    color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
                  ),
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: ['Active', 'Planned', 'Completed'].map((s) {
                  return DropdownMenuItem(value: s, child: Text(s));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setModalState(() => currentStatus = val);
                  }
                },
              ),
              if (project.repo.isNotEmpty) ...[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(project.fullRepoUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('View repo on GitHub'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? AppColors.lime : AppColors.ink,
                    side: BorderSide(
                      color: isDark ? AppColors.lime : AppColors.ink,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showNewProjectSheet() {
    final nameController = TextEditingController();
    final stackController = TextEditingController();
    final descController = TextEditingController();
    final repoController = TextEditingController();
    String status = 'Active';

    DevBottomSheet.show(
      context: context,
      title: 'New Project',
      actionLabel: 'Create Project',
      onAction: () {
        if (nameController.text.trim().isNotEmpty) {
          widget.appState.addProject(
            name: nameController.text,
            subtitle: 'New project',
            techStack: stackController.text.isEmpty
                ? 'Flutter'
                : stackController.text,
            status: status,
            progress: 0,
            repo: repoController.text,
            description: descController.text,
          );
        }
      },
      content: StatefulBuilder(
        builder: (context, setSheetState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  labelText: 'Project Name',
                  hintText: 'e.g. AURA or Folio',
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: stackController,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  labelText: 'Stack',
                  hintText: 'e.g. Flutter · Firebase · AI',
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: repoController,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  labelText: 'GitHub Repo (optional)',
                  hintText: 'e.g. my-cool-app',
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descController,
                maxLines: 3,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'What does this project do?',
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: status,
                dropdownColor: isDark ? AppColors.surfaceDark : Colors.white,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  labelText: 'Initial Status',
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: ['Active', 'Planned'].map((s) {
                  return DropdownMenuItem(value: s, child: Text(s));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setSheetState(() => status = val);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatTimeAgo(int timestamp) {
    final diff = DateTime.now().millisecondsSinceEpoch - timestamp;
    final minutes = diff / 60000;
    if (minutes < 2) return 'just now';
    if (minutes < 60) return '${minutes.round()} min ago';
    final hours = minutes / 60;
    if (hours < 24) return '${hours.round()}h ago';
    final days = hours / 24;
    if (days < 2) return 'yesterday';
    return '${days.round()} days ago';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = widget.appState.filteredProjects;

    // Pick top active project as Hero
    ProjectModel? heroProject;
    final otherProjects = <ProjectModel>[];

    for (final p in filtered) {
      if (heroProject == null && p.status == 'Active') {
        heroProject = p;
      } else {
        otherProjects.add(p);
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(
            left: 18,
            right: 18,
            top: 16,
            bottom: 110,
          ),
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Projects',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: isDark ? AppColors.textDark : AppColors.ink,
                  ),
                ),
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.lime,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.add, size: 22, color: AppColors.ink),
                    onPressed: _showNewProjectSheet,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Search Bar
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: isDark ? AppColors.lineDark : AppColors.lineLight,
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: isDark
                        ? AppColors.mutedDark
                        : const Color(0xFF8A8A93),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.textDark : AppColors.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search projects...',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.mutedDark
                              : const Color(0xFFA9A9B0),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (val) {
                        setState(() {
                          widget.appState.projectSearch = val;
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() {
                          widget.appState.projectSearch = '';
                        });
                      },
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: isDark
                            ? AppColors.mutedDark
                            : const Color(0xFFA9A9B0),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Filter Chips with Smooth Sliding Pill
            SmoothPillBar(
              items: const ['All', 'Active', 'Planned', 'Completed'],
              selectedItem: widget.appState.projectFilter,
              onSelected: (filter) {
                setState(() {
                  widget.appState.projectFilter = filter;
                });
              },
            ),

            const SizedBox(height: 14),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  alignment: Alignment.topCenter,
                  children: <Widget>[...previousChildren, ?currentChild],
                );
              },
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.04),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey('proj_list_${widget.appState.projectFilter}'),
                child: Column(
                  children: [
                    // Hero Card if Active exists
                    if (heroProject != null) ...[
                      DevCard(
                        isDarkHero: true,
                        padding: const EdgeInsets.all(18),
                        borderRadius: 26,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.lime,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                heroProject.techStack.split(' · ').first,
                                style: const TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              heroProject.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              heroProject.subtitle,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFB9B9C0),
                              ),
                            ),
                            const SizedBox(height: 14),
                            DevProgressBar(
                              percentage: heroProject.progress.toDouble(),
                              height: 6,
                              trackColor: const Color(0xFF3A3A3A),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${heroProject.progress}% · ${heroProject.status}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFB9B9C0),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () =>
                                      _showProjectDetail(heroProject!),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.lime,
                                    foregroundColor: AppColors.ink,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 0,
                                    ),
                                    minimumSize: const Size(0, 36),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                  child: const Text(
                                    'Open project',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Other Projects List
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'No projects here yet. Tap + to start one.',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.mutedDark
                                  : AppColors.mutedLight,
                            ),
                          ),
                        ),
                      )
                    else
                      ...otherProjects.map((project) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DevCard(
                            padding: const EdgeInsets.all(14),
                            onTap: () => _showProjectDetail(project),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: AppColors.ink,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        project.abbreviation,
                                        style: const TextStyle(
                                          color: AppColors.lime,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            project.name,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: isDark
                                                  ? AppColors.textDark
                                                  : AppColors.ink,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${project.techStack} · ${project.status}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark
                                                  ? AppColors.mutedDark
                                                  : AppColors.mutedLight,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${project.progress}%',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? AppColors.textDark
                                                : AppColors.ink,
                                          ),
                                        ),
                                        if (project.lastAudited.isNotEmpty ||
                                            project.progressConfidence !=
                                                'Estimated') ...[
                                          const SizedBox(height: 2),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: project.isVerified
                                                  ? (isDark
                                                        ? AppColors.lime
                                                              .withValues(
                                                                alpha: 0.15,
                                                              )
                                                        : const Color(
                                                            0xFFDCFCE7,
                                                          ))
                                                  : (isDark
                                                        ? AppColors
                                                              .statusBuilding
                                                              .withValues(
                                                                alpha: 0.15,
                                                              )
                                                        : const Color(
                                                            0xFFFEF3C7,
                                                          )),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              project.isVerified
                                                  ? 'Verified'
                                                  : project.progressConfidence,
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w600,
                                                color: project.isVerified
                                                    ? (isDark
                                                          ? AppColors.lime
                                                          : const Color(
                                                              0xFF15803D,
                                                            ))
                                                    : (isDark
                                                          ? AppColors
                                                                .statusBuilding
                                                          : const Color(
                                                              0xFFB45309,
                                                            )),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                DevProgressBar(
                                  percentage: project.progress.toDouble(),
                                  height: 5,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Updated ${_formatTimeAgo(project.updatedAt)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? AppColors.mutedDark
                                            : AppColors.mutedLight,
                                      ),
                                    ),
                                    StatusBadge(status: project.status),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
