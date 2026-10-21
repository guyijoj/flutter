import 'package:flutter/material.dart';

import 'text_field.dart';

class AccountForm extends StatefulWidget {
  const AccountForm({
    super.key,
    this.initialName = '',
    this.initialEmail = '',
    required this.buttonText,
    required this.onSave,
  });
  final String initialName;
  final String initialEmail;
  final String buttonText;
  final void Function(String name, String email, String password) onSave;

  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmationFocus = FocusNode();

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _confirmation]) {
      controller.dispose();
    }
    for (final focus in [_emailFocus, _passwordFocus, _confirmationFocus]) {
      focus.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final name = _name.text;
    final email = _email.text;
    widget.onSave(name, email, _password.text);
    _formKey.currentState?.reset();
    _name.text = name;
    _email.text = email;
    _password.clear();
    _confirmation.clear();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextFormField(
          inputType: InputFieldType.name,
          labelText: 'ФИО',
          controller: _name,
          onFieldSubmitted: (_) => _emailFocus.requestFocus(),
        ),
        const SizedBox(height: 16),
        CustomTextFormField(
          inputType: InputFieldType.email,
          labelText: 'Email',
          controller: _email,
          focusNode: _emailFocus,
          onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
        ),
        const SizedBox(height: 16),
        CustomTextFormField(
          inputType: InputFieldType.password,
          labelText: 'Пароль',
          hintText: 'Например, Basilico_123',
          controller: _password,
          focusNode: _passwordFocus,
          onFieldSubmitted: (_) => _confirmationFocus.requestFocus(),
        ),
        const SizedBox(height: 16),
        CustomTextFormField(
          inputType: InputFieldType.confirmPassword,
          labelText: 'Повторите пароль',
          controller: _confirmation,
          passwordController: _password,
          focusNode: _confirmationFocus,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 28),
        Center(
          child: FilledButton(
            onPressed: _submit,
            child: Text(widget.buttonText),
          ),
        ),
      ],
    ),
  );
}
