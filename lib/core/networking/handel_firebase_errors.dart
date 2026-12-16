import 'package:firebase_auth/firebase_auth.dart';

import '../constants/error_messages_constants.dart';

class FirebaseErrorHandler {
  static String filterError(errorCode) {
    switch (errorCode is FirebaseAuthException ? errorCode.code : errorCode) {
      case "ERROR_EMAIL_ALREADY_IN_USE":
      case "account-exists-with-different-credential":
      case "email-already-in-use":
        return "البريد الإلكتروني مستخدم بالفعل. انتقل إلى صفحة تسجيل الدخول.";
      case "ERROR_WRONG_PASSWORD":
      case "wrong-password":
        return "تركيبة بريد إلكتروني / كلمة مرور غير صحيحة.";
      case "invalid-verification-code":
        return "رمز التحقق غير صالح";
      case "invalid-credential":
        return "خطأ في اسم المستخدم او كلمة المرور";
      case "unknown":
        return "هناك خطأ في الشبكة، يرجى التحقق من اتصالك بالإنترنت.";
      case "firebase_auth/unknown":
        return "هناك خطأ في الشبكة، يرجى التحقق من اتصالك بالإنترنت.";
      case "ERROR_USER_NOT_FOUND":
      case "user-not-found":
        return "لم يتم العثور على مستخدم بهذا البريد الإلكتروني.";
      case "provider-already-linked":
        return "رقم الهاتف مرتبط بحساب آخر";
      case "INVALID_LOGIN_CREDENTIALS":
        return "المستخدم غير موجود.";
      case "ERROR_USER_DISABLED":
      case "user-disabled":
        return "تم تعطيل المستخدم.";
      case "firebase_storage":
      case "image_upload_error":
        return "هناك خطأ في تحميل الصورة، قد يكون ذلك بسبب ضعف الاتصال بالإنترنت.";
      case "ERROR_TOO_MANY_REQUESTS":
      case "operation-not-allowed":
        return "تم تجاوز الحد المسموح به لعدد طلبات تسجيل الدخول لهذا الحساب.";
      case "ERROR_OPERATION_NOT_ALLOWED":
        return "خطأ في الخادم، يرجى المحاولة مرة أخرى لاحقًا.";
      case "network-request-failed":
        return "هناك خطأ في الشبكة، يرجى التحقق من اتصالك بالإنترنت.";
      case "ERROR_INVALID_EMAIL":
      case "invalid-email":
        return "عنوان البريد الإلكتروني غير صالح.";
      case "weak-password":
        return "كلمة المرور يجب أن تتكون من ٦ أحرف على الأقل (متطلب نظام المصادقة).";
      default:
        return ErrorMessages.unknownError;
    }
  }
}
