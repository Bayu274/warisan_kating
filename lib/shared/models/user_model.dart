class User {
  final String id;
  final String name;
  final String contact;
  final String email;
  final String studyProgram;
  final String photoUrl;

  const User({
    required this.id,
    required this.name,
    required this.contact,
    this.email = '',
    this.studyProgram = '',
    this.photoUrl = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'contact': contact,
        'email': email,
        'studyProgram': studyProgram,
        'photoUrl': photoUrl,
      };

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        contact: map['contact'] as String? ?? '',
        email: map['email'] as String? ?? '',
        studyProgram: map['studyProgram'] as String? ?? '',
        photoUrl: map['photoUrl'] as String? ?? '',
      );

  User copyWith({
    String? id,
    String? name,
    String? contact,
    String? email,
    String? studyProgram,
    String? photoUrl,
  }) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        contact: contact ?? this.contact,
        email: email ?? this.email,
        studyProgram: studyProgram ?? this.studyProgram,
        photoUrl: photoUrl ?? this.photoUrl,
      );
}
