// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:building_materials/core/constants/default_settings.dart';

class CompanyModel {
  final String name;
  final String description;

  final String tiktokUrl;
  final String twitterUrl;
  final String snapchatUrl;
  final String instagramUrl;
  final String phoneNumber;
  final String email;
  CompanyModel({
    required this.name,
    required this.description,
    required this.tiktokUrl,
    required this.twitterUrl,
    required this.snapchatUrl,
    required this.instagramUrl,
    required this.phoneNumber,
    required this.email,
  });

  static CompanyModel get companyModel => CompanyModel(
    name: DefaultSettings.companyName,
    description: DefaultSettings.companyDescription,
    tiktokUrl: DefaultSettings.companyTiktokUrl,
    twitterUrl: DefaultSettings.companyTwitterUrl,
    snapchatUrl: DefaultSettings.companySnapchatUrl,
    instagramUrl: DefaultSettings.companyInstagramUrl,
    phoneNumber: DefaultSettings.companyPhoneNumber,
    email: DefaultSettings.companyEmail,
  );
}
