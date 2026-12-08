import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/legal.dart';
import '../../../../shared/widgets/common.dart';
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
    final theme = Theme.of(context);
    final user = ref.watch(authStateProvider).value;
    final upgrading = user?.isAnonymous ?? false;

    return Scaffold(
      appBar: AppBar(
        leading: context.canPop() ? const CloseButton() : null,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            Center(
              child: Image.asset(
                theme.brightness == Brightness.light ? 'assets/images/logo_ink.png' : 'assets/images/logo_paper.png',
                width: 72,
                height: 72,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              upgrading ? 'احفظ ديوانك' : (_signUp ? 'أنشئ حسابك' : 'مرحباً بعودتك'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              upgrading
                  ? 'اربط حساباً لتحتفظ بقصائدك وتستعيدها على أي جهاز.'
                  : 'سجّل الدخول لمزامنة بطاقاتك ومجموعاتك.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(ref.read(authRepositoryProvider).signInWithGoogle),
              icon: const Icon(Icons.g_mobiledata, size: 28),
              label: const Text('المتابعة باستخدام Google'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
            const SizedBox(height: 20),
            Row(children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('أو بالبريد الإلكتروني', style: theme.textTheme.bodySmall),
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
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: _busy
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
                  : Text(_signUp ? 'إنشاء الحساب' : 'تسجيل الدخول'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => setState(() => _signUp = !_signUp),
              child: Text(_signUp ? 'لديك حساب؟ سجّل الدخول' : 'ليس لديك حساب؟ أنشئ واحداً'),
            ),
            const SizedBox(height: 16),
            Text.rich(
              TextSpan(
                text: 'بالمتابعة فإنك توافق على ',
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: () => Legal.open(Legal.terms),
                      child: Text('الشروط', style: TextStyle(color: theme.colorScheme.primary, decoration: TextDecoration.underline)),
                    ),
                  ),
                  const TextSpan(text: ' و'),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: () => Legal.open(Legal.privacy),
                      child: Text('سياسة الخصوصية', style: TextStyle(color: theme.colorScheme.primary, decoration: TextDecoration.underline)),
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (!context.canPop() && user == null) ...[
              const SizedBox(height: 12),
              Text(
                'الدخول كضيف غير متاح حالياً، لذا يلزم حساب لاستخدام ديوانك.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: BrandColors.goldText),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
