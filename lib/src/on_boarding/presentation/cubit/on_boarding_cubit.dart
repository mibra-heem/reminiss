import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:reminiss/src/on_boarding/domain/usecases/cache_first_timer.dart';
import 'package:reminiss/src/on_boarding/domain/usecases/check_if_user_is_first_timer.dart';

part 'on_boarding_state.dart';

class OnBoardingCubit extends Cubit<OnBoardingState> {
  OnBoardingCubit({
    required CacheFirstTimer cacheFirstTimer,
    required CheckIfUserIsFirstTimer checkIfUserIsFirstTimer,
  }) :
    _cacheFirstTimer = cacheFirstTimer,
    _checkIfUserIsFirstTimer = checkIfUserIsFirstTimer,
   super(const OnBoardingInitial());

  final CacheFirstTimer _cacheFirstTimer;
  final CheckIfUserIsFirstTimer _checkIfUserIsFirstTimer;


  Future<void> cacheFirstTimer() async{
    emit(const CachingFirstTimer());
    final result = await _cacheFirstTimer();

    result.fold(
      (failure){
        if(kDebugMode) print('1 Failure: $failure');
         emit(OnBoardingError(message: failure.errorMessage));
      }, 
      (success) { 
        if(kDebugMode) print('1 Success: ');
        emit(const UserFirstTimeCached());
      },
    );

  }

  Future<void> checkIfUserIsFirstTimer() async{
    emit(const CheckingIfUserIsFirstTimer());
    final result = await _checkIfUserIsFirstTimer();

    result.fold(
      (failure) { 
        if(kDebugMode) print('2 Failure: $failure');
        emit(const OnBoardingStatus(isFirstTime: true));
      }, 
      (success){
        if(kDebugMode) print('2 Success : $success');
        emit(OnBoardingStatus(isFirstTime: success));
      } 
    );

  }

}
