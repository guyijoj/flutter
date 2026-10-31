import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../routes.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key, required this.account});

  final UserAccount account;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Выйти',
    icon: const Icon(Icons.logout),
    onPressed: () {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).clearSnackBars();
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
    },
  );
}
