import 'package:flutter/material.dart';

enum InputFieldType { name, email, password, confirmPassword }

class CustomTextFormField extends StatefulWidget {
  const CustomTextFormField({
    super.key,
    required this.inputType,
    required this.labelText,
    required this.controller,
    this.hintText,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.passwordController,
  });

  final InputFieldType inputType;
  final String labelText;
  final String? hintText;
  final TextEditingController controller;
  final TextEditingController? passwordController;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  static String? validate(
    InputFieldType type,
    String? value, {
    String? password,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Заполните поле';
    }
    switch (type) {
      case InputFieldType.name:
        if (!RegExp(r'^[A-Za-zА-Яа-яЁё]+(?: +[A-Za-zА-Яа-яЁё]+)*$')
            .hasMatch(value.trim())) {
          return 'Имя может содержать только буквы и пробелы';
        }
      case InputFieldType.email:
        if (!RegExp(
          r'^[A-Za-z0-9!#$%&\x27*+/=?^_`{|}~-]+(?:\.[A-Za-z0-9!#$%&\x27*+/=?^_`{|}~-]+)*@[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?)+$',
        ).hasMatch(value.trim())) {
          return 'Введите корректный email, например name@mail.ru';
        }
      case InputFieldType.password:
        if (value.length < 6 ||
            !RegExp(r'[A-Za-zА-Яа-яЁё]').hasMatch(value) ||
            !RegExp(r'\d').hasMatch(value) ||
            !RegExp(r'[+_\-]').hasMatch(value) ||
            RegExp(r'\s').hasMatch(value)) {
          return 'Не менее 6 символов: буквы, цифры и +, _ или -; без пробелов';
        }
      case InputFieldType.confirmPassword:
        if (value != password) return 'Пароли не совпадают';
    }
    return null;
  }

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _hidePassword = true;

  @override
  Widget build(BuildContext context) {
    final isPassword =
        widget.inputType == InputFieldType.password ||
        widget.inputType == InputFieldType.confirmPassword;
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: isPassword && _hidePassword,
      autocorrect: !isPassword && widget.inputType == InputFieldType.name,
      enableSuggestions: !isPassword,
      keyboardType: widget.inputType == InputFieldType.email
          ? TextInputType.emailAddress
          : TextInputType.text,
      textCapitalization: widget.inputType == InputFieldType.name
          ? TextCapitalization.words
          : TextCapitalization.none,
      textInputAction: widget.textInputAction,
      onFieldSubmitted:
          widget.onFieldSubmitted ?? (_) => FocusScope.of(context).nextFocus(),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        prefixIcon: Icon(switch (widget.inputType) {
          InputFieldType.name => Icons.person_outline,
          InputFieldType.email => Icons.email_outlined,
          _ => Icons.security,
        }),
        suffixIcon: isPassword
            ? IconButton(
                tooltip: _hidePassword ? 'Показать пароль' : 'Скрыть пароль',
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,
      ),
      validator: (value) => CustomTextFormField.validate(
        widget.inputType,
        value,
        password: widget.passwordController?.text,
      ),
    );
  }
}
