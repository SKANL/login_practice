import 'package:flutter/material.dart';

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isObscured;
  final VoidCallback onToggleObscure;
  final void Function(String) onFieldSubmitted;
  final String? Function(String?)? validator;

  const PasswordField({required this.controller, required this.focusNode, required this.isObscured, required this.onToggleObscure, required this.onFieldSubmitted, this.validator, super.key});

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  void _onFocus() {
    setState(() => _hasFocus = widget.focusNode.hasFocus);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        boxShadow: _hasFocus ? [BoxShadow(color: const Color.fromRGBO(0, 229, 255, 0.12), blurRadius: 18, spreadRadius: 1)] : [],
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        obscureText: widget.isObscured,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: 'Password',
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: Icon(widget.isObscured ? Icons.visibility_off : Icons.visibility, color: const Color.fromRGBO(255, 61, 160, 1.0)),
            onPressed: widget.onToggleObscure,
          ),
        ),
        validator: widget.validator,
        onFieldSubmitted: widget.onFieldSubmitted,
      ),
    );
  }
}
