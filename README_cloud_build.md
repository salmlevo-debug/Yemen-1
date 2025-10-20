# بناء Debug.apk تلقائياً عبر GitHub Actions

اتبع الخطوات التالية للحصول على ملف **Debug.apk** جاهز للتحميل بدون تثبيت أي أدوات على جهازك:

1. أنشئ مستودع GitHub جديد (عام أو خاص).
2. ارفع محتويات هذا المجلد بالكامل إلى الفرع `main` (أو `master`).
3. في صفحة المستودع: انتقل إلى **Actions → Build Debug APK (Flutter)** ثم اضغط **Run workflow** أو ادفع أي تحديث للمستودع.
4. بعد انتهاء التشغيل، ستجد الملف الجاهز في **Actions → آخر تشغيل → Artifacts → app-debug** باسم `app-debug.apk`.

> لا حاجة لأي أسرار (Secrets) أو Keystore لأن الإصدار Debug يوقّع تلقائياً بمفتاح تطوير.

## ملاحظات
- إذا أردت لاحقًا إنشاء **Release APK**، أنشئ Keystore وأضف إعدادات التوقيع ثم عدّل خطوة البناء إلى:
  ```bash
  flutter build apk --release
  ```
- ملف العمل يقوم بأمر:
  ```bash
  flutter create . --platforms=android --overwrite
  ```
  لتوليد مجلد `android/` تلقائياً إن لم يكن موجودًا، ثم يبني الـAPK.
