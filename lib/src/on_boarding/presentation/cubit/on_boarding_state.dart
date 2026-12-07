part of 'on_boarding_cubit.dart';

sealed class OnBoardingState extends Equatable {
  const OnBoardingState();

  @override
  List<Object> get props => [];
}

final class OnBoardingInitial extends OnBoardingState {

  const OnBoardingInitial();
  
}

class CachingFirstTimer extends OnBoardingState{
  const CachingFirstTimer();

}

class CheckingIfUserIsFirstTimer extends OnBoardingState{
  const CheckingIfUserIsFirstTimer();

}

class UserFirstTimeCached extends OnBoardingState{
  const UserFirstTimeCached();

}

class OnBoardingStatus extends OnBoardingState{
  const OnBoardingStatus({required this.isFirstTime});

  final bool isFirstTime;

  @override
  List<bool> get props => [isFirstTime];

}

class OnBoardingError extends OnBoardingState{
  const OnBoardingError({required this.message});

  final String message;

  @override
  List<String> get props => [message];

}
