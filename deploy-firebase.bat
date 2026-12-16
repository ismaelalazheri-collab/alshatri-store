@echo off
chcp 65001 > nul
echo ===================================================
echo     🚀 نشر موقع الشاطري على Firebase Hosting
echo ===================================================
echo.
cd /d "%~dp0"

echo [1/2] التحقق من تسجيل الدخول إلى Firebase...
call firebase login

echo.
echo [2/2] بدء رفع ونشر الموقع على Firebase Hosting...
call firebase deploy --only hosting

echo.
if %errorlevel% equ 0 (
    echo ✅ تم نشر الموقع بنجاح!
    echo 🌐 رابط الموقع المختصر: https://shatiri-sa.web.app
    echo 🌐 رابط إضافي: https://alshatiri-store-2026.web.app
) else (
    echo ❌ حدث خطأ أثناء النشر.
)
echo.
pause
