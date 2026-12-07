part of 'memory_bloc.dart';

sealed class MemoryState extends Equatable {
  const MemoryState();

  @override
  List<Object> get props => [];
}

final class MemoryInitial extends MemoryState {}

final class LoadingMemories extends MemoryState {}

final class MemoriesLoaded extends MemoryState {
  const MemoriesLoaded(this.memories);
  final List<Memory> memories;
  @override
  List<Object> get props => [memories];
}

final class AddingMemory extends MemoryState {
  const AddingMemory();
}

final class MemoryAdded extends MemoryState {
  const MemoryAdded();
}

final class LoadMemoryError extends MemoryState {
  const LoadMemoryError(this.message);
  final String message;
  @override
  List<Object> get props => [message];
}

final class AddMemoryError extends MemoryState {
  const AddMemoryError(this.message);
  final String message;
  @override
  List<Object> get props => [message];
}
