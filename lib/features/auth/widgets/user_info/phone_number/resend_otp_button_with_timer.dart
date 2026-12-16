import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../forgot_password/switch_auth_views_button.dart';

class ResendOTPButtonWithTimer extends StatefulWidget {
  const ResendOTPButtonWithTimer({super.key, required this.sendOTP});
  final VoidCallback sendOTP;
  @override
  State<ResendOTPButtonWithTimer> createState() => _ResendOTPButtonWithTimerState();
}

class _ResendOTPButtonWithTimerState extends State<ResendOTPButtonWithTimer> {
  int _start = 30;
  Timer? _timer;
  bool _isCountdownActive = false;

  void startTimer() {
    _isCountdownActive = true;
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_start == 0) {
          setState(() {
            _isCountdownActive = false;
            _timer?.cancel();
          });
        } else {
          setState(() => _start--);
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    if (!_isCountdownActive) startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchAuthViewsButton(
          comingFromSignInView: false,
          disableTextButton: _isCountdownActive,
          textButton: 'إعادة الإرسال',
          label: 'لم اتلقى الرمز',
          onTap: _isCountdownActive ? null : () => _onResend(),
        ),
        if (_isCountdownActive)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 5.h),
            child: Text(
              '${"إعادة إرسال خلال"} $_start ${adaptiveSeconds(_start)}',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.textTheme.titleLarge?.color,
              ),
            ),
          )
      ],
    );
  }

  String adaptiveSeconds(int durationTimer) {
    if (context.locale.isArabic) {
      return durationTimer <= 10 ? 'ثواني' : 'ثانية';
    }
    return 'seconds';
  }

  void _onResend() {
    if (!_isCountdownActive) {
      setState(() => _start = 30);
      startTimer();
      widget.sendOTP.call();
    }
  }
}
