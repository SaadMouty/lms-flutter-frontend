class logIn {
  final String password;
  final String fullName;

  logIn({required this.fullName, required this.password});

  factory logIn.fromJson(jsonData) {
    return logIn(
        fullName: jsonData['fullname'], password: jsonData['password']);
  }
}
