import 'package:building_materials/core/constants/assets_constants.dart';

class OnBoardingData {
  static final List<OnBoardingModel> onBoardingList = [
    const OnBoardingModel(
      image: ImagesConstants.introduction1,
      title: 'مرحبا بك في تطبيق الشاطري',
      description:
          'حيّاك الله في تطبيق الشاطري..سوق الجملة الآن بين يديك، وفّر وقتك وفلوسك بضغطة زر. جودة عالية، وأسعار تنافسية، وتنوع لا محدود',
    ),
    const OnBoardingModel(
      image: ImagesConstants.introduction2,
      title: 'تواصل مع المالكين',
      description:
          'تواصل مباشرة مع مالكي الأدوات بضغطة زر واحدة.\n يمكنك طلب التفاصيل أو الترتيب للاستلام\n بكل سهولة وسرعة.',
    ),
    const OnBoardingModel(
      image: ImagesConstants.introduction3,
      title: 'أدوات التشطيب',
      description: 'يمكنك الحصول على أدوات التشطيب من الطلاء , \n'
          'التمديدات الكهربائية, التقطيع المنزلي,\n الألمنيوم وأكثر .\n',
    ),
  ];
}

class OnBoardingModel {
  final String image;
  final String title;
  final String description;

  const OnBoardingModel({
    required this.image,
    required this.title,
    required this.description,
  });
}
