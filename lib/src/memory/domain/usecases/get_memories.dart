import 'package:reminiss/core/usecases/usecases.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';
import 'package:reminiss/src/memory/domain/repo/memory_repo.dart';

class GetMemories extends UseCaseWithoutParams<List<Memory>> {
  GetMemories(this._repo);

  final MemoryRepo _repo;

  @override
  RFuture<List<Memory>> call() => _repo.getMemories();
}
