import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import '../helpers/helper_user.dart';
import '../router/routes_constants.dart';
import '../services/services_locator.dart';

class NoInternetView extends StatefulWidget {
  const NoInternetView({super.key});

  @override
  State<NoInternetView> createState() => _NoInternetViewState();
}

class _NoInternetViewState extends State<NoInternetView> {
  bool _isChecking = false;
  bool _isConnected = false;

  Future<void> _checkInternetConnection() async {
    setState(() {
      _isChecking = true;
    });

    bool result = await InternetConnectionChecker.instance.hasConnection;

    setState(() {
      _isConnected = result;
      _isChecking = false;
    });

    if (result) {
      _showSuccessMessage();
      _handleNavigator();
    } else {
      _showErrorMessage();
    }
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم استعادة الاتصال بالإنترنت بنجاح!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showErrorMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('لا يزال هناك مشكلة في الاتصال بالإنترنت'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handleNavigator() async {
    final String route = await _determineRoute();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, route, (route) => false);
  }

  Future<String> _determineRoute() async {
    final UserHelper userHelper = getIt.get<UserHelper>();
    final User? currentUser = getIt.get<FirebaseAuth>().currentUser;

    if (userHelper.isUserLoggedIn() && currentUser != null && currentUser.isAnonymous == false) {
      return AppRoutesConstants.navigationBarView;
    } else if (!userHelper.isSeenOnboarding()) {
      return AppRoutesConstants.onboardingView;
    } else {
      if (FirebaseAuth.instance.currentUser == null || currentUser?.isAnonymous == false) {
        context.showLoading();
        await FirebaseAuth.instance.signInAnonymously();
        if (mounted) {
          context.hideLoading();
        }
        return AppRoutesConstants.navigationBarView;
      }
    }
    return AppRoutesConstants.navigationBarView;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // أيقونة Wi-Fi
              Icon(Icons.wifi_off, size: 100, color: Colors.grey[400]),
              const SizedBox(height: 30),

              // النص الرئيسي باللغة العربية
              const Text(
                'لا يوفر اتصال بالإنترنت',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              // النص الثانوي باللغة العربية
              const Text(
                'برجى التحقق من اتصالك بشبكة Wi-Fi أو بيانات الجوال.',
                style: TextStyle(fontSize: 16, color: Colors.black54),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // زر إعادة المحاولة
              SizedBox(
                width: 200,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isChecking ? null : _checkInternetConnection,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A73E8), // لون أزرق مشابه للصورة
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    elevation: 2,
                  ),
                  child: _isChecking
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'إعادة المحاولة',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // إظهار حالة الاتصال إذا تم فحصها
              if (_isChecking)
                const Text(
                  'جاري التحقق من الاتصال...',
                  style: TextStyle(fontSize: 14, color: Colors.blue),
                ),

              if (!_isChecking && _isConnected)
                const Text('✓ متصل بالإنترنت', style: TextStyle(fontSize: 14, color: Colors.green)),
            ],
          ),
        ),
      ),
    );
  }
}
