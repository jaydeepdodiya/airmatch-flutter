import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../config/env_config.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSignUp = false;
  bool _obscurePassword = true;

  late final AnimationController _heroController;
  late final Animation<double> _heroFade;
  late final Animation<Offset> _formSlide;

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _heroFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _heroController, curve: Curves.easeOut),
    );
    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _heroController, curve: Curves.easeOutCubic),
    );
    _heroController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _heroController.dispose();
    super.dispose();
  }

  void _submitEmail() {
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<AuthBloc>();
    if (_isSignUp) {
      bloc.add(AuthEmailSignUpRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        displayName: _nameController.text.trim(),
      ));
    } else {
      bloc.add(AuthEmailSignInRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ));
    }
  }

  void _toggleMode() => setState(() {
        _isSignUp = !_isSignUp;
        _formKey.currentState?.reset();
      });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0F) : const Color(0xFFF7F7FA),
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (prev, curr) => prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          return CustomScrollView(
            physics: const ClampingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _Hero(fade: _heroFade)),
              SliverFillRemaining(
                hasScrollBody: false,
                child: FadeTransition(
                  opacity: _heroFade,
                  child: SlideTransition(
                    position: _formSlide,
                    child: _FormCard(
                      isSignUp: _isSignUp,
                      formKey: _formKey,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      nameController: _nameController,
                      obscurePassword: _obscurePassword,
                      onTogglePassword: () => setState(
                          () => _obscurePassword = !_obscurePassword),
                      onSubmit: _submitEmail,
                      onToggleMode: _toggleMode,
                      state: state,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Hero section ─────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  const _Hero({required this.fade});
  final Animation<double> fade;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeTransition(
      opacity: fade,
      child: Container(
        height: AppDimensions.heroHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppColors.gradientStartDark,
                    AppColors.gradientEndDark,
                    const Color(0xFF1A237E),
                  ]
                : [
                    AppColors.gradientStart,
                    AppColors.gradientEnd,
                    const Color(0xFF283593),
                  ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingLg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.flight_rounded,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingMd),
                Text(
                  AppStrings.appName,
                  style: GoogleFonts.poppins(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.5,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.tagline,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.8),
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

// ── Form card ─────────────────────────────────────────────────────────────────

class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.isSignUp,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.nameController,
    required this.obscurePassword,
    required this.onTogglePassword,
    required this.onSubmit,
    required this.onToggleMode,
    required this.state,
  });

  final bool isSignUp;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController nameController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;
  final VoidCallback onToggleMode;
  final AuthState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0A0A0F) : const Color(0xFFF7F7FA),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXl),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingLg,
        AppDimensions.paddingXl,
        AppDimensions.paddingLg,
        AppDimensions.paddingXl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isSignUp ? 'Create account' : 'Welcome back',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isSignUp
                ? 'Find your perfect airport travel companion.'
                : 'Sign in to continue your journey.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingXl),

          // Google sign-in
          if (state.firebaseReady) ...[
            _GoogleButton(isLoading: state.isLoading),
            const SizedBox(height: AppDimensions.paddingMd),
            _Divider(),
            const SizedBox(height: AppDimensions.paddingMd),
          ],

          // Firebase not configured warning
          if (!state.firebaseReady)
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingSm),
              decoration: BoxDecoration(
                color: cs.errorContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: cs.onErrorContainer, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.firebaseNotConfigured,
                      style: TextStyle(
                          color: cs.onErrorContainer, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

          // Email form
          Form(
            key: formKey,
            child: Column(
              children: [
                if (isSignUp) ...[
                  AppTextField(
                    controller: nameController,
                    label: AppStrings.displayName,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    textInputAction: TextInputAction.next,
                    validator: Validators.required,
                  ),
                  const SizedBox(height: AppDimensions.paddingMd),
                ],
                AppTextField(
                  controller: emailController,
                  label: AppStrings.email,
                  prefixIcon: const Icon(Icons.mail_outline_rounded),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                ),
                const SizedBox(height: AppDimensions.paddingMd),
                AppTextField(
                  controller: passwordController,
                  label: AppStrings.password,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  obscureText: obscurePassword,
                  textInputAction: TextInputAction.done,
                  validator: Validators.password,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: onTogglePassword,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.paddingXl),

          AppButton(
            label: isSignUp ? AppStrings.createAccount : AppStrings.signIn,
            isLoading: state.isLoading,
            onPressed:
                state.isLoading || !state.firebaseReady ? null : onSubmit,
          ),

          const SizedBox(height: AppDimensions.paddingMd),

          Center(
            child: TextButton(
              onPressed: onToggleMode,
              child: Text(
                isSignUp
                    ? AppStrings.alreadyHaveAccount
                    : AppStrings.newHereCreateAccount,
                style: TextStyle(
                  color: cs.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // Dev demo bypass
          if (EnvConfig.isDevelopment && state.firebaseReady) ...[
            const SizedBox(height: AppDimensions.paddingLg),
            Divider(color: cs.outlineVariant),
            const SizedBox(height: AppDimensions.paddingMd),
            Text(
              AppStrings.demoAuthHint,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXs),
            AppButton(
              label: AppStrings.continueAsDemo,
              variant: AppButtonVariant.outlined,
              isLoading: state.isLoading,
              onPressed: state.isLoading
                  ? null
                  : () => context
                      .read<AuthBloc>()
                      .add(const AuthDevBypassRequested()),
            ),
          ],
        ],
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.isLoading});
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: isLoading
          ? null
          : () => context.read<AuthBloc>().add(const AuthGoogleSignInRequested()),
      child: AnimatedOpacity(
        opacity: isLoading ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: AppDimensions.buttonHeight,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
            borderRadius:
                BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.black12,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.network(
                'https://www.google.com/favicon.ico',
                width: 20,
                height: 20,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.g_mobiledata, size: 24),
              ),
              const SizedBox(width: AppDimensions.paddingMd),
              Text(
                AppStrings.continueWithGoogle,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: Divider(color: cs.outlineVariant)),
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMd),
          child: Text(
            AppStrings.orUseEmail,
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
          ),
        ),
        Expanded(child: Divider(color: cs.outlineVariant)),
      ],
    );
  }
}
