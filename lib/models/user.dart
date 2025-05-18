class UserModel {
  final String uid;
  final String email;
  final String? password;
  String name;
  double balance;
  String cardNumber;
  String cardExpiry;
  List<Map<String, dynamic>> paymentMethods;

  UserModel({
    required this.uid,
    required this.email,
    this.password,
    this.name = '',
    this.balance = 0.0,
    this.cardNumber = '',
    this.cardExpiry = '',
    this.paymentMethods = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'password': password ?? '',
      'name': name,
      'balance': balance,
      'cardNumber': cardNumber,
      'cardExpiry': cardExpiry,
      'paymentMethods': paymentMethods,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      password: map['password'],
      name: map['name'] ?? '',
      balance: (map['balance'] ?? 0.0).toDouble(),
      cardNumber: map['cardNumber'] ?? '',
      cardExpiry: map['cardExpiry'] ?? '',
      paymentMethods: List<Map<String, dynamic>>.from(map['paymentMethods'] ?? []),
    );
  }
}
