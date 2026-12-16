part of 'home_companies_cubit.dart';

sealed class HomeCompaniesState {}

final class HomeCompaniesInitial extends HomeCompaniesState {}

final class HomeCompaniesLoading extends HomeCompaniesState {}

final class HomeCompaniesSuccess extends HomeCompaniesState {
  final List<CompanyModel> companies;

  HomeCompaniesSuccess({required this.companies});
}

final class HomeCompaniesError extends HomeCompaniesState {
  final String message;

  HomeCompaniesError({required this.message});
}
