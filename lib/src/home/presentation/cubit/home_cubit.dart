import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:reminiss/src/home/domain/usecases/get_latest_memories.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(GetLatestMemories getLatestMemories)
    : _getLatestMemories = getLatestMemories,
      super(HomeInitial());

  final GetLatestMemories _getLatestMemories;

  Future<void> getLatestMemories() async {
    emit(HomeLoading());

    final result = await _getLatestMemories();

    result.fold(
      (failure) {
        emit(HomeError(failure.errorMessage));
      },
      (memories) {
        emit(LatestMemoriesLoaded(memories));
      },
    );
  }
}
