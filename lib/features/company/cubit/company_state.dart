part of 'company_cubit.dart';

sealed class CompanyState {}

final class CompanyInitial extends CompanyState {}

// Add Company
final class AddCompanyLoadingState extends CompanyState {}

final class AddCompanySuccessState extends CompanyState {}

final class AddCompanyErrorState extends CompanyState {
  final String error;

  AddCompanyErrorState({required this.error});
}

//Update Company
class UpdateCompanyLoadingState extends CompanyState {}

class UpdateCompanySuccessState extends CompanyState {}

class UpdateCompanyErrorState extends CompanyState {
  final String error;

  UpdateCompanyErrorState({required this.error});
}

//Get Company
class GetCompanyLoadingState extends CompanyState {}

class GetCompanySuccessState extends CompanyState {
  final List<CompanyModel> companies;

  GetCompanySuccessState({required this.companies});
}

class GetCompanyErrorState extends CompanyState {
  final String error;

  GetCompanyErrorState({required this.error});
}

//Delete Company
class DeleteCompanyLoadingState extends CompanyState {}

class DeleteCompanySuccessState extends CompanyState {}

class DeleteCompanyErrorState extends CompanyState {
  final String error;

  DeleteCompanyErrorState({required this.error});
}

//Update Company Order
class UpdateCompanyOrderLoadingState extends CompanyState {
  final String companyId;

  UpdateCompanyOrderLoadingState({required this.companyId});
}

class UpdateCompanyOrderSuccessState extends CompanyState {
  final String companyId;

  UpdateCompanyOrderSuccessState({required this.companyId});
}

class UpdateCompanyOrderErrorState extends CompanyState {
  final String error;

  UpdateCompanyOrderErrorState({required this.error});
}

