import 'package:flutter/material.dart';

import '../theme/theme_toggle_action.dart';

import '../models/user_account.dart';
import '../widgets/account_form.dart';
import '../widgets/form_layout.dart';
import '../widgets/logout_button.dart';
import '../routes.dart';
import '../widgets/app_navigation_bar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.account});
  final UserAccount account;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<void> _chooseAvatar() async {
    final avatar = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Выберите фото профиля'),
        children: [
          for (final image in ['pasta', 'pizza', 'salad', 'steak', 'dessert'])
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.pop(context, 'assets/images/$image.jpg'),
              child: Image.asset(
                'assets/images/$image.jpg',
                height: 90,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
    if (avatar != null && mounted) {
      setState(() => widget.account.avatar = avatar);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Профиль'),
      centerTitle: true,
      actions: [
        const ThemeToggleAction(),
        LogoutButton(account: widget.account),
      ],
    ),
    bottomNavigationBar: const AppNavigationBar(selectedIndex: 1),
    body: FormLayout(
      child: Column(
        children: [
          Semantics(
            label: 'Изменить фото профиля',
            button: true,
            child: InkWell(
              onTap: _chooseAvatar,
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      widget.account.avatar,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const Icon(Icons.camera_alt, color: Colors.white, size: 40),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          AccountForm(
            initialName: widget.account.fullName,
            initialEmail: widget.account.email,
            buttonText: 'Сохранить',
            onSave: (name, email, password) {
              widget.account.save(
                fullName: name,
                email: email,
                password: password,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Данные профиля сохранены')),
              );
            },
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              Routes.home,
              (_) => false,
            ),
            child: const Text('Перейти в меню ресторана'),
          ),
        ],
      ),
    ),
  );
}
