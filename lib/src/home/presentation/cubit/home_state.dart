part of 'home_cubit.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

final class HomeInitial extends HomeState {}

final class HomeLoading extends HomeState {}

class LatestMemoriesLoaded extends HomeState {
  const LatestMemoriesLoaded(this.memories);

  final List<Memory> memories;

  @override
  List<Object> get props => [memories];
}

class HomeError extends HomeState {
  const HomeError(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
