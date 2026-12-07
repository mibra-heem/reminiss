import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';
import 'package:reminiss/src/memory/domain/usecases/add_memory.dart';
import 'package:reminiss/src/memory/domain/usecases/get_memories.dart';

part 'memory_event.dart';
part 'memory_state.dart';

class MemoryBloc extends Bloc<MemoryEvent, MemoryState> {
  MemoryBloc({required AddMemory addMemory, required GetMemories getMemories})
    : _addMemory = addMemory,
      _getMemories = getMemories,
      super(MemoryInitial()) {
    on<MemoryEvent>((event, emit) {});
    on<AddMemoryEvent>((event, emit) async {
      emit(const AddingMemory());
      final result = await _addMemory(event.memory);
      result.fold((f) {
        emit(AddMemoryError(f.errorMessage));
      }, (_) {
        emit(const MemoryAdded());
        debugPrint('Memory has been added successfully.');
      });
    });
    on<GetMemoriesEvent>((event, emit) async {
      emit(LoadingMemories());
      final result = await _getMemories();
      result.fold(
        (f) {
          emit(LoadMemoryError(f.errorMessage));
        },
        (memories) {
          debugPrint('Memories Fetched => $memories');
          emit(MemoriesLoaded(memories));
        },
      );
    });
  }

  final AddMemory _addMemory;
  final GetMemories _getMemories;
}
