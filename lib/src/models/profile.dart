class Profile {
  int id;
  String name;
  String surname;
  String matricula;
  String? photoPath;
  String phrase;

  Profile({
    this.id = 1,
    required this.name,
    required this.surname,
    required this.matricula,
    this.photoPath,
    required this.phrase,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'surname': surname,
    'matricula': matricula,
    'photo_path': photoPath,
    'phrase': phrase,
  };

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
    id: m['id'],
    name: m['name'],
    surname: m['surname'],
    matricula: m['matricula'],
    photoPath: m['photo_path'],
    phrase: m['phrase'],
  );
}
