abstract class LoginState {
  final bool isRememberMeChecked;

  const LoginState({this.isRememberMeChecked = false});
}

class LoginInitial extends LoginState {
  const LoginInitial({super.isRememberMeChecked = false});
}

class LoginLoading extends LoginState {
  const LoginLoading({super.isRememberMeChecked = false});
}

class LoginSuccess extends LoginState {
  const LoginSuccess({super.isRememberMeChecked = false});
}

class LoginFailure extends LoginState {
  final String errorMessage;
  const LoginFailure(this.errorMessage, {super.isRememberMeChecked = false});
}
