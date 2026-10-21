import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../widgets/account_form.dart';
import '../widgets/form_layout.dart';
import 'profile_page.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key, required this.account});
  final UserAccount account;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Регистрация'), centerTitle: true),
    body: FormLayout(
      child: Column(
        children: [
          AccountForm(
            buttonText: 'Зарегистрироваться',
            onSave: (name, email, password) {
              account.save(fullName: name, email: email, password: password);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => ProfilePage(account: account),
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
