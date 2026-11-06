import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/project_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/bottom_sheet_modal.dart';
import 'dev_hub_screen.dart';
import 'home_screen.dart';
import 'projects_screen.dart';
import 'tasks_screen.dart';
import 'workspace_screen.dart';

class MainScreen extends StatefulWidget {
  final AppState appState;

  const MainScreen({super.key, required this.appState});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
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
                  divisions: 20,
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
          setState(() {
            _currentIndex = 2; // Navigate to projects
          });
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

  void _showNewNoteSheet() {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final tagController = TextEditingController();

    DevBottomSheet.show(
      context: context,
      title: 'New Note',
      actionLabel: 'Save Note',
      onAction: () {
        final title = titleController.text.trim();
        if (title.isEmpty) return;
        widget.appState.addNote(
          title: title,
          body: bodyController.text,
          tag: tagController.text.isEmpty ? 'Note' : tagController.text,
        );
        setState(() {
          widget.appState.workspaceTab = 'Notes';
          _currentIndex = 4; // Navigate to Workspace
        });
      },
      content: StatefulBuilder(
        builder: (context, _) {
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Rust for Tauri roadmap',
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
                controller: bodyController,
                maxLines: 4,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  labelText: 'Content',
                  hintText: 'Write it down...',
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
                controller: tagController,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  labelText: 'Tag',
                  hintText: 'e.g. Ideas, Study, Dev',
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            // Smooth Animated Page Body
            AnimatedIndexedStack(
              index: _currentIndex,
              children: [
                HomeScreen(
                  appState: widget.appState,
                  onNavigateTab: _onTabSelected,
                  onOpenNewProject: _showNewProjectSheet,
                  onOpenNewNote: _showNewNoteSheet,
                  onOpenProjectDetail: _showProjectDetail,
                ),
                TasksScreen(appState: widget.appState),
                ProjectsScreen(appState: widget.appState),
                DevHubScreen(
                  appState: widget.appState,
                  onOpenNewNote: _showNewNoteSheet,
                ),
                WorkspaceScreen(appState: widget.appState),
              ],
            ),

            // Floating Bottom Navigation Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AppBottomNavBar(
                currentIndex: _currentIndex,
                onTap: _onTabSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A high-performance liquid-smooth dual-layer transition stack that maintains
/// 100% of child state and scroll offsets while providing silky 60/120fps
/// cross-fade and subtle directional gliding.
class AnimatedIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;

  const AnimatedIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 280),
  });

  @override
  State<AnimatedIndexedStack> createState() => _AnimatedIndexedStackState();
}

class _AnimatedIndexedStackState extends State<AnimatedIndexedStack>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late Animation<Offset> _incomingSlide;
  late Animation<Offset> _outgoingSlide;
  late Animation<double> _outgoingFade;

  int _currentIndex = 0;
  int _previousIndex = 0;
  int _direction = 1; // +1 if moving right, -1 if moving left

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index;
    _previousIndex = widget.index;
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_handleStatus);
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _updateTweens();
    _controller.value = 1.0;
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      if (mounted) setState(() {});
    }
  }

  void _updateTweens() {
    final double offset = 0.06 * _direction;
    _incomingSlide = Tween<Offset>(
      begin: Offset(offset, 0.0),
      end: Offset.zero,
    ).animate(_animation);

    _outgoingSlide = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(-offset, 0.0),
    ).animate(_animation);

    _outgoingFade = Tween<double>(begin: 1.0, end: 0.0).animate(_animation);
  }

  @override
  void didUpdateWidget(covariant AnimatedIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != _currentIndex) {
      _previousIndex = _currentIndex;
      _currentIndex = widget.index;
      _direction = _currentIndex >= _previousIndex ? 1 : -1;
      _updateTweens();
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isAnimating =
        _controller.isAnimating && _previousIndex != _currentIndex;

    return Stack(
      fit: StackFit.expand,
      children: List.generate(widget.children.length, (i) {
        final bool isCurrent = i == _currentIndex;
        final bool isPrevious = i == _previousIndex;

        if (!isCurrent && (!isAnimating || !isPrevious)) {
          // Inactive tabs stay in memory, keeping state and scroll offset alive
          return Offstage(
            offstage: true,
            child: TickerMode(enabled: false, child: widget.children[i]),
          );
        }

        if (isCurrent && !isAnimating) {
          // At rest
          return Offstage(
            offstage: false,
            child: TickerMode(
              enabled: true,
              child: RepaintBoundary(child: widget.children[i]),
            ),
          );
        }

        if (isCurrent && isAnimating) {
          // Incoming tab: GPU-accelerated slide and fade using RenderObjects
          return RepaintBoundary(
            child: SlideTransition(
              position: _incomingSlide,
              child: FadeTransition(
                opacity: _animation,
                child: TickerMode(enabled: true, child: widget.children[i]),
              ),
            ),
          );
        }

        if (isPrevious && isAnimating) {
          // Outgoing tab: GPU-accelerated reverse slide and fade
          return IgnorePointer(
            ignoring: true,
            child: RepaintBoundary(
              child: SlideTransition(
                position: _outgoingSlide,
                child: FadeTransition(
                  opacity: _outgoingFade,
                  child: TickerMode(enabled: false, child: widget.children[i]),
                ),
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      }),
    );
  }
}
