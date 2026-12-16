import '../services/services_locator.dart';

class Response<F, S> {
  final F? failure;
  final S? success;
  Response({this.failure, this.success});
}

class Success<F, S> implements Response<F, S> {
  @override
  final S success;
  Success(this.success);

  @override
  F? get failure => null;
}

class Failure<F, S> implements Response<F, S> {
  @override
  final F failure;
  Failure(this.failure){
        logger.e(failure.toString());

  }

  @override
  S? get success => null;
}
