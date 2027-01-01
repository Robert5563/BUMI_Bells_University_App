import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/group_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/group_tile.dart';

class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsProvider);
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAdmin = currentUser?.isAdmin == true;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text(
          'My Groups',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
        ),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Create group',
              onPressed: () => context.push('/groups/create'),
            ),
        ],
      ),
      body: groupsAsync.when(
        data: (groups) {
          // Separate by type for grouped display
          final broadcasts =
              groups.where((g) => g.type == GroupType.broadcast).toList();
          final regular =
              groups.where((g) => g.type != GroupType.broadcast).toList();

          if (groups.isEmpty) return _EmptyGroups(isAdmin: isAdmin);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              if (regular.isNotEmpty) ...[
                _SectionHeader(label: 'Groups', isDark: isDark),
                const SizedBox(height: 8),
                ...regular.asMap().entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GroupTile(
                          group: e.value,
                          onTap: () => context.push(
                              '/chat/${e.value.id}',
                              extra: e.value),
                        )
                            .animate(delay: (e.key * 50).ms)
                            .fadeIn()
                            .slideY(begin: 0.08, end: 0),
                      ),
                    ),
              ],
              if (broadcasts.isNotEmpty) ...[
                const SizedBox(height: 12),
                _SectionHeader(label: 'Broadcast Channels', isDark: isDark),
                const SizedBox(height: 8),
                ...broadcasts.asMap().entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GroupTile(
                          group: e.value,
                          onTap: () => context.push(
                              '/chat/${e.value.id}',
                              extra: e.value),
                        )
                            .animate(
                                delay:
                                    ((regular.length + e.key) * 50).ms)
                            .fadeIn()
                            .slideY(begin: 0.08, end: 0),
                      ),
                    ),
              ],
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e',
              style: const TextStyle(color: AppColors.error)),
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/groups/create'),
              backgroundColor: AppColors.secondary,
              icon: const Icon(Icons.group_add_rounded, color: Colors.white),
              label: Text(
                'Create Group',
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w600, color: Colors.white),
              ),
            )
          : null,
    );
  }
}

// ─── Section header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final bool isDark;
  const _SectionHeader({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: GoogleFonts.outfit(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyGroups extends StatelessWidget {
  final bool isAdmin;
  const _EmptyGroups({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.forum_outlined,
            size: 56,
            color: isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'No groups yet',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isAdmin
                ? 'Tap the button below to create the first group.'
                : 'Groups will appear here once admin creates them.',
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          if (isAdmin) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => context.push('/groups/create'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create Group'),
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary),
            ),
          ],
        ],
      ),
    );
  }
}
