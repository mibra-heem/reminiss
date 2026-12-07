import 'package:reminiss/core/usecases/usecases.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';
import 'package:reminiss/src/memory/domain/repo/memory_repo.dart';

class DeleteMemory extends UseCaseWithParams<void, List<Memory>>{

  DeleteMemory(this._repo);

  final MemoryRepo _repo;
  
  @override
  RFuture<void> call(List<Memory> chat) => _repo.deleteMemory(chat);
  
}
