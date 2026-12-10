import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/theme/theme_context.dart';
import '../../../shared/widgets/ui/ui.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/presentation/providers/auth_providers.dart';

// Confirm-then-act flows for the Account tab. Kept apart from the page so
// the page only lays out sections.

Future<void> confirmSignOut(BuildContext context, WidgetRef ref) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('تسجيل الخروج؟'),
      content: const Text('ستبقى قصائدك محفوظة في حسابك، ويمكنك استعادتها بتسجيل الدخول مجدداً.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('خروج')),
      ],
    ),
  );
  if (ok != true) return;
  try {
    await ref.read(authRepositoryProvider).signOut();
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e);
  }
}

Future<void> confirmDeleteAccount(BuildContext context, WidgetRef ref, AppUser? user) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('حذف الحساب نهائياً؟'),
      content: const Text(
        'سيتم حذف كل بطاقاتك ومجموعاتك وحسابك بشكل نهائي ولا يمكن التراجع.\n'
        'ملاحظة: حذف الحساب لا يلغي اشتراك برو، ألغِه من Google Play.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: c.colors.destructive),
          onPressed: () => Navigator.pop(c, true),
          child: const Text('احذف'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;

  final repo = ref.read(authRepositoryProvider);
  final nav = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const BusyOverlay(message: 'جارٍ حذف بياناتك...'),
  );
  try {
    try {
      await repo.deleteAccount();
    } on ReauthRequiredException {
      nav.pop();
      if (!context.mounted) return;
      final reauthed = await _reauthenticate(context, repo, user);
      if (!reauthed || !context.mounted) return;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const BusyOverlay(message: 'جارٍ حذف بياناتك...'),
      );
      await repo.deleteAccount();
    }
    nav.pop();
    if (context.mounted) showAppSnack(context, 'تم حذف حسابك وبياناتك.');
  } catch (e) {
    if (nav.canPop()) nav.pop();
    if (context.mounted) showErrorSnack(context, e);
  }
}

Future<bool> _reauthenticate(BuildContext context, AuthRepository repo, AppUser? user) async {
  try {
    if (user?.usesGoogle ?? false) {
      return await repo.reauthenticate();
    }
    final controller = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('تأكيد الهوية'),
        content: TextField(
          controller: controller,
          obscureText: true,
          autofocus: true,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(labelText: 'كلمة المرور'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, controller.text), child: const Text('تأكيد')),
        ],
      ),
    );
    controller.dispose();
    if (password == null || password.isEmpty) return false;
    return await repo.reauthenticate(password: password);
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e);
    return false;
  }
}
