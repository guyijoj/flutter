import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../widgets/form_layout.dart';
import '../widgets/text_field.dart';
import 'register_page.dart';
import 'restaurant_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.account});
  final UserAccount account;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!widget.account.authenticate(_email.text, _password.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Неверный email или пароль')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RestaurantPage(account: widget.account),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Basilico')),
    body: FormLayout(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Добро пожаловать!\nВойдите в свой аккаунт\nИли создайте новый',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 32),
            CustomTextFormField(
              inputType: InputFieldType.email,
              labelText: 'Email',
              controller: _email,
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: 16),
            CustomTextFormField(
              inputType: InputFieldType.password,
              labelText: 'Пароль',
              controller: _password,
              focusNode: _passwordFocus,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Восстановление доступа'),
                    content: const Text(
                      'В учебной версии восстановление через почту недоступно. '
                      'Для проверки используйте test123@mail.ru и пароль Test_123 '
                      'или создайте новый аккаунт.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Понятно'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Забыли пароль?'),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: FilledButton(
                onPressed: _submit,
                child: const Text('Войти'),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'Тестовый вход: test123@mail.ru · Test_123',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Нет аккаунта?'),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RegisterPage(account: widget.account),
                    ),
                  ),
                  child: const Text('Зарегистрируйтесь'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
