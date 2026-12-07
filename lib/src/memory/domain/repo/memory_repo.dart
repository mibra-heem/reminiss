import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';

abstract class MemoryRepo {
  const MemoryRepo();
  RFuture<void> addMemory(Memory memory);
  RFuture<void> deleteMemory(List<Memory> chat);
  RFuture<void> editMemory(Memory memory);
  RFuture<List<Memory>> getMemories();
  
}
