import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/project_model.dart';
import '../models/task_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_sheet_modal.dart';
import '../widgets/custom_card.dart';
import '../widgets/priority_badge.dart';
import '../widgets/progress_bar.dart';

class HomeScreen extends StatelessWidget {
  final AppState appState;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenNewProject;
  final VoidCallback onOpenNewNote;
  final ValueChanged<ProjectModel> onOpenProjectDetail;

  const HomeScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
    required this.onOpenNewProject,
    required this.onOpenNewNote,
    required this.onOpenProjectDetail,
  });

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 18) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final todayTasks = appState.todayTasks;
    final completedCount = appState.todayCompletedCount;
    final ratio = appState.todayCompletionRatio;
    final todayPercent = (ratio * 100).round();
    final activeProjects = appState.activeProjects;
    final formattedDate = DateFormat('EEE, d MMM').format(DateTime.now());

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
            // Top App Bar Greeting
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$_greeting, ${appState.currentUser?.firstName ?? "NFS"}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: isDark ? AppColors.textDark : AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Make today count.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.mutedDark
                              : AppColors.mutedLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.surfaceDark
                        : AppColors.surfaceLight,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.lineDark : AppColors.lineLight,
                      width: 1,
                    ),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.notifications_none_rounded,
                      size: 20,
                      color: isDark ? AppColors.textDark : AppColors.ink,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            'All systems operational. No unread notifications.',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          backgroundColor: AppColors.ink,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Date & Daily Progress Bar Card
            DevCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textDark : AppColors.ink,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Today $todayPercent%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.mutedDark
                              : AppColors.mutedLight,
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 80,
                        child: DevProgressBar(
                          percentage: todayPercent.toDouble(),
                          height: 6,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 4 Stats Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatTile(
                    count: '${todayTasks.length}',
                    label: 'Tasks today',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatTile(
                    count: '$completedCount',
                    label: 'Completed',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatTile(
                    count: '${activeProjects.length}',
                    label: 'Active projects',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatTile(
                    count: '${appState.upcomingTasksCount}',
                    label: 'Upcoming',
                    isDark: isDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Today's Focus Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Today's focus",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: isDark ? AppColors.textDark : AppColors.ink,
                  ),
                ),
                Text(
                  '$completedCount of ${todayTasks.length}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Tasks List
            DevCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: todayTasks.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Nothing planned today. Add a task to start.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.mutedDark
                              : AppColors.mutedLight,
                        ),
                      ),
                    )
                  : Column(
                      children: todayTasks.map((task) {
                        return _buildTaskRow(context, task, isDark);
                      }).toList(),
                    ),
            ),

            const SizedBox(height: 20),

            // Continue Building Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Continue building',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: isDark ? AppColors.textDark : AppColors.ink,
                  ),
                ),
                InkWell(
                  onTap: () => onNavigateTab(2), // Jump to Projects tab
                  borderRadius: BorderRadius.circular(99),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Text(
                      'View all',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.lime : AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Continue Building Horizontal Carousel
            SizedBox(
              height: 124,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: activeProjects.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final project = activeProjects[index];
                  return SizedBox(
                    width: 145,
                    child: DevCard(
                      padding: const EdgeInsets.all(12),
                      onTap: () => onOpenProjectDetail(project),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.ink,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              project.abbreviation,
                              style: const TextStyle(
                                color: AppColors.lime,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            project.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.textDark
                                  : AppColors.ink,
                            ),
                          ),
                          const Spacer(),
                          DevProgressBar(
                            percentage: project.progress.toDouble(),
                            height: 4,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${project.techStack.split(' · ').first} · ${project.progress}%',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppColors.mutedDark
                                  : AppColors.mutedLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 18),

            // Quick Actions Button Row
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => _showAddTaskSheet(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.lime
                            : AppColors.ink,
                        foregroundColor: isDark
                            ? AppColors.ink
                            : AppColors.lime,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: const Text(
                        '+ Add task',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: onOpenNewProject,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.surfaceDark
                            : AppColors.surfaceLight,
                        foregroundColor: isDark
                            ? AppColors.textDark
                            : AppColors.ink,
                        side: BorderSide(
                          color: isDark
                              ? AppColors.lineDark
                              : AppColors.lineLight,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: const Text(
                        'New project',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: onOpenNewNote,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.surfaceDark
                            : AppColors.surfaceLight,
                        foregroundColor: isDark
                            ? AppColors.textDark
                            : AppColors.ink,
                        side: BorderSide(
                          color: isDark
                              ? AppColors.lineDark
                              : AppColors.lineLight,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: const Text(
                        'Quick note',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile({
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
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: isDark ? AppColors.textDark : AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

  Widget _buildTaskRow(BuildContext context, TaskModel task, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.lineDark : AppColors.lineLight,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Checkbox Button
          InkWell(
            onTap: () => appState.toggleTask(task.id),
            borderRadius: BorderRadius.circular(7),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: task.isDone ? AppColors.lime : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: task.isDone
                      ? AppColors.lime
                      : (isDark
                            ? const Color(0xFF666660)
                            : const Color(0xFFA9A9B0)),
                  width: 2,
                ),
              ),
              child: task.isDone
                  ? const Icon(Icons.check, size: 14, color: AppColors.ink)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          // Task Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.mutedLight,
                    color: task.isDone
                        ? (isDark ? AppColors.mutedDark : AppColors.mutedLight)
                        : (isDark ? AppColors.textDark : AppColors.ink),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${task.when}${task.time.isNotEmpty ? ', ${task.time}' : ''} · ${task.category}',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PriorityBadge(priority: task.priority),
          const SizedBox(width: 4),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
            icon: Icon(
              Icons.close_rounded,
              size: 16,
              color: isDark ? AppColors.mutedDark : const Color(0xFFA9A9B0),
            ),
            onPressed: () => appState.deleteTask(task.id),
          ),
        ],
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context) {
    final titleController = TextEditingController();
    String selectedPriority = 'Medium';
    String selectedCategory = 'Dev';

    DevBottomSheet.show(
      context: context,
      title: 'New Task',
      actionLabel: 'Add Task',
      onAction: () {
        if (titleController.text.trim().isNotEmpty) {
          appState.addTask(
            title: titleController.text,
            when: 'Today',
            priority: selectedPriority,
            category: selectedCategory,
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
                controller: titleController,
                autofocus: true,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. Wire Ollama into the FRIDAY tool server',
                  hintStyle: TextStyle(
                    color: isDark
                        ? AppColors.mutedDark
                        : const Color(0xFFA9A9B0),
                  ),
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedPriority,
                      dropdownColor: isDark
                          ? AppColors.surfaceDark
                          : Colors.white,
                      style: TextStyle(
                        color: isDark ? AppColors.textDark : AppColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Priority',
                        labelStyle: TextStyle(
                          color: isDark
                              ? AppColors.mutedDark
                              : AppColors.mutedLight,
                        ),
                        filled: true,
                        fillColor: isDark
                            ? AppColors.surfaceCardDark
                            : Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: ['High', 'Medium', 'Low'].map((p) {
                        return DropdownMenuItem(value: p, child: Text(p));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedPriority = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      dropdownColor: isDark
                          ? AppColors.surfaceDark
                          : Colors.white,
                      style: TextStyle(
                        color: isDark ? AppColors.textDark : AppColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Category',
                        labelStyle: TextStyle(
                          color: isDark
                              ? AppColors.mutedDark
                              : AppColors.mutedLight,
                        ),
                        filled: true,
                        fillColor: isDark
                            ? AppColors.surfaceCardDark
                            : Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: ['Dev', 'Build', 'Study', 'Flutter', 'Design'].map(
                        (c) {
                          return DropdownMenuItem(value: c, child: Text(c));
                        },
                      ).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedCategory = val);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
