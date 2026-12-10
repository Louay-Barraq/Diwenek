import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/legal.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../providers/auth_providers.dart';

/// Sign in / create an account. When the current user is anonymous, the
/// account is linked so their library is kept.
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = true;
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _done() {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
    showAppSnack(context, 'تم حفظ ديوانك في حسابك ✨');
  }

  Future<void> _run(Future<bool> Function() action) async {
    setState(() => _busy = true);
    try {
      if (await action()) _done();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitEmail() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(authRepositoryProvider);
    await _run(() async {
      if (_signUp) {
        await repo.signUpWithEmail(name: _name.text, email: _email.text, password: _password.text);
      } else {
        await repo.signInWithEmail(email: _email.text, password: _password.text);
      }
      return true;
    });
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      showAppSnack(context, 'اكتب بريدك الإلكتروني أولاً.', error: true);
      return;
    }
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (mounted) showAppSnack(context, 'أرسلنا رابط إعادة التعيين إلى $email');
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.textStyles;
    final user = ref.watch(authStateProvider).value;
    final upgrading = user?.isAnonymous ?? false;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          if (context.canPop())
            CircleIconButton(icon: Icons.close_rounded, label: 'إغلاق', onPressed: () => context.pop()),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            Center(
              child: Image.asset(
                !context.isDark ? 'assets/images/logo_ink.png' : 'assets/images/logo_paper.png',
                width: 72,
                height: 72,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              upgrading ? 'احفظ ديوانك' : (_signUp ? 'أنشئ حسابك' : 'مرحباً بعودتك'),
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              upgrading
                  ? 'اربط حساباً لتحتفظ بقصائدك وتستعيدها على أي جهاز.'
                  : 'سجّل الدخول لمزامنة بطاقاتك ومجموعاتك.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SegmentedControl<bool>(
              segments: const [(true, 'حساب جديد'), (false, 'لديّ حساب')],
              selected: _signUp,
              onChanged: (v) {
                if (!_busy) setState(() => _signUp = v);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(ref.read(authRepositoryProvider).signInWithGoogle),
              icon: const Icon(Icons.g_mobiledata, size: 28),
              label: const Text('المتابعة باستخدام Google'),
            ),
            const SizedBox(height: 20),
            Row(children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('أو بالبريد الإلكتروني', style: text.bodySmall),
              ),
              const Expanded(child: Divider()),
            ]),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  children: [
                    if (_signUp) ...[
                      TextFormField(
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline)),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.alternate_email)),
                      validator: (v) => (v == null || !v.contains('@') || !v.contains('.')) ? 'بريد إلكتروني غير صالح' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      textDirection: TextDirection.ltr,
                      autofillHints: [_signUp ? AutofillHints.newPassword : AutofillHints.password],
                      onFieldSubmitted: (_) => _submitEmail(),
                      decoration: InputDecoration(
                        labelText: 'كلمة المرور',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6) ? 'ستة أحرف على الأقل' : null,
                    ),
                  ],
                ),
              ),
            ),
            if (!_signUp)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(onPressed: _busy ? null : _forgotPassword, child: const Text('نسيت كلمة المرور؟')),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _submitEmail,
              child: _busy
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
                  : Text(_signUp ? 'إنشاء الحساب' : 'تسجيل الدخول'),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text.rich(
              TextSpan(
                text: 'بالمتابعة فإنك توافق على ',
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: () => Legal.open(Legal.terms),
                      child: Text('الشروط', style: TextStyle(color: c.accent, decoration: TextDecoration.underline)),
                    ),
                  ),
                  const TextSpan(text: ' و'),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: () => Legal.open(Legal.privacy),
                      child: Text('سياسة الخصوصية', style: TextStyle(color: c.accent, decoration: TextDecoration.underline)),
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: c.textSecondary),
            ),
            if (!context.canPop() && user == null) ...[
              const SizedBox(height: 12),
              Text(
                'الدخول كضيف غير متاح حالياً، لذا يلزم حساب لاستخدام ديوانك.',
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: c.goldText),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
