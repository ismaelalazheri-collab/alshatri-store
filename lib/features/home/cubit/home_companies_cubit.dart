import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/extensions/string_extension.dart';
import '../../../core/networking/type_response.dart';
import '../../company/data/company_model.dart';
import '../../company/data/company_repository.dart';

part 'home_companies_state.dart';

class HomeCompaniesCubit extends Cubit<HomeCompaniesState> {
  HomeCompaniesCubit({required this.companyRepository}) : super(HomeCompaniesInitial());

  final BaseCompanyRepository companyRepository;

  static const int defaultLimit = 10;

  Future<void> fetchCompanies({int limit = defaultLimit}) async {
    emit(HomeCompaniesLoading());
    final response = await companyRepository.getCompaniesLimit(limit);
    if (isClosed) return;
    if (response is Success<String, List<CompanyModel>>) {
      emit(HomeCompaniesSuccess(companies: response.success));
    } else if (response is Failure<String, List<CompanyModel>>) {
      emit(HomeCompaniesError(message: response.failure.validate()));
    }
  }
}
