import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/features/services/presentation/bloc/services_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ServiceBlocListener extends StatelessWidget {
  const ServiceBlocListener({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ServicesCubit, ServicesState>(
      listener: (context, state) {
        if (state is AddServiceSuccessState) {
          Navigator.of(context).pop();
        } else if (state is AddServiceErrorState) {
          CustomToast.showErrorToast(state.error);
        } else if (state is UpdateServiceSuccessState) {
          Navigator.of(context).pop();
        } else if (state is UpdateServiceErrorState) {
          CustomToast.showErrorToast(state.error);
        } else if (state is DeleteServiceSuccessState) {
          Navigator.of(context).pop();
        } else if (state is DeleteServiceErrorState) {
          CustomToast.showErrorToast(state.error);
        }
      },
      child: child,
    );
  }
}
