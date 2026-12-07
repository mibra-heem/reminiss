import 'package:dartz/dartz.dart';
import 'package:reminiss/core/errors/exception.dart';
import 'package:reminiss/core/errors/failure.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/memory/data/datasource/memory_remote_data_src.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';
import 'package:reminiss/src/memory/domain/repo/memory_repo.dart';

class MemoryRepoImpl implements MemoryRepo {
  MemoryRepoImpl(this._remoteDataSrc);

  final MemoryRemoteDataSrc _remoteDataSrc;

  @override
  RFuture<void> deleteMemory(List<Memory> memory) async {
    try {
      await _remoteDataSrc.deleteMemory(memory);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure.fromException(e));
    }
  }

  @override
  RFuture<void> editMemory(Memory memory) async {
    try {
      await _remoteDataSrc.addMemory(memory);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure.fromException(e));
    }
  }

  @override
  RFuture<void> addMemory(Memory memory) async {
    try {
      await _remoteDataSrc.addMemory(memory);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure.fromException(e));
    }
  }

  @override
  RFuture<List<Memory>> getMemories() async {
    try {
      final memories = await _remoteDataSrc.getMemories();
      return Right(memories);
    } on ServerException catch (e) {
      return Left(ServerFailure.fromException(e));
    }
  }
}
