class User {
  final int? id;
  final String username;
  final String password;

  const User({
    this.id,
    required this.username,
    required this.password,
  });

  User copy({
    int? id,
    String? username,
    String? password,
  }) =>
      User(
        id: id ?? this.id,
        username: username ?? this.username,
        password: password ?? this.password,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'username': username,
        'password': password,
      };

  static User fromMap(Map<String, Object?> map) => User(
        id: map['id'] as int?,
        username: map['username'] as String,
        password: map['password'] as String,
      );
}
