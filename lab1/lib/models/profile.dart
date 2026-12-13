class Profile {
  const Profile({required this.name, required this.group});

  const Profile.empty() : name = '', group = '';

  final String name;
  final String group;

  bool get hasName => name.isNotEmpty;

  Profile copyWith({String? name, String? group}) {
    return Profile(name: name ?? this.name, group: group ?? this.group);
  }
}
