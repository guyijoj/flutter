import 'package:flutter/material.dart';

// Прокрутка сохраняет доступ к кнопкам на низком экране и с клавиатурой.
class FormLayout extends StatelessWidget {
  const FormLayout({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: child,
        ),
      ),
    ),
  );
}
