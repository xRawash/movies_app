class AvatarSeeds {
  static const List<String> avatars = [
    'Felix',
    'Aneka',
    'Milo',
    'Zoe',
    'Leo',
    'Mia',
    'Charlie',
    'Oliver',
    'Sasha',
    'Luna',
  ];

  static String getAvatarUrl(String? seed) {
    final effectiveSeed = (seed == null || seed.isEmpty) ? 'default' : seed;
    return 'https://api.dicebear.com/7.x/avataaars/png?seed=$effectiveSeed';
  }
}
