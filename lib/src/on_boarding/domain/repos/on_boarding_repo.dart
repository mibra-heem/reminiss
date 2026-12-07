import 'package:reminiss/core/utils/typedef.dart';

abstract class OnBoardingRepo {

  const OnBoardingRepo();

  RFuture<void> cacheFirstTimer(); 

  RFuture<bool> checkIfUserIsFirstTimer();
}
