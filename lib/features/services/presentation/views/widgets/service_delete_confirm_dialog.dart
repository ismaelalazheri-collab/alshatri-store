import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/utils/is_user_registered.dart';
import 'package:building_materials/core/widgets/animations/animation_dialog.dart';
import 'package:building_materials/features/services/data/models/service_model.dart';
import 'package:building_materials/features/services/presentation/bloc/services_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// تأكيد حذف الخدمة بنفس نمط تنبيهات التطبيق ([AnimationDialog] عبر [ContextExtension.awesomeDialog]).
void showServiceDeleteConfirmDialog({
  required BuildContext context,
  required ServiceModel service,
}) {
  context.awesomeDialog(
    context: context,
    dialogType: CustomDialogType.question,
    color: AppColors.errorDeepColor,
    btnOkText: 'حذف',
    btnCancel: 'إلغاء',
    title: 'حذف الخدمة',
    description:
        'هذا الإجراء لا يمكن التراجع عنه. ستُزال الخدمة نهائياً مع جميع الصور المرتبطة بها.',
    btnOkOnPress: () {
      IsUserRegistered(
        context: context,
        onTap: () => context.read<ServicesCubit>().deleteService(service),
      );
    },
  );
}
