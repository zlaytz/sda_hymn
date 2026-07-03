class Hymn {
  final int number;
  final String title;
  final String topicalIndex;
  final String lang; // ✅ ADDED

  final String stanza1;
  final String stanza2;
  final String stanza3;
  final String stanza4;
  final String chorus;
  final String stanza5;
  final String stanza6;

  Hymn({
    required this.number,
    required this.title,
    required this.topicalIndex,
    required this.lang, // ✅ ADDED

    required this.stanza1,
    required this.stanza2,
    required this.stanza3,
    required this.stanza4,
    required this.chorus,
    required this.stanza5,
    required this.stanza6,
  });

  // ================= SAFE FACTORY =================
  factory Hymn.fromMap(Map<String, dynamic> map) {
    return Hymn(
      number: int.tryParse(map['number'].toString()) ?? 0, // ✅ FIXED
      title: (map['title'] ?? '').toString(),
      topicalIndex: (map['topical_index'] ?? '').toString(),

      lang: (map['lang'] ?? '').toString(), // ✅ FIXED

      stanza1: (map['stanza1'] ?? '').toString(),
      stanza2: (map['stanza2'] ?? '').toString(),
      stanza3: (map['stanza3'] ?? '').toString(),
      stanza4: (map['stanza4'] ?? '').toString(),
      chorus: (map['chorus'] ?? '').toString(),
      stanza5: (map['stanza5'] ?? '').toString(),
      stanza6: (map['stanza6'] ?? '').toString(),
    );
  }

  // ================= FULL LYRICS =================
  String get fullLyrics => [
    stanza1,
    stanza2,
    stanza3,
    stanza4,
    chorus,
    stanza5,
    stanza6,
  ].where((e) => e.trim().isNotEmpty).join("\n\n");
}
