import 'dart:async';
import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

/// An error whose [message] is already user-facing Arabic text.
class AppException implements Exception {
  final String message;
  final String? code;
  const AppException(this.message, {this.code});

  @override
  String toString() => message;
}

/// Thrown when an action needs Diwenek Pro.
class ProRequiredException extends AppException {
  const ProRequiredException([super.message = 'هذه الميزة متاحة لمشتركي ديوانك برو.'])
      : super(code: 'pro-required');
}

/// Thrown when the free daily extraction quota is used up.
class QuotaExceededException extends AppException {
  const QuotaExceededException(int limit)
      : super('استنفدت محاولاتك المجانية لهذا اليوم ($limit). اشترك في ديوانك برو لاستخراج غير محدود.',
            code: 'quota-exceeded');
}

/// Converts any error into a friendly Arabic message.
String friendlyError(Object error) {
  if (error is AppException) return error.message;
  if (error is FirebaseAuthException) return _authMessage(error.code);
  if (error is SocketException || error is TimeoutException) {
    return 'تعذّر الاتصال بالإنترنت. تحقّق من اتصالك وحاول مجدداً.';
  }
  if (error is FirebaseAIException) {
    final m = error.message.toLowerCase();
    if (m.contains('quota') || m.contains('rate') || m.contains('429')) {
      return 'الخدمة مشغولة حالياً. حاول بعد قليل.';
    }
    if (m.contains('safety') || m.contains('blocked')) {
      return 'تعذّر تحليل هذا المحتوى. جرّب صورة أو مقطعاً آخر.';
    }
    return 'تعذّر استخراج الأبيات حالياً. حاول مجدداً بعد قليل.';
  }
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'ليست لديك صلاحية لهذه العملية.';
      case 'unavailable':
      case 'network-request-failed':
        return 'تعذّر الاتصال بالخادم. تحقّق من اتصالك وحاول مجدداً.';
      case 'canceled':
        return 'أُلغيت العملية.';
    }
  }
  if (error is PlatformException) {
    final code = error.code.toLowerCase();
    if (code.contains('network')) return 'تعذّر الاتصال بالإنترنت.';
    if (code.contains('cancel')) return 'أُلغيت العملية.';
  }
  return 'حدث خطأ غير متوقع. حاول مجدداً.';
}

String _authMessage(String code) {
  switch (code) {
    case 'invalid-email':
      return 'البريد الإلكتروني غير صالح.';
    case 'user-disabled':
      return 'تم تعطيل هذا الحساب.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
    case 'INVALID_LOGIN_CREDENTIALS':
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    case 'email-already-in-use':
      return 'هذا البريد مستخدم بالفعل. سجّل الدخول بدلاً من ذلك.';
    case 'credential-already-in-use':
      return 'هذا الحساب مرتبط بمستخدم آخر بالفعل.';
    case 'weak-password':
      return 'كلمة المرور ضعيفة. استخدم 6 أحرف على الأقل.';
    case 'too-many-requests':
      return 'محاولات كثيرة. انتظر قليلاً ثم حاول مجدداً.';
    case 'network-request-failed':
      return 'تعذّر الاتصال بالإنترنت.';
    case 'requires-recent-login':
      return 'لأمانك، يرجى تسجيل الدخول مجدداً ثم إعادة المحاولة.';
    case 'operation-not-allowed':
      return 'طريقة تسجيل الدخول هذه غير مفعّلة حالياً.';
    case 'account-exists-with-different-credential':
      return 'يوجد حساب بهذا البريد بطريقة دخول مختلفة.';
    default:
      return 'تعذّر إتمام تسجيل الدخول. حاول مجدداً.';
  }
}
