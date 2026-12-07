import 'package:reminiss/core/usecases/usecases.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/profile/features/theme/domain/repo/theme_repo.dart';

class LoadThemeMode extends UseCaseWithoutParams<int>{

  const LoadThemeMode(this._repo);

  final ThemeRepo _repo;

  @override
  RFuture<int> call() => _repo.loadThemeMode();
}
