import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../application/login_cubit.dart';
import '../../application/login_state.dart';
import 'dart:ui';
import '../widgets/animated_background.dart';
import '../widgets/email_field.dart';
import '../widgets/password_field.dart';
import '../widgets/remember_me_checkbox.dart';
import '../widgets/submit_button.dart';
import '../widgets/app_logo.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Login'),
        ),
        body: const LoginForm(),
      ),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _isPasswordObscured = true;

  final RegExp _emailRegExp = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+");
  late final AnimationController _burstCtrl;
  late final AnimationController _staggerCtrl;
  // staged animation values
  late final Animation<double> _logoIn;
  late final Animation<double> _emailIn;
  late final Animation<double> _passwordIn;
  late final Animation<double> _checkboxIn;
  late final Animation<double> _buttonIn;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    // remove focus listener before disposing
    _passwordFocus.removeListener(_onPasswordFocusChanged);
    _passwordFocus.dispose();
    _burstCtrl.dispose();
    _staggerCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _burstCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _staggerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

    _logoIn = CurvedAnimation(parent: _staggerCtrl, curve: const Interval(0.0, 0.2, curve: Curves.easeOut));
    _emailIn = CurvedAnimation(parent: _staggerCtrl, curve: const Interval(0.2, 0.45, curve: Curves.easeOut));
    _passwordIn = CurvedAnimation(parent: _staggerCtrl, curve: const Interval(0.35, 0.65, curve: Curves.easeOut));
    _checkboxIn = CurvedAnimation(parent: _staggerCtrl, curve: const Interval(0.55, 0.8, curve: Curves.easeOut));
    _buttonIn = CurvedAnimation(parent: _staggerCtrl, curve: const Interval(0.75, 1.0, curve: Curves.easeOut));

    // start staggered entrance
    _staggerCtrl.forward();

    // register a named listener so we can remove it on dispose
    _passwordFocus.addListener(_onPasswordFocusChanged);
  }

  void _onPasswordFocusChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    context.read<LoginCubit>().submitLogin(email: email, password: password);
  }

  Future<void> _showSuccessBurst() async {
    try {
      await _burstCtrl.forward(from: 0.0);
      await Future.delayed(const Duration(milliseconds: 200));
      _burstCtrl.reverse();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginCubit, LoginState>(
      listener: (context, state) async {
        if (state is LoginFailure) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage)));
        } else if (state is LoginSuccess) {
          // show small success burst animation
          await _showSuccessBurst();
          if (!mounted) return;
          ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content: Text('Login successful')));
        }
      },
      child: AnimatedGradientBackground(
        child: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 24),
                      // floating logo
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          FadeTransition(
                            opacity: _logoIn,
                            child: ScaleTransition(scale: _logoIn, child: AppLogo(size: 140, rotationSeconds: 10.0)),
                          ),
                          // success burst overlay
                          Positioned.fill(
                            child: IgnorePointer(
                              child: AnimatedBuilder(
                                animation: _burstCtrl,
                                builder: (context, child) {
                                  final v = Curves.easeOut.transform(_burstCtrl.value);
                                  return Opacity(
                                    opacity: 1 - v,
                                    child: Transform.scale(
                                      scale: 1 + v * 2.5,
                                      child: Container(
                                        decoration: BoxDecoration(shape: BoxShape.circle, color: Color.fromRGBO(106, 44, 246, 0.22 * (1 - v))),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color.fromRGBO(30, 22, 48, 0.45), // darker translucent glass
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color.fromRGBO(0, 0, 0, 0.45),
                                    blurRadius: 28,
                                    offset: const Offset(0, 14),
                                  )
                                ],
                                border: Border.all(color: const Color.fromRGBO(106, 44, 246, 0.16)),
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    // email field (staggered)
                                    FadeTransition(
                                      opacity: _emailIn,
                                      child: SlideTransition(
                                        position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(_emailIn),
                                        child: EmailField(
                                          controller: _emailController,
                                          focusNode: _emailFocus,
                                          onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                                          validator: (value) {
                                            if (value == null || value.isEmpty) return 'Email is required';
                                            if (!_emailRegExp.hasMatch(value)) return 'Enter a valid email';
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    // password field (staggered)
                                    FadeTransition(
                                      opacity: _passwordIn,
                                      child: SlideTransition(
                                        position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(_passwordIn),
                                        child: PasswordField(
                                          controller: _passwordController,
                                          focusNode: _passwordFocus,
                                          isObscured: _isPasswordObscured,
                                          onToggleObscure: () => setState(() => _isPasswordObscured = !_isPasswordObscured),
                                          onFieldSubmitted: (_) => _submit(),
                                          validator: (value) {
                                            if (value == null || value.isEmpty) return 'Password is required';
                                            if (value.length < 6) return 'Password must be at least 6 characters';
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    FadeTransition(opacity: _checkboxIn, child: const RememberMeCheckbox()),
                                    const SizedBox(height: 20),
                                    FadeTransition(opacity: _buttonIn, child: SubmitButton(onPressed: _submit)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}


