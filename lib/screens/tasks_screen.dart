import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_card.dart';
import '../widgets/priority_badge.dart';
import '../widgets/progress_bar.dart';
import '../widgets/smooth_pill_bar.dart';

class TasksScreen extends StatefulWidget {
  final AppState appState;

  const TasksScreen({super.key, required this.appState});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _taskInputController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  String _selectedPriority = 'Medium';
  final String _selectedCategory = 'Dev';

  @override
  void dispose() {
    _taskInputController.dispose();
    _searchController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _submitNewTask() {
    final title = _taskInputController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please type a task description'),
          backgroundColor: AppColors.ink,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(99),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    widget.appState.addTask(
      title: title,
      when: widget.appState.taskFilter == 'Upcoming' ? 'Upcoming' : 'Today',
      priority: _selectedPriority,
      category: _selectedCategory,
    );
    _taskInputController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allTasks = widget.appState.tasks;
    final filtered = widget.appState.filteredTasks;
    final completedCount = allTasks.where((t) => t.isDone).length;
    final totalCount = allTasks.length;
    final completionPct = totalCount == 0
        ? 0
        : ((completedCount / totalCount) * 100).round();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Section (Header, Search, Filters, Stats)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Tasks',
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
                          icon: const Icon(
                            Icons.add,
                            size: 22,
                            color: AppColors.ink,
                          ),
                          onPressed: () {
                            _inputFocusNode.requestFocus();
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Search Bar
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceDark
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: isDark
                            ? AppColors.lineDark
                            : AppColors.lineLight,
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
                              color: isDark
                                  ? AppColors.textDark
                                  : AppColors.ink,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search your tasks...',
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
                                widget.appState.taskSearch = val;
                              });
                            },
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() {
                                widget.appState.taskSearch = '';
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

                  // Chips Filter with Smooth Sliding Pill
                  SmoothPillBar(
                    items: const ['All', 'Today', 'Upcoming', 'Completed'],
                    selectedItem: widget.appState.taskFilter,
                    onSelected: (filter) {
                      setState(() {
                        widget.appState.taskFilter = filter;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  // Overall Completion Card
                  DevCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$completedCount of $totalCount completed',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.textDark
                                    : AppColors.ink,
                              ),
                            ),
                            Text(
                              '$completionPct%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.mutedDark
                                    : AppColors.mutedLight,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        DevProgressBar(
                          percentage: completionPct.toDouble(),
                          height: 6,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Task List
            Expanded(
              child: AnimatedSwitcher(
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
                  key: ValueKey('task_list_${widget.appState.taskFilter}'),
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'No tasks match this filter.',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.mutedDark
                                  : AppColors.mutedLight,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 180),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final task = filtered[index];
                            return _buildTaskCard(task, isDark);
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Add Task Bar (Docked above the floating nav)
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 86),
        decoration: BoxDecoration(
          color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.lineDark : AppColors.lineLight,
              width: 1,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? AppColors.lineDark
                            : AppColors.lineLight,
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    child: TextField(
                      controller: _taskInputController,
                      focusNode: _inputFocusNode,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.textDark : AppColors.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: 'New task, e.g. Fix login bug',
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
                      onSubmitted: (_) => _submitNewTask(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.lineDark : AppColors.lineLight,
                      width: 1,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedPriority,
                      dropdownColor: isDark
                          ? AppColors.surfaceDark
                          : Colors.white,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textDark : AppColors.ink,
                      ),
                      items: ['High', 'Medium', 'Low'].map((p) {
                        return DropdownMenuItem(value: p, child: Text(p));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedPriority = val);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: _submitNewTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppColors.lime : AppColors.ink,
                  foregroundColor: isDark ? AppColors.ink : AppColors.lime,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                child: const Text(
                  '+ Add task',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(TaskModel task, bool isDark) {
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.statusDown,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 22,
        ),
      ),
      onDismissed: (_) {
        final removedTask = task;
        widget.appState.deleteTask(task.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deleted "${task.title}"'),
            backgroundColor: AppColors.ink,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(99),
            ),
            action: SnackBarAction(
              label: 'Undo',
              textColor: AppColors.lime,
              onPressed: () {
                widget.appState.restoreTask(removedTask);
              },
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppColors.lineDark : AppColors.lineLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            InkWell(
              onTap: () => widget.appState.toggleTask(task.id),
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: AppColors.mutedLight,
                      color: task.isDone
                          ? (isDark
                                ? AppColors.mutedDark
                                : AppColors.mutedLight)
                          : (isDark ? AppColors.textDark : AppColors.ink),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${task.when}${task.time.isNotEmpty ? ', ${task.time}' : ''} · ${task.category}',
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
              onPressed: () => widget.appState.deleteTask(task.id),
            ),
          ],
        ),
      ),
    );
  }
}
