import 'package:reminiss/core/usecases/usecases.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/auth/domain/entities/local_user.dart';
import 'package:reminiss/src/auth/domain/repos/auth_repo.dart';

class CacheUserData extends UseCaseWithParams<void, LocalUser>{
  CacheUserData(this._repo);

  final AuthRepo _repo;
  @override
  RFuture<void> call(LocalUser user) => _repo.cacheUserData(user);
}
