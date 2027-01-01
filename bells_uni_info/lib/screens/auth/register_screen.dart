import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/auth/role_badge.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/loading_overlay.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _lookingUp = false;

  @override
  void dispose() {
    _idCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _onIdChanged(String val) async {
    if (val.trim().length >= 3) {
      setState(() => _lookingUp = true);
      await ref
          .read(authNotifierProvider.notifier)
          .lookupVerificationId(val.trim());
      setState(() => _lookingUp = false);
    } else {
      ref.read(authNotifierProvider.notifier).clearError();
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref.read(authNotifierProvider.notifier).register(
          loginId: _idCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final preview = authState.previewUser;

    ref.listen(authNotifierProvider, (_, next) {
      if (next.isSuccess) context.go('/dashboard');
      if (next.hasError && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!,
                style: GoogleFonts.outfit(color: Colors.white)),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(16),
          ),
        );
        ref.read(authNotifierProvider.notifier).clearError();
      }
    });

    return LoadingOverlay(
      isLoading: authState.isLoading,
      message: 'Creating your account...',
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? const LinearGradient(
                    colors: [AppColors.darkBg, AppColors.darkSurface])
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0A1628), Color(0xFF1E3A5F)],
                  ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // ── Top bar ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 24, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: AppColors.white, size: 20),
                        onPressed: () => context.pop(),
                      ),
                      const SizedBox(width: 4),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.register,
                            style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                          Text(
                            'ID is verified automatically',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ── Form card ─────────────────────────────────
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : AppColors.white,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32)),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Create Account',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall),
                            const SizedBox(height: 4),
                            Text(
                              'Enter your matric / staff / admin ID and set a password.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 28),

                            // ── ID field ──────────────────────
                            AppTextField(
                              label: AppStrings.verificationId,
                              hint: AppStrings.verificationIdHint,
                              controller: _idCtrl,
                              validator: Validators.verificationId,
                              textInputAction: TextInputAction.next,
                              onChanged: _onIdChanged,
                              prefixIcon: const Icon(Icons.badge_outlined,
                                  size: 20),
                              suffixIcon: _lookingUp
                                  ? const Padding(
                                      padding: EdgeInsets.all(12),
                                      child: SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                    )
                                  : null,
                            ).animate().fadeIn(delay: 150.ms),

                            // ── Live preview ──────────────────
                            if (preview != null) ...[
                              const SizedBox(height: 12),
                              _PreviewCard(preview: preview, isDark: isDark),
                            ],

                            const SizedBox(height: 16),

                            // ── Password ──────────────────────
                            AppTextField(
                              label: AppStrings.password,
                              controller: _passwordCtrl,
                              obscureText: true,
                              validator: Validators.password,
                              textInputAction: TextInputAction.next,
                              prefixIcon: const Icon(
                                  Icons.lock_outline_rounded, size: 20),
                            ).animate().fadeIn(delay: 200.ms),
                            const SizedBox(height: 14),

                            // ── Confirm password ──────────────
                            AppTextField(
                              label: AppStrings.confirmPassword,
                              controller: _confirmCtrl,
                              obscureText: true,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submit(),
                              validator: (v) => Validators.confirmPassword(
                                  v, _passwordCtrl.text),
                              prefixIcon: const Icon(
                                  Icons.lock_outline_rounded, size: 20),
                            ).animate().fadeIn(delay: 250.ms),

                            const SizedBox(height: 28),

                            AppButton(
                              label: AppStrings.register,
                              onPressed: _submit,
                              isLoading: authState.isLoading,
                            ).animate().fadeIn(delay: 300.ms),

                            const SizedBox(height: 18),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(AppStrings.hasAccount,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium),
                                GestureDetector(
                                  onTap: () => context.pop(),
                                  child: Text(
                                    AppStrings.signInHere,
                                    style: GoogleFonts.outfit(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.accentLight
                                          : AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ).animate().fadeIn(delay: 350.ms),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Live preview card ────────────────────────────────────────────────────────

class _PreviewCard extends StatelessWidget {
  final dynamic preview;
  final bool isDark;
  const _PreviewCard({required this.preview, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final role = UserRoleExtension.fromString(preview.role as String);
    final position =
        StaffPositionExtension.fromString(preview.position as String?);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: AppColors.success.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.success, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Found: ${preview.name}',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    RoleBadge(role: role, position: position, small: true),
                    if (preview.department != null)
                      _Chip(label: preview.department!, isDark: isDark),
                    if (preview.level != null)
                      _Chip(label: preview.level!, isDark: isDark),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.15, end: 0);
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool isDark;
  const _Chip({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBorder : AppColors.surface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: isDark
              ? AppColors.textDarkSecondary
              : AppColors.textSecondary,
        ),
      ),
    );
  }
}
