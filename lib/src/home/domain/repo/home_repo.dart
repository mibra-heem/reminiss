import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';

abstract class HomeRepo {
  const HomeRepo();

  RFuture<List<Memory>> getLatestMemories();
}
