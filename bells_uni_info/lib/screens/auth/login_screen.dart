import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/loading_overlay.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _idCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref.read(authNotifierProvider.notifier).login(
          loginId: _idCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.listen(authNotifierProvider, (prev, next) {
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
      message: 'Signing you in...',
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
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
                // ── Branding ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.accent, AppColors.accentDark],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.school_rounded,
                            size: 36, color: AppColors.white),
                      ).animate().scale(
                            duration: 600.ms,
                            curve: Curves.elasticOut,
                          ),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.appName,
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ).animate().fadeIn(delay: 200.ms),
                      const SizedBox(height: 4),
                      Text(
                        'Student & Staff Portal',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 1.5,
                        ),
                      ).animate().fadeIn(delay: 300.ms),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ── Form card ─────────────────────────────────
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : AppColors.white,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32)),
                    ),
                    child: SingleChildScrollView(
                      padding:
                          const EdgeInsets.fromLTRB(24, 32, 24, 32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.login,
                              style:
                                  Theme.of(context).textTheme.headlineSmall,
                            ).animate().fadeIn(delay: 200.ms),
                            const SizedBox(height: 6),
                            Text(
                              'Enter your ID and password to continue.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ).animate().fadeIn(delay: 300.ms),
                            const SizedBox(height: 32),

                            // Verification ID
                            AppTextField(
                              label: AppStrings.verificationId,
                              hint: AppStrings.verificationIdHint,
                              controller: _idCtrl,
                              textInputAction: TextInputAction.next,
                              validator: Validators.verificationId,
                              prefixIcon: const Icon(Icons.badge_outlined,
                                  size: 20),
                            ).animate().fadeIn(delay: 350.ms).slideX(
                                  begin: -0.05,
                                  end: 0,
                                  duration: 400.ms,
                                  curve: Curves.easeOut,
                                ),
                            const SizedBox(height: 16),

                            // Password
                            AppTextField(
                              label: AppStrings.password,
                              controller: _passwordCtrl,
                              obscureText: true,
                              textInputAction: TextInputAction.done,
                              validator: Validators.password,
                              onSubmitted: (_) => _submit(),
                              prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 20),
                            ).animate().fadeIn(delay: 400.ms).slideX(
                                  begin: -0.05,
                                  end: 0,
                                  duration: 400.ms,
                                  curve: Curves.easeOut,
                                ),

                            const SizedBox(height: 28),

                            AppButton(
                              label: AppStrings.login,
                              onPressed: _submit,
                              isLoading: authState.isLoading,
                            ).animate().fadeIn(delay: 450.ms),

                            const SizedBox(height: 20),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(AppStrings.noAccount,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium),
                                GestureDetector(
                                  onTap: () => context.push('/register'),
                                  child: Text(
                                    AppStrings.registerHere,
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
                            ).animate().fadeIn(delay: 500.ms),

                            const SizedBox(height: 32),

                            Row(
                              children: [
                                const Expanded(child: Divider()),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Text('OR',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                ),
                                const Expanded(child: Divider()),
                              ],
                            ),

                            const SizedBox(height: 20),

                            AppButton(
                              label: 'Continue as Guest',
                              onPressed: () => context.go('/home'),
                              isOutlined: true,
                              icon: const Icon(Icons.person_outline_rounded,
                                  size: 18),
                            ).animate().fadeIn(delay: 550.ms),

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

