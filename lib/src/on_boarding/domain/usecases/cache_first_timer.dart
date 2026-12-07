import 'package:reminiss/core/usecases/usecases.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/on_boarding/domain/repos/on_boarding_repo.dart';

class CacheFirstTimer extends UseCaseWithoutParams<void>{

  const CacheFirstTimer(this._repo);

  final OnBoardingRepo _repo;

  @override
  RFuture<void> call() => _repo.cacheFirstTimer();
  
}
