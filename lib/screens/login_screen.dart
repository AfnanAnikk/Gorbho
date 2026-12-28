import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/app_state.dart';
import '../models/onboarding_data.dart';
import '../theme/app_theme.dart';
import '../widgets/minimal_eye_icon.dart';
import '../widgets/onboarding_chrome.dart';
import 'forgot_password_screen.dart';
import 'main/main_shell_screen.dart';
import 'privacy_notice_screen.dart';
import 'signup_screen.dart';

/// Clean, modern Log in screen separated from Sign up (Light + Dark).
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.data,
  });

  final OnboardingData? data;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _enterMainApp() {
    Navigator.of(context).pushAndRemoveUntil(
      buildOnboardingRoute(const MainShellScreen()),
      (route) => false,
    );
  }

  void _onLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      AppState.instance.completeAuth(
        email: _emailController.text.trim(),
        provider: 'Email',
        onboardingData: widget.data,
      );
      _enterMainApp();
    }
  }

  void _onSocialLogin(String provider, String email) {
    FocusScope.of(context).unfocus();
    AppState.instance.completeAuth(
      email: email,
      provider: provider,
      onboardingData: widget.data,
    );
    _enterMainApp();
  }

  void _goToForgotPassword() {
    Navigator.of(context).push(
      buildOnboardingRoute(
        ForgotPasswordScreen(initialEmail: _emailController.text.trim()),
      ),
    );
  }

  void _goToSignup() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (context, animation, secondaryAnimation) =>
            SignupScreen(data: widget.data),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
    );
  }

  InputDecoration _inputDecoration({
    required AppPalette palette,
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w300,
        color: palette.textSecondary.withValues(alpha: palette.isDark ? 0.55 : 0.38),
        letterSpacing: 0.1,
      ),
      filled: true,
      fillColor: palette.fieldFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.border, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.brandPurple, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade300, width: 1.0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade400, width: 1.4),
      ),
      errorStyle: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: Colors.red.shade400,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final palette = AppPalette.of(context);
    final overlay = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: palette.background,
        body: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top purple gradient header with watermark logo.
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        palette.brandPurple
                            .withValues(alpha: palette.isDark ? 0.26 : 0.30),
                        palette.brandPurple
                            .withValues(alpha: palette.isDark ? 0.10 : 0.12),
                        palette.background,
                      ],
                      stops: const [0.0, 0.65, 1.0],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: SizedBox(
                      height: 142,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (canPop)
                            Positioned(
                              top: 4,
                              left: 4,
                              child: IconButton(
                                onPressed: () =>
                                    Navigator.of(context).maybePop(),
                                icon: Icon(
                                  Icons.arrow_back_rounded,
                                  color: palette.textPrimary,
                                  size: 24,
                                ),
                                splashRadius: 22,
                              ),
                            ),
                          Hero(
                            tag: 'gorbho-logo',
                            child: SizedBox(
                              width: 136,
                              height: 136,
                              child: Opacity(
                                opacity: palette.isDark ? 0.26 : 0.50,
                                child: Image.asset(
                                  'assets/images/Gorbho_Logo2.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Welcome back',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.7,
                                    height: 1.15,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Log in to continue your journey',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w400,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Social buttons (Google, Facebook, Apple).
                        _SocialOutlineButton(
                          leading: Image.asset(
                            'assets/images/google_logo.png',
                            width: 20,
                            height: 20,
                            fit: BoxFit.contain,
                          ),
                          label: 'Continue with Google',
                          onTap: () => _onSocialLogin(
                            'Google',
                            'nusrat.google@gorbho.app',
                          ),
                        ),
                        const SizedBox(height: 8),
                        _SocialOutlineButton(
                          leading: Image.asset(
                            'assets/images/facebook_logo.png',
                            width: 21,
                            height: 21,
                            fit: BoxFit.contain,
                          ),
                          label: 'Continue with Facebook',
                          onTap: () => _onSocialLogin(
                            'Facebook',
                            'nusrat.fb@gorbho.app',
                          ),
                        ),
                        const SizedBox(height: 8),
                        _SocialSolidButton(
                          backgroundColor: palette.isDark
                              ? Colors.white
                              : const Color(0xFF1A1625),
                          foregroundColor: palette.isDark
                              ? const Color(0xFF131019)
                              : Colors.white,
                          leading: Icon(
                            Icons.apple,
                            size: 20,
                            color: palette.isDark
                                ? const Color(0xFF131019)
                                : Colors.white,
                          ),
                          label: 'Continue with Apple',
                          onTap: () => _onSocialLogin(
                            'Apple',
                            'nusrat.apple@gorbho.app',
                          ),
                        ),
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: Divider(color: palette.border, thickness: 1),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              child: Text(
                                'or',
                                style: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w400,
                                  color: palette.textSecondary
                                      .withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(color: palette.border, thickness: 1),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Email
                        Text(
                          'Email',
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: palette.textPrimary,
                          ),
                          decoration: _inputDecoration(
                            palette: palette,
                            hint: 'name@example.com',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!value.contains('@')) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),

                        // Password
                        Text(
                          'Password',
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          keyboardType: TextInputType.visiblePassword,
                          autocorrect: false,
                          enableSuggestions: false,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _onLogin(),
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: palette.textPrimary,
                          ),
                          decoration: _inputDecoration(
                            palette: palette,
                            hint: '••••••••',
                            suffixIcon: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 4),
                              child: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                splashRadius: 18,
                                icon: MinimalEyeIcon(
                                  isHidden: _obscurePassword,
                                  size: 20,
                                  color: palette.isDark
                                      ? palette.textPrimary
                                      : Colors.black,
                                  strokeWidth: 1.6,
                                ),
                                onPressed: () {
                                  setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  );
                                },
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),

                        // Remember me & Forgot password
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: GestureDetector(
                                onTap: () => setState(
                                  () => _rememberMe = !_rememberMe,
                                ),
                                behavior: HitTestBehavior.opaque,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: Checkbox(
                                        value: _rememberMe,
                                        activeColor: palette.brandPurple,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        side: BorderSide(
                                          color: palette.border,
                                          width: 1.4,
                                        ),
                                        onChanged: (val) => setState(
                                          () => _rememberMe = val ?? false,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'Remember me',
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w400,
                                          color: palette.textMid,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: TextButton(
                                onPressed: _goToForgotPassword,
                                style: TextButton.styleFrom(
                                  foregroundColor: palette.linkPurple,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'Forgot password?',
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Pill primary button.
                        SizedBox(
                          height: 46,
                          child: ElevatedButton(
                            onPressed: _onLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: palette.brandPurple,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              'Log in',
                              style: GoogleFonts.inter(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Switch to Sign Up page.
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: palette.textMid,
                              ),
                            ),
                            GestureDetector(
                              onTap: _goToSignup,
                              child: Text(
                                'Sign up',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: palette.linkPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Finalized privacy footer.
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              buildOnboardingRoute(
                                const PrivacyNoticeScreen(),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.lock_rounded,
                                size: 13,
                                color:
                                    palette.brandPurple.withValues(alpha: 0.9),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Private & protected by',
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: palette.textSecondary
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                              ),
                              Transform.translate(
                                offset: const Offset(-12, 0),
                                child: Image.asset(
                                  'assets/images/Gorbho_English_Font.png',
                                  height: 50,
                                  fit: BoxFit.contain,
                                  color: palette.brandPurple,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _SocialOutlineButton extends StatelessWidget {
  const _SocialOutlineButton({
    required this.leading,
    required this.label,
    required this.onTap,
  });

  final Widget leading;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return SizedBox(
      height: 44,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: palette.surface,
          side: BorderSide(color: palette.border, width: 1.0),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Center(child: leading),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 174,
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialSolidButton extends StatelessWidget {
  const _SocialSolidButton({
    required this.leading,
    required this.label,
    required this.onTap,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final Widget leading;
  final String label;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Center(child: leading),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 174,
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
