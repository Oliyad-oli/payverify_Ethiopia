import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/brand_mark.dart';
import '../../data/mock/mock_users.dart';
import '../../domain/models/user_role.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController(
    text: MockUsers.owner.phone,
  );
  final _passwordController = TextEditingController(
    text: MockUsers.demoPassword,
  );

  UserRole _selectedRole = UserRole.owner;
  bool _rememberMe = true;
  bool _submitting = false;
  bool _forgotOpen = false;
  bool _resetSent = false;
  String? _error;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _selectRole(UserRole role) {
    final user = MockUsers.byRole[role]!;
    setState(() {
      _selectedRole = role;
      _identifierController.text = user.phone;
      _passwordController.text = MockUsers.demoPassword;
      _error = null;
      _resetSent = false;
    });
  }

  Future<void> _quickDemoLogin(UserRole role) async {
    _selectRole(role);
    ref.read(authProvider.notifier).signInDemo(role);
    _goToRoleHome(role);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _resetSent = false;
    });
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final err = await ref
        .read(authProvider.notifier)
        .signIn(
          identifier: _identifierController.text,
          password: _passwordController.text,
          role: _selectedRole,
        );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (err != null) {
      setState(() => _error = err);
      return;
    }
    _goToRoleHome(_selectedRole);
  }

  void _goToRoleHome(UserRole role) {
    final route = switch (role) {
      UserRole.owner => AppRoutes.ownerHome,
      UserRole.manager => AppRoutes.managerHome,
      UserRole.cashier => AppRoutes.cashierHome,
    };
    context.go(route);
  }

  String? _validateIdentifier(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter your phone number or email address.';
    final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
    if (isEmail) return null;
    final phoneError = Validators.phone(v);
    if (phoneError != null) {
      return 'Enter a valid email or Ethiopian phone number (+251 9XX XXX XXX).';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900;
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _BrandPanel(isDark: isDark)),
                        const SizedBox(width: 24),
                        Expanded(child: _formCard(isDark)),
                      ],
                    );
                  }
                  return _formCard(isDark);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _formCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const BrandMark(size: 36),
              const SizedBox(width: 10),
              Text(
                AppConstants.appName,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Welcome back',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.navy,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Sign in to Selam Pharmacy or switch role to preview each dashboard.',
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Quick demo access (mock accounts)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _RoleChip(
                  label: 'Owner',
                  icon: Icons.storefront_outlined,
                  selected: _selectedRole == UserRole.owner,
                  onTap: () => _quickDemoLogin(UserRole.owner),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RoleChip(
                  label: 'Manager',
                  icon: Icons.manage_accounts_outlined,
                  selected: _selectedRole == UserRole.manager,
                  onTap: () => _quickDemoLogin(UserRole.manager),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RoleChip(
                  label: 'Cashier',
                  icon: Icons.point_of_sale_outlined,
                  selected: _selectedRole == UserRole.cashier,
                  onTap: () => _quickDemoLogin(UserRole.cashier),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  controller: _identifierController,
                  label: 'Phone number or email',
                  hint: '+251 9XX XXX XXX or email',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.alternate_email_rounded,
                  validator: _validateIdentifier,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: true,
                  enablePasswordToggle: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Password must be at least 6 characters.'
                      : null,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: Checkbox(
                        value: _rememberMe,
                        onChanged: (v) =>
                            setState(() => _rememberMe = v ?? false),
                        activeColor: AppColors.primaryDark,
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Remember me',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : const Color(0xFF344054),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() {
                        _forgotOpen = !_forgotOpen;
                        _resetSent = false;
                      }),
                      child: const Text(
                        'Forgot password?',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_forgotOpen)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primaryDark.withValues(alpha: 0.12)
                          : const Color(0xFFF0FBF8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? AppColors.primaryDark.withValues(alpha: 0.3)
                            : const Color(0xFFBFECE2),
                      ),
                    ),
                    child: _resetSent
                        ? Text(
                            'Simulated reset code sent to ${_identifierController.text.trim().isEmpty ? "your registered phone" : _identifierController.text.trim()}. (Demo only)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        : Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Send a 6-digit recovery code to your registered phone?',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.navy,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                height: 34,
                                child: ElevatedButton(
                                  onPressed: () =>
                                      setState(() => _resetSent = true),
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(0, 34),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                  ),
                                  child: const Text(
                                    'Send',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                AppButton(
                  label: _submitting ? 'Signing in...' : 'Log In',
                  onPressed: _submitting ? null : _submit,
                  isLoading: _submitting,
                  expand: true,
                  trailingIcon: Icons.arrow_forward_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Divider(),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'New business? ',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.register),
                    child: const Text(
                      'Create account',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () async {
                  await ref.read(onboardingSeenProvider.notifier).reset();
                  if (mounted) context.go(AppRoutes.onboarding);
                },
                child: Text(
                  'View product tour',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DemoCredentialsNote(isDark: isDark),
        ],
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF087F68), Color(0xFF087F68), Color(0xFF065948)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              BrandMark(size: 42),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PayVerify Ethiopia',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Know Every Payment Is Real.',
                      style: TextStyle(color: Color(0xFFCCF2E8), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          const Text(
            'Confirm real payments in seconds, not screenshots.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Built for Ethiopian shops, pharmacies, cafes, supermarkets, hotels, and wholesalers receiving Telebirr, CBE Birr, Awash Bank, Dashen Bank, and Bank of Abyssinia transfers.',
            style: TextStyle(
              color: Color(0xFFCCF2E8),
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.15)),
          const SizedBox(height: 18),
          const _Bullet(
            text: 'Owner account balance stays hidden from cashiers',
          ),
          const SizedBox(height: 12),
          const _Bullet(text: 'Every payment can only be claimed once'),
          const SizedBox(height: 12),
          const _Bullet(
            text: 'Flat monthly pricing · Zero setup fee · 14-day free trial',
          ),
          const Spacer(),
          Text(
            'Harar · Dire Dawa · Addis Ababa · Haramaya',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.verified_user_outlined,
          color: Color(0xFF6CE9A6),
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? (isDark
              ? AppColors.primaryDark.withValues(alpha: 0.2)
              : AppColors.primaryLight)
        : (isDark ? AppColors.darkSurface : Colors.white);
    final border = selected
        ? AppColors.primaryDark
        : (isDark ? AppColors.darkBorder : AppColors.border);
    final fg = selected
        ? (isDark ? const Color(0xFF6CE9A6) : AppColors.primaryDark)
        : (isDark ? AppColors.darkTextSecondary : const Color(0xFF344054));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoCredentialsNote extends StatelessWidget {
  const _DemoCredentialsNote({required this.isDark});
  final bool isDark;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceAlt : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Demo accounts (Phase A mock only)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Owner: owner@selampharmacy.et',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          Text(
            'Manager: manager@selampharmacy.et',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          Text(
            'Cashier: cashier@selampharmacy.et',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          SizedBox(height: 4),
          Text(
            'Password: PayVerify2026!',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
