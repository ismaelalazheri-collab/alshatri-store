class CompanyPdfModel {
  final String fileName;
  final String assetPath;
  final String description;
  final String title;

  const CompanyPdfModel({
    required this.fileName,
    required this.assetPath,
    required this.description,
    required this.title,
  });

  static List<CompanyPdfModel> getCompanyPdfs() {
    return [
      const CompanyPdfModel(
        fileName: 'شركة علي سعود نور المطيري للتبريد والتكييف.pdf',
        assetPath: 'assets/pdf/pdf1.pdf',
        title: 'شركة علي سعود نور المطيري للتبريد والتكييف',
        description:
            'مستند يحتوي على معلومات تفصيلية عن شركة علي سعود نور المطيري المتخصصة في مجال التبريد والتكييف. يتضمن هذا الملف بيانات الشركة الكاملة وتفاصيل أنشطتها التجارية',
      ),
      const CompanyPdfModel(
        fileName: 'عنوان الشركة.pdf',
        assetPath: 'assets/pdf/pdf2.pdf',
        title: 'عنوان الشركة',
        description:
            'مستند يحتوي على معلومات تفصيلية عن عنوان الشركة وموقعها الجغرافي. يتضمن هذا الملف العنوان الكامل للشركة وطرق الوصول إليها',
      ),
      const CompanyPdfModel(
        fileName: 'شهادة تسجيل في ضريبة القيمة المضافة.pdf',
        assetPath: 'assets/pdf/pdf3.pdf',
        title: 'شهادة تسجيل في ضريبة القيمة المضافة',
        description:
            'مستند رسمي يحتوي على شهادة تسجيل الشركة في ضريبة القيمة المضافة. يتضمن هذا الملف رقم التسجيل الضريبي وتفاصيل التسجيل الرسمية',
      ),
    ];
  }
}
