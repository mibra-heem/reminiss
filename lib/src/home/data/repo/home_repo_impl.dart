import 'package:dartz/dartz.dart';
import 'package:reminiss/core/errors/exception.dart';
import 'package:reminiss/core/errors/failure.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/home/data/datasource/home_remote_data_src.dart';
import 'package:reminiss/src/home/domain/repo/home_repo.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';

class HomeRepoImpl implements HomeRepo {
  HomeRepoImpl(this._remoteDataSrc);

  final HomeRemoteDataSrc _remoteDataSrc;

  @override
  RFuture<List<Memory>> getLatestMemories() async {
    try {
      final memories = await _remoteDataSrc.getLatestMemories();
      return Right(memories);
    } on ServerException catch (e) {
      return Left(ServerFailure.fromException(e));
    }
  }

}
