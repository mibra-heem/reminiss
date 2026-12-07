part of 'memory_bloc.dart';

sealed class MemoryEvent extends Equatable {
  const MemoryEvent();

  @override
  List<Object> get props => [];
}

class AddMemoryEvent extends MemoryEvent {
  const AddMemoryEvent(this.memory);

  final Memory memory;
  @override
  List<Object> get props => [memory];
}

class GetMemoriesEvent extends MemoryEvent {}
