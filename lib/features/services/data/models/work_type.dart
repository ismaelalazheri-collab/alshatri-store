/// ترتيب القيم يحدد ترتيب العرض في القوائم (إضافة/تصفية).
enum WorkType {
  plumbing,
  electricity,
  insulation,
  drywall,
  construction,
  epoxy,
  painting,
  interiorDesign,
  hvac,
  carpentry,
  metalwork,
  cleaning,
  furniture,
  maintenance,
  other,
}

extension WorkTypeX on WorkType {
  String get firestoreValue {
    switch (this) {
      case WorkType.plumbing:
        return 'PLUMBING';
      case WorkType.electricity:
        return 'ELECTRICITY';
      case WorkType.insulation:
        return 'INSULATION';
      case WorkType.drywall:
        return 'DRYWALL';
      case WorkType.construction:
        return 'CONSTRUCTION';
      case WorkType.epoxy:
        return 'EPOXY';
      case WorkType.painting:
        return 'PAINTING';
      case WorkType.interiorDesign:
        return 'INTERIOR_DESIGN';
      case WorkType.hvac:
        return 'HVAC';
      case WorkType.carpentry:
        return 'CARPENTRY';
      case WorkType.metalwork:
        return 'METALWORK';
      case WorkType.cleaning:
        return 'CLEANING';
      case WorkType.furniture:
        return 'FURNITURE';
      case WorkType.maintenance:
        return 'MAINTENANCE';
      case WorkType.other:
        return 'OTHER';
    }
  }

  String get titleAr {
    switch (this) {
      case WorkType.plumbing:
        return 'سباكة';
      case WorkType.electricity:
        return 'كهرباء';
      case WorkType.insulation:
        return 'عوازل';
      case WorkType.drywall:
        return 'جبس بورد';
      case WorkType.construction:
        return 'بناء';
      case WorkType.epoxy:
        return 'ايبوكسي';
      case WorkType.painting:
        return 'دهان';
      case WorkType.interiorDesign:
        return 'تصميم';
      case WorkType.hvac:
        return 'تكييف';
      case WorkType.carpentry:
        return 'نجارة';
      case WorkType.metalwork:
        return 'حدادة';
      case WorkType.cleaning:
        return 'تنظيف';
      case WorkType.furniture:
        return 'اثاث';
      case WorkType.maintenance:
        return 'صيانة';
      case WorkType.other:
        return 'أخرى';
    }
  }

  static WorkType fromFirestoreValue(String value) {
    switch (value) {
      case 'PLUMBING':
        return WorkType.plumbing;
      case 'ELECTRICITY':
        return WorkType.electricity;
      case 'INSULATION':
        return WorkType.insulation;
      case 'DRYWALL':
        return WorkType.drywall;
      case 'CONSTRUCTION':
        return WorkType.construction;
      case 'EPOXY':
        return WorkType.epoxy;
      case 'PAINTING':
        return WorkType.painting;
      case 'INTERIOR_DESIGN':
        return WorkType.interiorDesign;
      case 'HVAC':
        return WorkType.hvac;
      case 'CARPENTRY':
        return WorkType.carpentry;
      case 'METALWORK':
        return WorkType.metalwork;
      case 'CLEANING':
        return WorkType.cleaning;
      case 'FURNITURE':
        return WorkType.furniture;
      case 'MAINTENANCE':
        return WorkType.maintenance;
      case 'OTHER':
        return WorkType.other;
      default:
        return WorkType.other;
    }
  }
}
