import 'package:reminiss/core/usecases/usecases.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/home/domain/repo/home_repo.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';

class GetLatestMemories extends UseCaseWithoutParams<List<Memory>> {
  GetLatestMemories(this._repo);

  final HomeRepo _repo;

  @override
  RFuture<List<Memory>> call() => _repo.getLatestMemories();
}
