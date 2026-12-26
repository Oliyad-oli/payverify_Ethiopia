import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/brand_mark.dart';
import '../../shared/providers/app_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0;
  bool _submitted = false;
  String? _error;

  // Step 1
  final _businessName = TextEditingController();
  final _ownerName = TextEditingController();
  final _phone = TextEditingController(text: '+251 ');
  final _email = TextEditingController();
  final _location = TextEditingController();
  final _city = TextEditingController(text: 'Harar');
  String _businessType = 'Pharmacy';

  // Step 2
  final _branches = TextEditingController(text: '1');
  final _counters = TextEditingController(text: '2');
  final _cashiers = TextEditingController(text: '2');
  final _receivingPhoneModel = TextEditingController(
    text: 'Samsung Galaxy A15 (Android 14)',
  );

  // Step 3
  final Set<String> _providers = {'Telebirr', 'CBE Birr', 'CBE'};

  // Step 4
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _acceptedTerms = false;

  static const _steps = [
    'Business Info',
    'Structure',
    'Payment Methods',
    'Create Account',
  ];
  static const _providerOptions = <(String, String, String)>[
    ('Telebirr', '127', 'Ethio Telecom instant wallet alerts'),
    ('CBE Birr', 'CBEBirr', 'Commercial Bank mobile money'),
    ('CBE', 'CBE', 'CBE account-to-account transfers'),
    ('Awash Bank', 'AwashBank', 'Awash Bank transfer alerts'),
    ('Dashen Bank', 'DashenBank', 'Dashen & Amole confirmations'),
    ('Bank of Abyssinia', 'BOA', 'BOA transfer confirmations'),
  ];

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  @override
  void dispose() {
    for (final c in [
      _businessName,
      _ownerName,
      _phone,
      _email,
      _location,
      _city,
      _branches,
      _counters,
      _cashiers,
      _receivingPhoneModel,
      _password,
      _confirmPassword,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _loadDraft() {
    final raw = ref.read(localStorageServiceProvider).getRegistrationDraft();
    if (raw == null) return;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      _businessName.text = (m['businessName'] as String?) ?? '';
      _businessType = (m['businessType'] as String?) ?? _businessType;
      _ownerName.text = (m['ownerName'] as String?) ?? '';
      _phone.text = (m['phone'] as String?) ?? _phone.text;
      _email.text = (m['email'] as String?) ?? '';
      _location.text = (m['location'] as String?) ?? '';
      _city.text = (m['city'] as String?) ?? _city.text;
      _branches.text = (m['branches'] as String?) ?? _branches.text;
      _counters.text = (m['counters'] as String?) ?? _counters.text;
      _cashiers.text = (m['cashiers'] as String?) ?? _cashiers.text;
      _receivingPhoneModel.text =
          (m['receivingPhoneModel'] as String?) ?? _receivingPhoneModel.text;
      final providers = (m['providers'] as List?)?.cast<String>();
      if (providers != null && providers.isNotEmpty) {
        _providers
          ..clear()
          ..addAll(providers);
      }
      _step = ((m['step'] as num?)?.toInt() ?? 0).clamp(0, 3);
      setState(() {});
    } catch (_) {
      // Ignore bad draft.
    }
  }

  Future<void> _saveDraft() async {
    final data = <String, dynamic>{
      'businessName': _businessName.text,
      'businessType': _businessType,
      'ownerName': _ownerName.text,
      'phone': _phone.text,
      'email': _email.text,
      'location': _location.text,
      'city': _city.text,
      'branches': _branches.text,
      'counters': _counters.text,
      'cashiers': _cashiers.text,
      'receivingPhoneModel': _receivingPhoneModel.text,
      'providers': _providers.toList(),
      'step': _step,
    };
    await ref
        .read(localStorageServiceProvider)
        .saveRegistrationDraft(jsonEncode(data));
  }

  bool _validateStep() {
    setState(() => _error = null);
    if (_step == 0) {
      if (!_formKey.currentState!.validate()) return false;
      return true;
    }
    if (_step == 1) {
      if (!_formKey.currentState!.validate()) return false;
      return true;
    }
    if (_step == 2) {
      if (_providers.isEmpty) {
        setState(
          () => _error = 'Select at least one payment method to monitor.',
        );
        return false;
      }
      return true;
    }
    if (_step == 3) {
      if (!_formKey.currentState!.validate()) return false;
      if (!_acceptedTerms) {
        setState(
          () => _error =
              'Please accept the terms and privacy commitments to continue.',
        );
        return false;
      }
      return true;
    }
    return true;
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    if (!_validateStep()) return;
    if (_step < 3) {
      setState(() => _step += 1);
      await _saveDraft();
      return;
    }
    await _saveDraft();
    await ref.read(localStorageServiceProvider).clearRegistrationDraft();
    if (mounted) setState(() => _submitted = true);
  }

  Future<void> _back() async {
    FocusScope.of(context).unfocus();
    if (_step == 0) {
      context.go(AppRoutes.login);
      return;
    }
    setState(() => _step -= 1);
    await _saveDraft();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 32),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'PayVerify Ethiopia',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppColors.navy,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.login),
                        child: const Text('Back to login'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (_submitted)
                    _SuccessCard(
                      isDark: isDark,
                      businessName: _businessName.text.trim(),
                      ownerName: _ownerName.text.trim(),
                      onGoLogin: () => context.go(AppRoutes.login),
                    )
                  else ...[
                    _ProgressHeader(step: _step, steps: _steps),
                    const SizedBox(height: 14),
                    AppCard(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _titleForStep(_step),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _subtitleForStep(_step),
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: KeyedSubtree(
                                key: ValueKey(_step),
                                child: _buildStep(isDark),
                              ),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: AppButton(
                                    label: _step == 0 ? 'Cancel' : 'Back',
                                    variant: AppButtonVariant.outline,
                                    onPressed: _back,
                                    expand: true,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AppButton(
                                    label: _step == 3
                                        ? 'Create Account'
                                        : 'Continue',
                                    onPressed: _next,
                                    expand: true,
                                    trailingIcon: Icons.arrow_forward_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _titleForStep(int step) => switch (step) {
    0 => 'Register your business',
    1 => 'Business structure',
    2 => 'Select payment methods',
    _ => 'Create your owner account',
  };

  String _subtitleForStep(int step) => switch (step) {
    0 => 'Start your 14-day free trial with zero setup fee.',
    1 => 'Tell us how many counters and receiving phones you operate.',
    2 => 'Choose the approved notification senders your shop accepts.',
    _ => 'Set a secure password for owner access.',
  };

  Widget _buildStep(bool isDark) {
    switch (_step) {
      case 0:
        return Column(
          children: [
            _twoCol(
              AppTextField(
                controller: _businessName,
                label: 'Business name',
                hint: 'e.g., Selam Pharmacy',
                validator: (v) =>
                    Validators.required(v, fieldName: 'Business name'),
              ),
              _DropdownField(
                label: 'Business type',
                value: _businessType,
                items: AppConstants.businessCategories,
                onChanged: (v) => setState(() => _businessType = v),
              ),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _ownerName,
              label: "Owner's full name",
              hint: 'Full name',
              validator: (v) => Validators.required(v, fieldName: 'Owner name'),
            ),
            const SizedBox(height: 14),
            _twoCol(
              AppTextField(
                controller: _phone,
                label: 'Phone number',
                hint: '+251 9XX XXX XXX',
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              AppTextField(
                controller: _email,
                label: 'Email address',
                hint: 'owner@shop.et',
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? null
                    : Validators.email(v),
              ),
            ),
            const SizedBox(height: 14),
            _twoCol(
              AppTextField(
                controller: _location,
                label: 'Business location',
                hint: 'Street / landmark',
                validator: (v) => Validators.required(v, fieldName: 'Location'),
              ),
              AppTextField(
                controller: _city,
                label: 'City',
                hint: 'Harar, Dire Dawa, Addis Ababa...',
              ),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _twoCol(
              AppTextField(
                controller: _branches,
                label: 'Number of branches',
                keyboardType: TextInputType.number,
                validator: (v) => _minNumber(v, 1, 'Branches'),
              ),
              AppTextField(
                controller: _counters,
                label: 'Number of counters',
                keyboardType: TextInputType.number,
                validator: (v) => _minNumber(v, 1, 'Counters'),
              ),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _cashiers,
              label: 'Number of cashiers',
              keyboardType: TextInputType.number,
              validator: (v) => _minNumber(v, 1, 'Cashiers'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _receivingPhoneModel,
              label: 'Receiving Android phone model & OS',
              hint: 'e.g., Samsung Galaxy A15 (Android 14)',
              validator: (v) =>
                  Validators.required(v, fieldName: 'Receiving phone info'),
            ),
            const SizedBox(height: 10),
            const Text(
              'No new hardware required. PayVerify runs alongside the Android phone that already receives your payment confirmations.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        );
      case 2:
        return Column(
          children: [
            for (final opt in _providerOptions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () => setState(() {
                    if (_providers.contains(opt.$1)) {
                      _providers.remove(opt.$1);
                    } else {
                      _providers.add(opt.$1);
                    }
                  }),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _providers.contains(opt.$1)
                          ? (isDark
                                ? AppColors.primaryDark.withValues(alpha: 0.14)
                                : const Color(0xFFF0FBF8))
                          : (isDark ? AppColors.darkSurfaceAlt : Colors.white),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _providers.contains(opt.$1)
                            ? AppColors.primaryDark
                            : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                opt.$1,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                opt.$3,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.muted,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            opt.$2,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          _providers.contains(opt.$1)
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: _providers.contains(opt.$1)
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              controller: _password,
              label: 'Password',
              hint: 'At least 8 characters',
              obscureText: true,
              enablePasswordToggle: true,
              validator: Validators.password,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _confirmPassword,
              label: 'Confirm password',
              hint: 'Re-enter password',
              obscureText: true,
              enablePasswordToggle: true,
              validator: (v) => Validators.confirmPassword(v, _password.text),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _acceptedTerms,
                  onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                  activeColor: AppColors.primaryDark,
                ),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      'I agree to the Terms and Privacy commitments. I understand PayVerify verifies payment confirmations and does not transfer or hold customer money.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              businessName: _businessName.text,
              businessType: _businessType,
              ownerName: _ownerName.text,
              phone: _phone.text,
              city: _city.text,
              branches: _branches.text,
              counters: _counters.text,
              cashiers: _cashiers.text,
              providers: _providers.toList(),
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _twoCol(Widget left, Widget right) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(children: [left, const SizedBox(height: 14), right]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: left),
            const SizedBox(width: 14),
            Expanded(child: right),
          ],
        );
      },
    );
  }

  String? _minNumber(String? value, int min, String name) {
    final v = int.tryParse((value ?? '').trim());
    if (v == null || v < min) return '$name must be at least $min.';
    return null;
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.step, required this.steps});
  final int step;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = (((step + 1) / steps.length) * 100).round();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: 'Step ${step + 1} of ${steps.length}: ',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: steps[step],
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              '$pct%',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(steps.length, (i) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i == steps.length - 1 ? 0 : 8),
                height: 6,
                decoration: BoxDecoration(
                  color: i <= step
                      ? AppColors.primaryDark
                      : (isDark
                            ? AppColors.darkSurfaceAlt
                            : const Color(0xFFEAECF0)),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          items: [
            for (final item in items)
              DropdownMenuItem(
                value: item,
                child: Text(item, style: const TextStyle(fontSize: 14)),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
          decoration: const InputDecoration(),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.businessName,
    required this.businessType,
    required this.ownerName,
    required this.phone,
    required this.city,
    required this.branches,
    required this.counters,
    required this.cashiers,
    required this.providers,
  });
  final String businessName;
  final String businessType;
  final String ownerName;
  final String phone;
  final String city;
  final String branches;
  final String counters;
  final String cashiers;
  final List<String> providers;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              k,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v.isEmpty ? '-' : v,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceAlt : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Registration summary',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          row('Business', businessName),
          row('Type', businessType),
          row('Owner', ownerName),
          row('Phone', phone),
          row('City', city),
          row(
            'Structure',
            '$branches branch(es), $counters counter(s), $cashiers cashier(s)',
          ),
          row('Providers', providers.join(', ')),
        ],
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({
    required this.isDark,
    required this.businessName,
    required this.ownerName,
    required this.onGoLogin,
  });
  final bool isDark;
  final String businessName;
  final String ownerName;
  final VoidCallback onGoLogin;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Business account ready (demo)',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.navy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${businessName.isEmpty ? "Your business" : businessName} has been saved locally for this prototype. No real account was created and no backend was connected.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          const _SuccessLine(text: '14-day free trial (prototype state)'),
          const _SuccessLine(text: 'Zero setup fee'),
          const _SuccessLine(
            text: 'Role-based access: Owner / Manager / Cashier',
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Go to sign in',
            onPressed: onGoLogin,
            expand: true,
            icon: Icons.login_rounded,
          ),
          const SizedBox(height: 8),
          Text(
            'Owner: ${ownerName.isEmpty ? "—" : ownerName}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessLine extends StatelessWidget {
  const _SuccessLine({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_rounded,
            size: 18,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
