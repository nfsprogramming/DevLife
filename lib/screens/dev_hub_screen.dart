import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/deployment_model.dart';
import '../models/dev_kit_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_sheet_modal.dart';
import '../widgets/custom_card.dart';
import '../widgets/smooth_pill_bar.dart';
import '../widgets/status_badge.dart';
import 'deployments_screen.dart';

class DevHubScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onOpenNewNote;

  const DevHubScreen({
    super.key,
    required this.appState,
    required this.onOpenNewNote,
  });

  @override
  State<DevHubScreen> createState() => _DevHubScreenState();
}

class _DevHubScreenState extends State<DevHubScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _hubView = 'All'; // 'All', 'Dev Kits', 'Deployments'
  String _deploymentPlatform = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _copyCommand(DevKitModel kit) {
    Clipboard.setData(ClipboardData(text: kit.command));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${kit.title} command copied to clipboard!'),
        backgroundColor: AppColors.ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        backgroundColor: AppColors.ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _launchUrlString(String rawUrl) async {
    final raw = rawUrl.trim();
    if (raw.isEmpty) return;
    final formatted = raw.startsWith('http://') || raw.startsWith('https://')
        ? raw
        : 'https://$raw';
    final uri = Uri.tryParse(formatted);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  IconData _getPlatformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'github':
      case 'git':
        return Icons.terminal_rounded;
      case 'supabase':
        return Icons.bolt_rounded;
      case 'gcp':
      case 'google cloud':
        return Icons.cloud_rounded;
      case 'firebase':
        return Icons.local_fire_department_rounded;
      case 'vercel':
        return Icons.change_history_rounded;
      case 'render':
        return Icons.dns_rounded;
      case 'formspree':
        return Icons.mark_email_read_rounded;
      case 'notion':
        return Icons.description_rounded;
      default:
        return Icons.public_rounded;
    }
  }

  Color _getPlatformColor(String platform) {
    switch (platform.toLowerCase()) {
      case 'github':
      case 'git':
        return const Color(0xFF8B949E);
      case 'supabase':
        return const Color(0xFF3ECF8E);
      case 'gcp':
      case 'google cloud':
        return const Color(0xFF4285F4);
      case 'firebase':
        return const Color(0xFFFFCA28);
      case 'vercel':
        return const Color(0xFFE0E0E0);
      case 'render':
        return const Color(0xFF46E3B7);
      case 'formspree':
        return const Color(0xFFFF5722);
      case 'notion':
        return const Color(0xFF90A4AE);
      default:
        return AppColors.lime;
    }
  }

  void _openDeploymentModal([DeploymentModel? existing]) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final urlController = TextEditingController(text: existing?.url ?? '');
    String platform =
        existing?.platform ??
        (_deploymentPlatform == 'All' ? 'GitHub' : _deploymentPlatform);
    String status = existing?.status ?? 'Not set';

    DevBottomSheet.show(
      context: context,
      title: existing == null ? 'Add Deployment' : 'Edit Deployment',
      actionLabel: existing == null ? 'Add Deployment' : 'Save Changes',
      onAction: () {
        final name = nameController.text.trim();
        final url = urlController.text.trim();
        if (name.isEmpty) return;

        if (existing == null) {
          widget.appState.addDeployment(
            name: name,
            platform: platform,
            url: url,
            status: status,
          );
        } else {
          widget.appState.updateDeployment(
            existing.copyWith(
              name: name,
              platform: platform,
              url: url,
              status: status,
            ),
          );
        }
      },
      content: StatefulBuilder(
        builder: (context, setModalState) {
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
                  labelText: 'App / Service Name',
                  hintText: 'e.g. Prenova AI or Folio Backend',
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
                controller: urlController,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  labelText: 'URL',
                  hintText: 'https://...',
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
                initialValue: platform,
                dropdownColor: isDark ? AppColors.surfaceDark : Colors.white,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  labelText: 'Platform',
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                items:
                    [
                      'GitHub',
                      'Supabase',
                      'GCP',
                      'Firebase',
                      'Vercel',
                      'Render',
                      'Formspree',
                      'Notion',
                      'Railway',
                    ].map((p) {
                      return DropdownMenuItem(value: p, child: Text(p));
                    }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setModalState(() => platform = val);
                  }
                },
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
                  labelText: 'Status',
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: ['Not set', 'Building', 'Live', 'Down'].map((s) {
                  return DropdownMenuItem(value: s, child: Text(s));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setModalState(() => status = val);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showJsonFormatter() {
    final inputController = TextEditingController();
    String formattedOutput = '';
    String errorMessage = '';

    DevBottomSheet.show(
      context: context,
      title: 'JSON Formatter',
      actionLabel: 'Format & Copy',
      onAction: () {
        final text = inputController.text.trim();
        if (text.isEmpty) return;

        try {
          final parsed = jsonDecode(text);
          final pretty = const JsonEncoder.withIndent('  ').convert(parsed);
          Clipboard.setData(ClipboardData(text: pretty));
          HapticFeedback.lightImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Formatted JSON copied to clipboard!'),
              backgroundColor: AppColors.ink,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          );
        } catch (e) {
          // Handled inside
        }
      },
      content: StatefulBuilder(
        builder: (context, setSheetState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: inputController,
                maxLines: 6,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Paste raw JSON string here...',
                  hintStyle: TextStyle(
                    color: isDark
                        ? AppColors.mutedDark
                        : const Color(0xFFA9A9B0),
                    fontSize: 12,
                  ),
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceCardDark : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppColors.lime : AppColors.ink,
                  foregroundColor: isDark ? AppColors.ink : AppColors.lime,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                child: const Text('Prettify Preview'),
                onPressed: () {
                  final text = inputController.text.trim();
                  if (text.isEmpty) return;
                  try {
                    final parsed = jsonDecode(text);
                    setSheetState(() {
                      formattedOutput = const JsonEncoder.withIndent('  ')
                          .convert(parsed);
                      errorMessage = '';
                    });
                  } catch (e) {
                    setSheetState(() {
                      errorMessage =
                          'Invalid JSON: ${e.toString().split('\n').first}';
                    });
                  }
                },
              ),
              if (errorMessage.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  style: const TextStyle(
                    color: AppColors.statusDown,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (formattedOutput.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  constraints: const BoxConstraints(maxHeight: 140),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF191A16)
                        : const Color(0xFFEFEFEA),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      formattedOutput,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: isDark ? AppColors.lime : AppColors.ink,
                      ),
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

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF262721) : const Color(0xFFF1F1EB),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: isDark ? AppColors.lineDark : AppColors.lineLight,
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: isDark ? AppColors.textDark : AppColors.ink,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textDark : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dev Kits data
    final allCategories = [
      'All',
      ...{...widget.appState.devKits.map((k) => k.category)},
    ];
    final kits = widget.appState.filteredKits;

    // Project Deployments data
    const deploymentPlatforms = [
      'All',
      'GitHub',
      'Supabase',
      'GCP',
      'Firebase',
      'Vercel',
      'Render',
      'Formspree',
      'Notion',
    ];
    final allDeps = widget.appState.deployments;
    final searchQuery = widget.appState.kitSearch.toLowerCase().trim();

    final filteredDeps = allDeps.where((d) {
      final matchesPlatform =
          _deploymentPlatform == 'All' ||
          d.platform.toLowerCase() == _deploymentPlatform.toLowerCase();
      final matchesSearch =
          searchQuery.isEmpty ||
          (d.name + d.platform + d.url).toLowerCase().contains(searchQuery);
      return matchesPlatform && matchesSearch;
    }).toList();

    final liveCount = allDeps.where((d) => d.status == 'Live').length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(
            left: 18,
            right: 18,
            top: 16,
            bottom: 120,
          ),
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Developer Hub',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: isDark ? AppColors.textDark : AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Everything you need to build and ship.',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.mutedDark
                            : AppColors.mutedLight,
                      ),
                    ),
                  ],
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              DeploymentsScreen(appState: widget.appState),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 14,
                            color: isDark ? AppColors.lime : AppColors.ink,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Full View',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.textDark
                                  : AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Capsule Search Bar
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
                        hintText: 'Search dev kits, deployments, commands...',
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
                          widget.appState.kitSearch = val;
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() {
                          widget.appState.kitSearch = '';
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

            const SizedBox(height: 12),

            // Top-Level Hub View Switcher
            SmoothPillBar(
              items: const ['All', 'Dev Kits', 'Deployments'],
              selectedItem: _hubView,
              height: 42,
              onSelected: (view) {
                setState(() {
                  _hubView = view;
                });
              },
            ),

            const SizedBox(height: 14),

            // ==========================================
            // SECTION 1: DEV KITS & STARTERS
            // ==========================================
            if (_hubView != 'Deployments') ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Starter Kits & Tooling',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: isDark ? AppColors.textDark : AppColors.ink,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF24261F)
                          : const Color(0xFFEFF3DE),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${kits.length} kits',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lime,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Category Chips Filter with Smooth Sliding Pill
              SmoothPillBar(
                items: allCategories,
                selectedItem: widget.appState.kitFilter,
                isExpanded: false,
                onSelected: (category) {
                  setState(() {
                    widget.appState.setKitFilter(category);
                  });
                },
              ),

              const SizedBox(height: 12),

              // 2-Column Grid of Dev Kits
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
                  key: ValueKey(
                    'kit_grid_${widget.appState.kitFilter}_${widget.appState.kitSearch}',
                  ),
                  child: kits.isEmpty
                      ? Container(
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 40,
                                color: isDark
                                    ? AppColors.mutedDark
                                    : AppColors.mutedLight,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No kits match your search',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.mutedDark
                                      : AppColors.mutedLight,
                                ),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 1.85,
                              ),
                          itemCount: kits.length,
                          itemBuilder: (context, index) {
                            final kit = kits[index];
                            return DevCard(
                              padding: const EdgeInsets.all(10),
                              onTap: () => _copyCommand(kit),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.ink,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      kit.iconText,
                                      style: const TextStyle(
                                        color: AppColors.lime,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          kit.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? AppColors.textDark
                                                : AppColors.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${kit.category} · tap copy',
                                          style: TextStyle(
                                            fontSize: 10,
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
                            );
                          },
                        ),
                ),
              ),
            ],

            // ==========================================
            // SECTION 2: COMPLETE PROJECT DEPLOYMENTS
            // ==========================================
            if (_hubView != 'Dev Kits') ...[
              if (_hubView == 'All') const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Project Deployments',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: isDark ? AppColors.textDark : AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${allDeps.length} services · $liveCount Live',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.mutedDark
                              : AppColors.mutedLight,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => _openDeploymentModal(),
                    icon: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.lime,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 20,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Segmented Platform Filter with Smooth Sliding Pill
              SmoothPillBar(
                items: deploymentPlatforms,
                selectedItem: _deploymentPlatform,
                isExpanded: false,
                onSelected: (platform) {
                  setState(() {
                    _deploymentPlatform = platform;
                  });
                },
              ),

              const SizedBox(height: 12),

              // Animated Deployments Grid / List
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
                  key: ValueKey(
                    'dep_grid_${_deploymentPlatform}_${widget.appState.kitSearch}',
                  ),
                  child: filteredDeps.isEmpty
                      ? Container(
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_off_rounded,
                                size: 38,
                                color: isDark
                                    ? AppColors.mutedDark
                                    : AppColors.mutedLight,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No deployments for $_deploymentPlatform.',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.mutedDark
                                      : AppColors.mutedLight,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: filteredDeps.map((dep) {
                            final icon = _getPlatformIcon(dep.platform);
                            final color = _getPlatformColor(dep.platform);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: DevCard(
                                padding: const EdgeInsets.all(12),
                                onTap: () => _launchUrlString(dep.url),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        // Platform Branded Icon Box
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? const Color(0xFF1E201B)
                                                : const Color(0xFFEBEBE5),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: color.withValues(
                                                alpha: 0.35,
                                              ),
                                              width: 1,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            icon,
                                            size: 18,
                                            color: color,
                                          ),
                                        ),
                                        const SizedBox(width: 10),

                                        // Service Name & Platform Subtitle
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                dep.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: isDark
                                                      ? AppColors.textDark
                                                      : AppColors.ink,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${dep.url.isNotEmpty ? dep.url : "No URL"} · ${dep.platform}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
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

                                        // Status Badge with 1-Tap Toggle
                                        StatusBadge(
                                          status: dep.status,
                                          onTap: () => widget.appState
                                              .cycleDeploymentStatus(dep.id),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 10),

                                    // Action Buttons Row
                                    Row(
                                      children: [
                                        if (dep.url.isNotEmpty) ...[
                                          _buildActionButton(
                                            label: 'Open',
                                            icon: Icons.open_in_new_rounded,
                                            isDark: isDark,
                                            onTap: () =>
                                                _launchUrlString(dep.url),
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        _buildActionButton(
                                          label: 'Copy link',
                                          icon: Icons.copy_rounded,
                                          isDark: isDark,
                                          onTap: () => _copyToClipboard(
                                            dep.url,
                                            '${dep.name} link',
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        _buildActionButton(
                                          label: 'Edit',
                                          icon: Icons.edit_outlined,
                                          isDark: isDark,
                                          onTap: () =>
                                              _openDeploymentModal(dep),
                                        ),
                                        const Spacer(),
                                        IconButton(
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 26,
                                            minHeight: 26,
                                          ),
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            size: 18,
                                            color: isDark
                                                ? AppColors.mutedDark
                                                : const Color(0xFFA9A9B0),
                                          ),
                                          onPressed: () => widget.appState
                                              .deleteDeployment(dep.id),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // ==========================================
            // SECTION 3: QUICK UTILITIES
            // ==========================================
            Text(
              'Quick utilities',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: isDark ? AppColors.textDark : AppColors.ink,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: DevCard(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    onTap: _showJsonFormatter,
                    child: Center(
                      child: Text(
                        'JSON Formatter',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textDark : AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DevCard(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    onTap: widget.onOpenNewNote,
                    child: Center(
                      child: Text(
                        'Code snippet note',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textDark : AppColors.ink,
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
}
