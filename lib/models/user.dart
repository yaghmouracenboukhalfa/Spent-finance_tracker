class User {
  String name;
  String password;
  String verificationSentence;
  int avatarIndex; // index into the shared avatar icon list

  User({
    required this.name,
    required this.password,
    required this.verificationSentence,
    this.avatarIndex = 0,
  });

  void setVerificationSentence(String sentence) {
    verificationSentence = sentence;
  }

  void changePassword(String newPassword) {
    password = newPassword;
  }

  void changeName(String newName) {
    name = newName;
  }

  void changeAvatar(int newIndex) {
    avatarIndex = newIndex;
  }

  void deleteAccount() {
    name = '';
    password = '';
    verificationSentence = '';
  }

  void createAccount(String name, String password, String verificationSentence) {
    this.name = name;
    this.password = password;
    this.verificationSentence = verificationSentence;
  }

  bool login(String name, String password) {
    if (this.name == name && this.password == password) {
      print('Login successful');
      return true;
    } else {
      print('Login failed');
      return false;
    }
  }

  bool verifyIdentity(String name, String sentence) {
    return this.name == name && verificationSentence == sentence;
  }

  // ---- JSON ----
  Map<String, dynamic> toJson() => {
        'name': name,
        'password': password,
        'verificationSentence': verificationSentence,
        'avatarIndex': avatarIndex,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        name: json['name'],
        password: json['password'],
        verificationSentence: json['verificationSentence'] ?? '',
        avatarIndex: json['avatarIndex'] ?? 0,
      );
}