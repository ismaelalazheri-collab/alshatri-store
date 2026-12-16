@echo off
chcp 65001 > nul
echo ========================================================
echo   تحديث منتجات شركة علي الشاطري وسيو محركات البحث قوقل
echo ========================================================
echo.
echo 1) جاري سحب جميع المنتجات وتوليد صفحات المعاينة وملف السايت ماب...
node scripts/generate-product-pages.js
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [خطأ] حدث خطأ أثناء توليد الصفحات!
    pause
    exit /b %ERRORLEVEL%
)

echo.
echo 2) جاري النشر والتحديث على سيرفر الاستضافة (Firebase Hosting)...
call firebase deploy --only hosting
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [خطأ] فشل النشر على Firebase Hosting!
    pause
    exit /b %ERRORLEVEL%
)

echo.
echo ========================================================
echo   تم بنجاح تحديث جميع المنتجات ونشرها!
echo   - تم تضمين كافة المنتجات الجديدة مع صورها لظهورها في واتساب وقوقل.
echo   - تم تحديث ملف السايت ماب sitemap.xml.
echo ========================================================
echo.
pause
