// Учебная модель: данные живут только до перезапуска приложения.
// В реальном приложении проверку пароля выполняет сервер.
class UserAccount {
  String fullName = 'Иванов Иван Иванович';
  String email = 'test123@mail.ru';
  String _password = 'Test_123';
  String avatar = 'assets/images/pasta.jpg';

  bool authenticate(String email, String password) =>
      this.email.toLowerCase() == email.trim().toLowerCase() &&
      _password == password;

  void save({
    required String fullName,
    required String email,
    required String password,
  }) {
    this.fullName = fullName.trim();
    this.email = email.trim();
    _password = password;
  }
}
