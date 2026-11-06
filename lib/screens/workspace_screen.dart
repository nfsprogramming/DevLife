import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_sheet_modal.dart';
import '../widgets/custom_card.dart';
import '../widgets/progress_bar.dart';
import '../widgets/smooth_pill_bar.dart';

class WorkspaceScreen extends StatefulWidget {
  final AppState appState;

  const WorkspaceScreen({super.key, required this.appState});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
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

  void _showNewGoalSheet() {
    final nameController = TextEditingController();

    DevBottomSheet.show(
      context: context,
      title: 'New Goal',
      actionLabel: 'Add Goal',
      onAction: () {
        final name = nameController.text.trim();
        if (name.isNotEmpty) {
          widget.appState.addGoal(name);
        }
      },
      content: StatefulBuilder(
        builder: (context, _) {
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
                  labelText: 'Goal Target',
                  hintText: 'What do you want to achieve?',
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeTab = widget.appState.workspaceTab;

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
            // Header with Theme Toggle Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Workspace',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: isDark ? AppColors.textDark : AppColors.ink,
                  ),
                ),
                IconButton(
                  tooltip: isDark
                      ? 'Switch to Light Mode'
                      : 'Switch to Dark Mode',
                  icon: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceDark
                          : AppColors.surfaceLight,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark
                            ? AppColors.lineDark
                            : AppColors.lineLight,
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      size: 20,
                      color: isDark ? AppColors.lime : AppColors.ink,
                    ),
                  ),
                  onPressed: () => widget.appState.toggleTheme(),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Profile Card
            DevCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.ink,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.appState.currentUser?.initials ?? 'NF',
                          style: const TextStyle(
                            color: AppColors.lime,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.appState.currentUser?.name ??
                                  'NFS Programming',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.textDark
                                    : AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.appState.currentUser?.email ??
                                  'mohammed.nifras.000555@gmail.com',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.mutedDark
                                    : AppColors.mutedLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Sign Out Button
                      IconButton(
                        tooltip: 'Sign out from Google',
                        icon: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.surfaceCardDark
                                : AppColors.backgroundLight,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.logout_rounded,
                            size: 15,
                            color: Colors.redAccent.withValues(alpha: 0.9),
                          ),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Sign out from Google?'),
                              content: const Text(
                                'You will be returned to the Google login screen.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    widget.appState.logout();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Sign Out'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      InkWell(
                        onTap: () async {
                          final uri = Uri.parse(
                            'https://github.com/nfsprogramming',
                          );
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.surfaceCardDark
                                : AppColors.backgroundLight,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'GitHub',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.textDark
                                  : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceCardDark
                          : AppColors.backgroundLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      widget.appState.currentUser != null
                          ? 'Signed in via Google Cloud Auth. Sync active.'
                          : 'Goal: ship every idea from concept to deployment. Tamil Nadu, India.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        color: isDark
                            ? AppColors.mutedDark
                            : AppColors.mutedLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Segmented Control with Smooth Sliding Pill
            SmoothPillBar(
              items: const ['Notes', 'Goals', 'Activity'],
              selectedItem: activeTab,
              onSelected: (tab) {
                setState(() {
                  widget.appState.workspaceTab = tab;
                });
              },
            ),

            const SizedBox(height: 14),

            // Tab Content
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
                key: ValueKey('workspace_tab_$activeTab'),
                child: Column(
                  children: [
                    if (activeTab == 'Notes') _buildNotesSection(isDark),
                    if (activeTab == 'Goals') _buildGoalsSection(isDark),
                    if (activeTab == 'Activity') _buildActivitySection(isDark),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Bottom Summary Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildBottomStat(
                    count: '${widget.appState.totalTasksCompleted}',
                    label: 'Tasks done',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildBottomStat(
                    count: '${widget.appState.activeProjects.length}',
                    label: 'Active projects',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildBottomStat(
                    count: '${widget.appState.deployments.length}',
                    label: 'Deployments',
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(bool isDark) {
    final notes = widget.appState.notes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Notes',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: isDark ? AppColors.textDark : AppColors.ink,
              ),
            ),
            ElevatedButton(
              onPressed: _showNewNoteSheet,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lime,
                foregroundColor: AppColors.ink,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 0,
                ),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: const Text(
                '+ New note',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        DevCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: notes.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'No notes yet. Tap + New note to save ideas.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.mutedDark
                            : AppColors.mutedLight,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: notes.map((note) {
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isDark
                                ? AppColors.lineDark
                                : AppColors.lineLight,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  note.title,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.textDark
                                        : AppColors.ink,
                                  ),
                                ),
                              ),
                              Text(
                                note.date,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.mutedDark
                                      : AppColors.mutedLight,
                                ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 20,
                                  minHeight: 20,
                                ),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: isDark
                                      ? AppColors.mutedDark
                                      : const Color(0xFFA9A9B0),
                                ),
                                onPressed: () =>
                                    widget.appState.deleteNote(note.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            note.body,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.35,
                              color: isDark
                                  ? AppColors.mutedDark
                                  : AppColors.mutedLight,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceCardDark
                                  : AppColors.backgroundLight,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              note.tag,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.textDark
                                    : const Color(0xFF555555),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildGoalsSection(bool isDark) {
    final goals = widget.appState.goals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Goals',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: isDark ? AppColors.textDark : AppColors.ink,
              ),
            ),
            ElevatedButton(
              onPressed: _showNewGoalSheet,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lime,
                foregroundColor: AppColors.ink,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 0,
                ),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: const Text(
                '+ Add goal',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...goals.asMap().entries.map((entry) {
          final index = entry.key;
          final goal = entry.value;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DevCard(
              padding: const EdgeInsets.all(14),
              onTap: () => widget.appState.stepGoal(index),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          goal.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textDark : AppColors.ink,
                          ),
                        ),
                      ),
                      Text(
                        '${goal.progress}% · tap +10',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: goal.isCompleted
                              ? AppColors.statusLive
                              : (isDark
                                    ? AppColors.mutedDark
                                    : AppColors.mutedLight),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DevProgressBar(
                    percentage: goal.progress.toDouble(),
                    height: 6,
                    progressColor: goal.isCompleted
                        ? AppColors.statusLive
                        : AppColors.lime,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActivitySection(bool isDark) {
    final logs = widget.appState.activityLogs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Activity',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: isDark ? AppColors.textDark : AppColors.ink,
          ),
        ),
        const SizedBox(height: 10),
        DevCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: logs.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'Complete a task or update a project and it shows up here.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.mutedDark
                            : AppColors.mutedLight,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: logs.map((log) {
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isDark
                                ? AppColors.lineDark
                                : AppColors.lineLight,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              log.message,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? AppColors.textDark
                                    : AppColors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            log.timeAgo,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? AppColors.mutedDark
                                  : AppColors.mutedLight,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildBottomStat({
    required String count,
    required String label,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.lineDark : AppColors.lineLight,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.textDark : AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
            ),
          ),
        ],
      ),
    );
  }
}
