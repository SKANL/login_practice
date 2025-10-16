import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../application/login_cubit.dart';
import '../../application/login_state.dart';

class SubmitButton extends StatefulWidget {
  final VoidCallback onPressed;
  const SubmitButton({required this.onPressed, super.key});

  @override
  State<SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<SubmitButton> {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails d) => setState(() => _scale = 0.95);
  void _onTapUp(TapUpDetails d) => setState(() => _scale = 1.0);
  void _onTapCancel() => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(builder: (context, state) {
      final isLoading = state is LoginLoading;
      return GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 120),
          scale: _scale,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: _scale < 1 ? const Color.fromRGBO(0, 0, 0, 0.18) : const Color.fromRGBO(0, 0, 0, 0.12),
                  blurRadius: _scale < 1 ? 18 : 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Opacity(
              opacity: isLoading ? 0.95 : 1.0,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  gradient: const LinearGradient(colors: [Color(0xFFFF3DA0), Color(0xFF6A2CF6)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                  boxShadow: [BoxShadow(color: const Color.fromRGBO(106, 44, 246, 0.18), blurRadius: 16, offset: const Offset(0, 8))],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    elevation: 0,
                  ),
                  onPressed: isLoading ? null : widget.onPressed,
                  child: isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white))
                      : const Text('Login', style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
