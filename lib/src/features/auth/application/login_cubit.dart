import 'package:flutter_bloc/flutter_bloc.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginInitial());

  void toggleRememberMe(bool newValue) {
  final remember = newValue;
    if (state is LoginLoading) {
      emit(LoginLoading(isRememberMeChecked: remember));
    } else if (state is LoginSuccess) {
      emit(LoginSuccess(isRememberMeChecked: remember));
    } else if (state is LoginFailure) {
      final err = state is LoginFailure ? (state as LoginFailure).errorMessage : '';
      emit(LoginFailure(err, isRememberMeChecked: remember));
    } else {
      emit(LoginInitial(isRememberMeChecked: remember));
    }
  }

  Future<void> submitLogin({required String email, required String password}) async {
    // Emit loading state
    emit(LoginLoading(isRememberMeChecked: state.isRememberMeChecked));

    try {
      // Simulate network delay and simple validation
      await Future.delayed(const Duration(seconds: 2));

      // Fake logic: accept if email contains 'user' and password == 'password'
      if (email.contains('user') && password == 'password') {
        emit(LoginSuccess(isRememberMeChecked: state.isRememberMeChecked));
      } else {
        emit(LoginFailure('Invalid credentials', isRememberMeChecked: state.isRememberMeChecked));
      }
    } catch (e) {
      emit(LoginFailure('Unexpected error', isRememberMeChecked: state.isRememberMeChecked));
    }
  }
}