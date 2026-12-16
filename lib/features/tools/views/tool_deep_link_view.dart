import 'package:building_materials/core/networking/type_response.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:building_materials/features/tools/data/tool_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'tool_details_view.dart';

/// شاشة وسيطة خفيفة لفتح الأداة من Deep Link بدون المرور على unknown route.
///
/// تقوم بتحميل الأداة من Firestore (بالـ id) ثم تعرض `ToolDetailsView`.
class ToolDeepLinkView extends StatelessWidget {
  const ToolDeepLinkView({
    required this.toolId,
    required this.pageTransitionAnimation,
    super.key,
  });

  final String toolId;
  final Animation<double> pageTransitionAnimation;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Response<String, ToolModel>>(
      future: getIt<BaseToolRepository>().getToolById(toolId),
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting) {
          // لا نعرض unknownRouteScreen نهائياً؛ فقط loader بسيط.
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (data is Failure<String, ToolModel>) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            CustomToast.showErrorToast(data.failure);
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          });
          return const Scaffold(body: SizedBox.shrink());
        }

        if (data is Success<String, ToolModel>) {
          return BlocProvider<ToolsCubit>(
            create: (_) => getIt<ToolsCubit>(),
            child: ToolDetailsView(
              initialIndex: 0,
              tools: [data.success],
              pageTransitionAnimation: pageTransitionAnimation,
            ),
          );
        }

        // snapshot بدون بيانات
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomToast.showErrorToast('تعذّر فتح الأداة');
          if (Navigator.of(context).canPop()) Navigator.of(context).pop();
        });
        return const Scaffold(body: SizedBox.shrink());
      },
    );
  }
}

