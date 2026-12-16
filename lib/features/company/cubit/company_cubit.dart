import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/helpers/helper_user.dart';
import '../../../core/networking/type_response.dart';
import '../../../core/shared/validate.dart';
import '../data/company_model.dart';
import '../data/company_repository.dart';

part 'company_state.dart';

class CompanyCubit extends Cubit<CompanyState> {
  CompanyCubit({required this.auth, required this.companyRepository, required this.userHelper})
    : super(CompanyInitial());

  final FirebaseAuth auth;
  List<CompanyModel> companies = [];
  final UserHelper userHelper;
  final BaseCompanyRepository companyRepository;

  late TextEditingController nameCompanyController;

  void addCompany(CompanyModel company) async {
    emit(AddCompanyLoadingState());
    final response = await companyRepository.addCompany(company);
    if (response is Success) {
      emit(AddCompanySuccessState());
    } else {
      emit(AddCompanyErrorState(error: response.failure.validate()));
    }
  }

  void getAllCompanies() async {
    emit(GetCompanyLoadingState());
    final response = await companyRepository.getAllCompanies();
    if (response is Success && !isClosed) {
      companies = response.success ?? [];
      emit(GetCompanySuccessState(companies: companies));
    } else {
      emit(GetCompanyErrorState(error: response.failure.validate()));
    }
  }

  void updateCompany(CompanyModel company, String? oldImages, {String? oldCompanyName}) async {
    emit(UpdateCompanyLoadingState());
    final response = await companyRepository.updateCompany(
      company: company,
      oldImageUri: oldImages,
      oldCompanyName: oldCompanyName,
    );
    if (response is Success && !isClosed) {
      emit(UpdateCompanySuccessState());
    } else {
      emit(UpdateCompanyErrorState(error: response.failure.validate()));
    }
  }

  void deleteCompany({required String companyImage, required String companyId}) async {
    emit(DeleteCompanyLoadingState());
    final response = await companyRepository.deleteCompany(
      companyImage: companyImage,
      companyId: companyId,
    );
    if (response is Success) {
      emit(DeleteCompanySuccessState());
    } else {
      emit(DeleteCompanyErrorState(error: response.failure.validate()));
    }
  }

  Future<void> updateCompanyOrder({required String companyId, required int order}) async {
    emit(UpdateCompanyOrderLoadingState(companyId: companyId));
    final response = await companyRepository.updateCompanyOrder(
      companyId: companyId,
      order: order,
    );
    if (response is Success) {
      final companyIndex = companies.indexWhere((c) => c.id == companyId);
      if (companyIndex != -1) {
        companies[companyIndex] = companies[companyIndex].copyWith(order: order);
        companies.sort((a, b) => a.order.compareTo(b.order));
      }
      emit(UpdateCompanyOrderSuccessState(companyId: companyId));
    } else {
      emit(UpdateCompanyOrderErrorState(error: response.failure.validate()));
    }
  }

  String? validateNameCompany() {
    return InputValidation.validationTextField(
      controller: nameCompanyController,
      error: 'يجب إدخال اسم الشركة.',
      lengthMinError: 'يجب إدخال ٣ أحرف كحد أدنى.',
      lengthMaxError: "يجب إدخال ٣٠ حرف كحد أقصى.",
      main: 3,
      max: 30,
    );
  }

  @override
  Future<void> close() {
    companies.clear();
    return super.close();
  }
}
