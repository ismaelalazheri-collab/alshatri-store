import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/networking/type_response.dart';
import 'package:building_materials/core/shared/validate.dart';
import 'package:building_materials/features/services/data/models/service_model.dart';
import 'package:building_materials/features/services/data/models/work_type.dart';
import 'package:building_materials/features/services/data/repositories/services_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'services_state.dart';

class ServicesCubit extends Cubit<ServicesState> {
  ServicesCubit({required this.servicesRepository, required this.auth}) : super(ServicesInitial());

  final BaseServicesRepository servicesRepository;
  final FirebaseAuth auth;

  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController phoneController;
  late TextEditingController searchController;

  WorkType? workTypeFilter;
  ValueNotifier<WorkType> workTypeNotifier = ValueNotifier(WorkType.other);

  void initCreateControllers({ServiceModel? service}) {
    titleController = TextEditingController(text: service?.title);
    descriptionController = TextEditingController(text: service?.description);
    phoneController = TextEditingController(text: service?.phoneNumber);
    workTypeNotifier.value = service?.workType ?? WorkType.other;
  }

  void initSearchController() {
    searchController = TextEditingController();
  }

  Query<ServiceModel> getAllServices() {
    return servicesRepository.getAllServices(
      workType: workTypeFilter,
      searchText: searchController.text,
    );
  }

  Query<ServiceModel> getAllServicesForOrdering() {
    return servicesRepository.getAllServices();
  }

  void filterByWorkType(WorkType? type) {
    workTypeFilter = type;
    emit(OnServicesFilterChanged());
  }

  void setState() => emit(OnServicesFilterChanged());

  String? validateTitle() {
    return InputValidation.validationTextField(
      controller: titleController,
      error: 'اسم الخدمة لا يجب أن يكون فارغاً',
      lengthMinError: 'يجب إدخال 3 أحرف كحد أدنى',
      lengthMaxError: 'الحد الأقصى 100 حرف',
      main: 3,
      max: 100,
    );
  }

  String? validateDescription() {
    return InputValidation.validationTextField(
      controller: descriptionController,
      error: 'وصف الخدمة لا يجب أن يكون فارغاً',
      lengthMinError: 'الوصف يجب ألا يقل عن 20 حرفاً',
      lengthMaxError: 'الحد الأقصى 2000 حرف',
      main: 20,
      max: 2000,
    );
  }

  String? validatePhone() {
    final value = phoneController.text.trim();
    if (value.isEmpty) return 'رقم الهاتف مطلوب';
    final onlyDigits = RegExp(r'^\d+$');
    if (!onlyDigits.hasMatch(value) || value.length != 10) {
      return 'رقم الهاتف يجب أن يكون صحيحاً (10 أرقام)';
    }
    return null;
  }

  Future<void> addService(ServiceModel service) async {
    emit(AddServiceLoadingState());
    final response = await servicesRepository.addService(service);
    if (response is Success) {
      emit(AddServiceSuccessState(serviceId: (response as Success<String, String>).success));
    } else if (response is Failure<String, String>) {
      emit(AddServiceErrorState(error: response.failure.validate()));
    } else {
      emit(const AddServiceErrorState(error: 'حدث خطأ غير متوقع'));
    }
  }

  Future<void> updateService(ServiceModel service, List<String> oldImages) async {
    emit(UpdateServiceLoadingState());
    final response = await servicesRepository.updateService(service: service, oldImages: oldImages);
    if (response is Success) {
      emit(UpdateServiceSuccessState());
    } else if (response is Failure<String, bool>) {
      emit(UpdateServiceErrorState(error: response.failure.validate()));
    } else {
      emit(const UpdateServiceErrorState(error: 'حدث خطأ غير متوقع'));
    }
  }

  Future<void> updateServiceOrder({required String serviceId, required int order}) async {
    emit(UpdateServiceOrderLoadingState(serviceId: serviceId));
    final response = await servicesRepository.updateServiceOrder(
      serviceId: serviceId,
      order: order,
    );
    if (response is Success<String, bool>) {
      emit(UpdateServiceOrderSuccessState(serviceId: serviceId));
    } else if (response is Failure<String, bool>) {
      emit(UpdateServiceOrderErrorState(error: response.failure.validate()));
    } else {
      emit(const UpdateServiceOrderErrorState(error: 'حدث خطأ غير متوقع'));
    }
  }

  Future<void> deleteService(ServiceModel service) async {
    emit(DeleteServiceLoadingState());
    final response = await servicesRepository.deleteService(service);
    if (response is Success) {
      emit(DeleteServiceSuccessState());
    } else if (response is Failure<String, bool>) {
      emit(DeleteServiceErrorState(error: response.failure.validate()));
    } else {
      emit(const DeleteServiceErrorState(error: 'حدث خطأ غير متوقع'));
    }
  }

  bool isOwnerOf(ServiceModel service) {
    final uid = auth.currentUser?.uid;
    return uid != null && uid == service.userId;
  }
}
