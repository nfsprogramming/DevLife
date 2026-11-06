import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/deployment_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_sheet_modal.dart';
import '../widgets/custom_card.dart';
import '../widgets/smooth_pill_bar.dart';
import '../widgets/status_badge.dart';

class DeploymentsScreen extends StatefulWidget {
  final AppState appState;

  const DeploymentsScreen({super.key, required this.appState});

  @override
  State<DeploymentsScreen> createState() => _DeploymentsScreenState();
}

class _DeploymentsScreenState extends State<DeploymentsScreen> {
  void _openDeploymentModal([DeploymentModel? existing]) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final urlController = TextEditingController(text: existing?.url ?? '');
    String platform = existing?.platform ?? 'Vercel';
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
                  labelText: 'App Name',
                  hintText: 'e.g. StudyMate AI PRO',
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
                  hintText: 'https://your-app.vercel.app',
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
                      'Vercel',
                      'Render',
                      'Supabase',
                      'GitHub',
                      'GCP',
                      'Railway',
                      'Firebase',
                      'Formspree',
                      'Notion',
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allDeps = widget.appState.deployments;
    final filtered = widget.appState.filteredDeployments;
    final liveCount = allDeps.where((d) => d.status == 'Live').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deployments'),
        actions: [
          IconButton(
            icon: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.lime,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, size: 20, color: AppColors.ink),
            ),
            onPressed: () => _openDeploymentModal(),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(
            left: 18,
            right: 18,
            top: 8,
            bottom: 90,
          ),
          children: [
            Text(
              'Your apps, links and services in one place.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
              ),
            ),
            const SizedBox(height: 14),

            // Segmented Platform Filter with Smooth Sliding Pill
            SmoothPillBar(
              items: const [
                'All',
                'Vercel',
                'Render',
                'Supabase',
                'GitHub',
                'GCP',
                'Firebase',
                'Formspree',
                'Notion',
              ],
              selectedItem: widget.appState.deploymentFilter,
              isExpanded: false,
              onSelected: (platform) {
                setState(() {
                  widget.appState.deploymentFilter = platform;
                });
              },
            ),

            const SizedBox(height: 12),

            // Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatTile(
                    count: '${allDeps.length}',
                    label: 'Saved apps',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatTile(
                    count: '$liveCount',
                    label: 'Live',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatTile(
                    count: 'Manual',
                    label: 'Status toggle',
                    isDark: isDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.03),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey('dep_list_${widget.appState.deploymentFilter}'),
                child: Column(
                  children: [
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'Nothing saved for this platform. Tap + to add one.',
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
                      ...filtered.map((dep) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DevCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      dep.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.textDark
                                            : AppColors.ink,
                                      ),
                                    ),
                                    StatusBadge(
                                      status: dep.status,
                                      onTap: () => widget.appState
                                          .cycleDeploymentStatus(dep.id),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${dep.url.isNotEmpty ? dep.url : "No URL set"} · ${dep.platform}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? AppColors.mutedDark
                                        : AppColors.mutedLight,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    if (dep.url.isNotEmpty) ...[
                                      _buildActionButton(
                                        label: 'Open link',
                                        isDark: isDark,
                                        onTap: () async {
                                          final raw = dep.url.trim();
                                          final formatted =
                                              raw.startsWith('http://') ||
                                                  raw.startsWith('https://')
                                              ? raw
                                              : 'https://$raw';
                                          final uri = Uri.tryParse(formatted);
                                          if (uri != null &&
                                              (uri.scheme == 'http' ||
                                                  uri.scheme == 'https')) {
                                            if (await canLaunchUrl(uri)) {
                                              await launchUrl(
                                                uri,
                                                mode: LaunchMode
                                                    .externalApplication,
                                              );
                                            }
                                          }
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    _buildActionButton(
                                      label: 'Edit',
                                      isDark: isDark,
                                      onTap: () => _openDeploymentModal(dep),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildActionButton(
                                      label: 'Copy URL',
                                      isDark: isDark,
                                      onTap: () => _copyToClipboard(
                                        dep.url,
                                        '${dep.name} URL',
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 24,
                                        minHeight: 24,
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
                      }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: () => _openDeploymentModal(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppColors.lime : AppColors.ink,
                  foregroundColor: isDark ? AppColors.ink : AppColors.lime,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                child: const Text(
                  '+ Add deployment',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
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
              fontSize: 16,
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

  Widget _buildActionButton({
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceCardDark : AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textDark : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
