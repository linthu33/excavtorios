class User {
  final String? id;
  final String username;
  final String passwordHash;
  final String role;
  final String name;
  // 🔐 Admin ခွင့်ပြုချက် — pending / approved / rejected (status မပါလာလျှင် approved အဖြစ် ယူဆ)
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    this.id,
    required this.username,
    required this.passwordHash,
    this.role = 'user',
    required this.name,
    this.status = 'approved',
    this.createdAt,
    this.updatedAt,
  });

  // JSON မှ Dart Object သို့ ပြောင်းရန်
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'],
      username: json['username'] ?? '', //
      passwordHash: json['password_hash'] ?? '', //[cite: 1]
      role: json['role'] ?? 'user', //[cite: 1]
      name: json['name'] ?? '', //[cite: 1]
      status: json['status'] ?? 'approved', //[cite: 1]
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null, //[cite: 1]
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null, //[cite: 1]
    );
  }

  // Dart Object မှ JSON သို့ ပြောင်းရန်
  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'username': username, //[cite: 1]
      'password_hash': passwordHash, //[cite: 1]
      'role': role, //[cite: 1]
      'name': name, //[cite: 1]
      'status': status, //[cite: 1]
      if (createdAt != null)
        'createdAt': createdAt?.toIso8601String(), //[cite: 1]
      if (updatedAt != null)
        'updatedAt': updatedAt?.toIso8601String(), //[cite: 1]
    };
  }
}
