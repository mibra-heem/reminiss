import 'package:equatable/equatable.dart';
import 'package:reminiss/core/usecases/usecases.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/auth/domain/repos/auth_repo.dart';

class SignUp extends UseCaseWithParams<String,SignUpParams>{

  SignUp(this._repo);

  final AuthRepo _repo;
  
  @override
  RFuture<String> call(SignUpParams params) => _repo.signUp(
    email: params.email,
    fullName: params.name,
    password: params.password,
  );
}

class SignUpParams extends Equatable{

  const SignUpParams({
    required this.name,
    required this.email,
    required this.password,
  });

  const SignUpParams.empty(): this(email: '', name: '',  password: '');

  final String email;
  final String name;
  final String password;

  @override
  List<Object?> get props => [email, name, password];

}
