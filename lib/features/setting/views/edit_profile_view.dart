import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';

import '../../../core/shared/validate.dart';
import '../../../core/utils/image/select_image_cubit/select_image_cubit.dart';
import '../../../core/widgets/base_app_bar.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../auth/blocs/user_cubit/user_cubit.dart';
import '../cubit/profile_cubit.dart';
import '../data/profile_model.dart';
import '../widgets/edit_profile_view_body.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key, required this.profile});
  final ProfileModel profile;

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _countryCodeController;

  final GlobalKey<FormState> _phoneFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late UserCubit _userInfoCubit;
  @override
  void initState() {
    super.initState();
    _userInfoCubit = BlocProvider.of<UserCubit>(context);
    _initSetup();
  }

  void _initSetup() {
    String? phone = widget.profile.phoneNumber;
    if (phone != null) {
      final phoneSplit = widget.profile.phoneNumber!.split('-');
      _phoneController = TextEditingController(text: phoneSplit.last);
      _countryCodeController = TextEditingController(text: phoneSplit[0]);
    } else {
      _phoneController = TextEditingController();
      _countryCodeController = TextEditingController();
    }
    _usernameController = TextEditingController(text: widget.profile.name);
    _emailController = TextEditingController(text: widget.profile.email);
    if (!widget.profile.profileImage.isEmptyOrNull) {
      context.read<SelectImageCubit>().file = File(widget.profile.profileImage!);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _countryCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: Text(
          'تعديل الحساب',
          style: context.textTheme.titleLarge,
        ),
      ),
      body: EditProfileViewBody(
        profile: widget.profile,
        formKey: _formKey,
        phoneFormKey: _phoneFormKey,
        usernameController: _usernameController,
        emailController: _emailController,
        phoneController: _phoneController,
        countryCodeController: _countryCodeController,
        onPressed: () {
          final phoneSplit = widget.profile.phoneNumber?.split('-');
          if (_phoneController.text != phoneSplit?.last) {
            _validatePhoneThenSendOTP(context);
          } else {
            __validateProfileThenUpdateProfile();
          }
        },
      ),
    );
  }

  void _validatePhoneThenSendOTP(BuildContext context) {
    if (_phoneFormKey.currentState!.validate() && !_phoneController.text.isEmptyOrNull) {
      __validateProfileThenUpdateProfile();
    } else if (_phoneController.text.isEmptyOrNull) {
      CustomToast.showErrorToast('رقم الهاتف لا يمكن أن يكون فارغًا');
    }
  }

  void __validateProfileThenUpdateProfile() {
    if (_formKey.currentState!.validate()) {
      context.read<ProfileCubit>().updateProfile(
            oldImageUri: widget.profile.profileImage,
            profile: ProfileModel(
              id: widget.profile.id,
              name: _usernameController.text,
              email: _emailController.text,
              phoneNumber: "${_countryCodeController.text}-${_phoneController.text}",
              profileImage: _userInfoCubit.imageFile?.path ?? widget.profile.profileImage,
              accountType: widget.profile.accountType,
            ),
          );
    }
  }

  String get getPhoneNumber {
    return _countryCodeController.text + _phoneController.text;
  }

  bool get validateEmail {
    if (_emailController.text.isEmpty) {
      CustomToast.showErrorToast('البريد الإلكتروني لا يمكن أن يكون فارغًا');
      return false;
    } else if (!InputValidation().isValidEmail(_emailController.text)) {
      CustomToast.showErrorToast('البريد الإلكتروني غير صالح');
      return false;
    } else if (_emailController.text.length < 6) {
      CustomToast.showErrorToast('يجب أن يحتوي البريد الإلكتروني على ٦ أحرف على الأقل');
      return false;
    }

    return true;
  }

  bool get validateUsername {
    if (_usernameController.text.isEmpty) {
      CustomToast.showErrorToast('اسم المستخدم لا يمكن أن يكون فارغًا');
      return false;
    } else if (_usernameController.text.length < 6) {
      CustomToast.showErrorToast('يجب أن يحتوي اسم المستخدم على ٦ أحرف على الأقل');
      return false;
    }
    return true;
  }
}
