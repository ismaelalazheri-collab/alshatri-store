import 'dart:io';
import 'package:building_materials/core/constants/default_settings.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

class MandatoryUpdateView extends StatefulWidget {
  const MandatoryUpdateView({super.key, required this.requiredVersion});

  final String requiredVersion;

  @override
  State<MandatoryUpdateView> createState() => _MandatoryUpdateViewState();
}

class _MandatoryUpdateViewState extends State<MandatoryUpdateView> with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _pulse;
  late final Animation<double> _heroFade;
  late final Animation<double> _heroScale;
  late final Animation<double> _badgeFade;
  late final Animation<Offset> _badgeSlide;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _bodyFade;
  late final Animation<Offset> _bodySlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _ctaFade;
  late final Animation<Offset> _ctaSlide;
  late final Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat(reverse: true);

    _heroFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.28, curve: Curves.easeOutCubic),
    );
    _heroScale = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.32, curve: Curves.easeOutCubic),
    );

    _badgeFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.12, 0.38, curve: Curves.easeOutCubic),
    );
    _badgeSlide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.12, 0.4, curve: Curves.easeOutCubic),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.22, 0.52, curve: Curves.easeOutCubic),
    );
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.22, 0.52, curve: Curves.easeOutCubic),
      ),
    );

    _bodyFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.3, 0.58, curve: Curves.easeOutCubic),
    );
    _bodySlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.3, 0.58, curve: Curves.easeOutCubic),
      ),
    );

    _cardFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.38, 0.72, curve: Curves.easeOutCubic),
    );
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.38, 0.72, curve: Curves.easeOutCubic),
      ),
    );

    _ctaFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.52, 0.88, curve: Curves.easeOutCubic),
    );
    _ctaSlide = Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.52, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    _footerFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.68, 1.0, curve: Curves.easeOutCubic),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _entrance.forward();
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _openStore() async {
    await HapticFeedback.mediumImpact();
    final uri = _storeUri();
    if (uri == null) {
      await _openWhatsappSupport();
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تعذر فتح المتجر. جرّب من المتصفح أو تواصل مع الدعم.',
            style: TextStyle(fontSize: 14.sp, fontFamily: defaultFontFamily),
          ),
        ),
      );
    }
  }

  Uri? _storeUri() {
    if (Platform.isAndroid) {
      return Uri.parse(DefaultSettings.googlePlayStoreUrl);
    }
    if (Platform.isIOS) {
      final apple = DefaultSettings.appleAppStoreUrl.trim();
      if (apple.isNotEmpty) {
        return Uri.parse(apple);
      }
      return null;
    }
    return Uri.parse(DefaultSettings.googlePlayStoreUrl);
  }

  Future<void> _openWhatsappSupport() async {
    await HapticFeedback.lightImpact();
    final raw = DefaultSettings.companyWhatsappOwner.replaceAll(RegExp(r'[^\d+]'), '');
    final phone = raw.startsWith('+') ? raw.substring(1) : raw;
    final uri = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent('أحتاج مساعدة في تحديث التطبيق')}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color muted =
        context.customColors?.blackAndWhite?.withValues(alpha: 0.62) ?? AppColors.grey;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 16.h),
                child: Column(
                  children: [
                    SizedBox(height: 8.h),
                    FadeTransition(
                      opacity: _heroFade,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.82, end: 1.0).animate(_heroScale),
                        child: _UpdateHeroIllustration(pulse: _pulse),
                      ),
                    ),
                    SizedBox(height: 28.h),
                    FadeTransition(
                      opacity: _badgeFade,
                      child: SlideTransition(position: _badgeSlide, child: const _MandatoryBadge()),
                    ),
                    SizedBox(height: 16.h),
                    FadeTransition(
                      opacity: _titleFade,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: Column(
                          children: [
                            Text(
                              'تحديث جديد متوفر',
                              textAlign: TextAlign.center,
                              style: context.textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFamily: defaultFontFamilySemiBold,
                                fontSize: 24.sp,
                                height: 1.25,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    FadeTransition(
                      opacity: _bodyFade,
                      child: SlideTransition(
                        position: _bodySlide,
                        child: Text(
                          'يُطلب أحدث إصدار لتحسين الأداء، وتصحيح الأعطال، وتأمين بياناتك.',
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyLarge?.copyWith(
                            height: 1.55,
                            color: muted,
                            fontSize: 15.sp,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 28.h),
                    FadeTransition(
                      opacity: _cardFade,
                      child: SlideTransition(
                        position: _cardSlide,
                        child: _VersionCompareCard(
                          current: DefaultSettings.appVersion,
                          required: widget.requiredVersion,
                        ),
                      ),
                    ),
                    SizedBox(height: 28.h),
                    FadeTransition(
                      opacity: _ctaFade,
                      child: SlideTransition(
                        position: _ctaSlide,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _PrimaryUpdateButton(label: _storeButtonLabel(), onPressed: _openStore),
                            SizedBox(height: 8.h),
                            Text(
                              _storeHint(),
                              textAlign: TextAlign.center,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.customColors?.blackAndWhite?.withValues(alpha: 0.45),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (Platform.isIOS && DefaultSettings.appleAppStoreUrl.trim().isEmpty) ...[
                      SizedBox(height: 12.h),
                      FadeTransition(
                        opacity: _footerFade,
                        child: Text(
                          'إن لم يكن التطبيق على آب ستور بعد، تواصل معنا عبر واتساب للحصول على التحديث.',
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.customColors?.blackAndWhite?.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ],
                    SizedBox(height: 20.h),
                    FadeTransition(
                      opacity: _footerFade,
                      child: TextButton.icon(
                        onPressed: _openWhatsappSupport,
                        icon: Icon(
                          Icons.support_agent_rounded,
                          size: 20.sp,
                          color: AppColors.kPrimaryColor,
                        ),
                        label: Text(
                          'تواصل مع الدعم',
                          style: context.textTheme.titleSmall?.copyWith(
                            color: AppColors.kPrimaryColor,
                            fontWeight: FontWeight.w600,
                            fontFamily: defaultFontFamilyMedium,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _storeButtonLabel() {
    if (Platform.isAndroid) return 'تحديث الآن';
    if (Platform.isIOS) {
      return DefaultSettings.appleAppStoreUrl.trim().isNotEmpty
          ? 'تحديث الآن'
          : 'تواصل للحصول على التحديث';
    }
    return 'تحديث الآن';
  }

  String _storeHint() {
    if (Platform.isAndroid) return 'سيتم فتح متجر Google Play';
    if (Platform.isIOS) {
      return DefaultSettings.appleAppStoreUrl.trim().isNotEmpty
          ? 'سيتم فتح App Store'
          : 'سيتم فتح واتساب الدعم';
    }
    return 'سيتم فتح المتجر';
  }
}

class _MandatoryBadge extends StatelessWidget {
  const _MandatoryBadge();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.thirdColor.withValues(alpha: context.isDark ? 0.22 : 0.14),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: AppColors.thirdColor.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.priority_high_rounded, size: 18.sp, color: AppColors.thirdColor),
            SizedBox(width: 6.w),
            Text(
              'تحديث مطلوب',
              style: context.textTheme.titleSmall?.copyWith(
                color: context.isDark ? AppColors.white : AppColors.kPrimaryColor600,
                fontFamily: defaultFontFamilySemiBold,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateHeroIllustration extends StatelessWidget {
  const _UpdateHeroIllustration({required this.pulse});

  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final Color ringColor = AppColors.kPrimaryColor.withValues(alpha: context.isDark ? 0.35 : 0.2);
    final Color coreBg = context.isDark ? AppColors.cardDarkBackgroundColor : AppColors.white;

    return SizedBox(
      height: 168.h,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: pulse,
            builder: (BuildContext context, Widget? child) {
              final double t = pulse.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  _pulseRing(diameter: 148.w + 28 * t, color: ringColor.withValues(alpha: 0.12)),
                  _pulseRing(diameter: 128.w + 20 * t, color: ringColor.withValues(alpha: 0.2)),
                  _pulseRing(diameter: 108.w + 12 * t, color: ringColor.withValues(alpha: 0.28)),
                ],
              );
            },
          ),
          Container(
            width: 96.w,
            height: 96.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: coreBg,
              boxShadow: [
                BoxShadow(
                  color: AppColors.kPrimaryColor.withValues(alpha: 0.18),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Container(
              margin: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppLinearGradient.iconGradient,
              ),
              child: Icon(Icons.system_update_rounded, size: 44.sp, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pulseRing({required double diameter, required Color color}) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.5),
      ),
    );
  }
}

class _PrimaryUpdateButton extends StatefulWidget {
  const _PrimaryUpdateButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  State<_PrimaryUpdateButton> createState() => _PrimaryUpdateButtonState();
}

class _PrimaryUpdateButtonState extends State<_PrimaryUpdateButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.97,
    ).animate(CurvedAnimation(parent: _press, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: SizedBox(
        width: double.infinity,
        height: 54.h,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppLinearGradient.gradientButton,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.kPrimaryColor.withValues(alpha: 0.38),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16.r),
              splashColor: AppColors.white.withValues(alpha: 0.2),
              highlightColor: AppColors.white.withValues(alpha: 0.08),
              onTapDown: (_) => _press.forward(),
              onTapUp: (_) => _press.reverse(),
              onTapCancel: () => _press.reverse(),
              onTap: widget.onPressed,
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.download_rounded, color: AppColors.white, size: 24.sp),
                    SizedBox(width: 10.w),
                    Text(
                      widget.label,
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: defaultFontFamilyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VersionCompareCard extends StatelessWidget {
  const _VersionCompareCard({required this.current, required this.required});

  final String current;
  final String required;

  @override
  Widget build(BuildContext context) {
    final Color cardBg = context.isDark ? AppColors.white.withValues(alpha: 0.07) : AppColors.white;
    final Color borderColor =
        context.customColors?.blackAndWhite?.withValues(alpha: 0.08) ?? AppColors.grey;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        color: cardBg,
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: context.isDark ? 0.35 : 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _VersionRow(
            label: 'إصدارك الحالي',
            value: current,
            icon: Icons.phone_android_rounded,
            muted: true,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Row(
              children: [
                Expanded(child: Divider(height: 1, color: AppColors.grey.withValues(alpha: 0.22))),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Icon(
                    Icons.arrow_downward_rounded,
                    size: 18.sp,
                    color: AppColors.kPrimaryColor.withValues(alpha: 0.7),
                  ),
                ),
                Expanded(child: Divider(height: 1, color: AppColors.grey.withValues(alpha: 0.22))),
              ],
            ),
          ),
          _VersionRow(
            label: 'الإصدار المطلوب',
            value: required,
            icon: Icons.verified_rounded,
            muted: false,
          ),
        ],
      ),
    );
  }
}

class _VersionRow extends StatelessWidget {
  const _VersionRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.muted,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: muted
                ? AppColors.grey.withValues(alpha: context.isDark ? 0.2 : 0.12)
                : AppColors.kPrimaryColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Icon(icon, size: 24.sp, color: muted ? AppColors.grey : AppColors.kPrimaryColor),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.customColors?.blackAndWhite?.withValues(alpha: 0.52),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                value,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFamily: defaultFontFamilySemiBold,
                  letterSpacing: 0.2,
                  fontSize: 17.sp,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
