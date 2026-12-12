import 'package:flutter/material.dart';

import '../theme/theme_toggle_action.dart';

import '../models/user_account.dart';
import '../widgets/account_form.dart';
import '../widgets/form_layout.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key, required this.account});
  final UserAccount account;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Регистрация'),
      centerTitle: true,
      actions: const [ThemeToggleAction()],
    ),
    body: FormLayout(
      child: Column(
        children: [
          AccountForm(
            buttonText: 'Зарегистрироваться',
            onSave: (name, email, password) {
              account.save(fullName: name, email: email, password: password);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Регистрация завершена. Войдите в аккаунт.'),
                ),
              );
            },
          ),
          const SizedBox(height: 40),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Уже есть аккаунт?'),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Войдите'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
