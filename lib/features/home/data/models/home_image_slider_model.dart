class HomeImageSliderModel {
  final String image;
  final String? title;
  final String? subtitle;
  final String url;
  final bool isWhatsapp;
  final CompanySliderModel? companySliderModel;

  HomeImageSliderModel({
    required this.url,
    this.companySliderModel,
    required this.image,
    this.title,
    this.subtitle,
    required this.isWhatsapp,
  });
}

class CompanySliderModel {
  final String name;
  final String description;

  CompanySliderModel({required this.name, required this.description});
}
