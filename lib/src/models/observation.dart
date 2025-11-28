class Observation {
  int? id;
  String title;
  String datetime; // ISO-8601
  double? lat;
  double? lng;
  String? locationText;
  int? durationSec;
  String category;
  String skyCondition;
  String description;
  String? photoPath;
  String? audioPath;
  String createdAt;

  Observation({
    this.id,
    required this.title,
    required this.datetime,
    this.lat,
    this.lng,
    this.locationText,
    this.durationSec,
    required this.category,
    required this.skyCondition,
    required this.description,
    this.photoPath,
    this.audioPath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'datetime': datetime,
      'lat': lat,
      'lng': lng,
      'location_text': locationText,
      'duration_sec': durationSec,
      'category': category,
      'sky_condition': skyCondition,
      'description': description,
      'photo_path': photoPath,
      'audio_path': audioPath,
      'created_at': createdAt,
    };
  }

  factory Observation.fromMap(Map<String, dynamic> m) => Observation(
    id: m['id'] as int?,
    title: m['title'],
    datetime: m['datetime'],
    lat: m['lat'] != null ? (m['lat'] as num).toDouble() : null,
    lng: m['lng'] != null ? (m['lng'] as num).toDouble() : null,
    locationText: m['location_text'],
    durationSec: m['duration_sec'] as int?,
    category: m['category'],
    skyCondition: m['sky_condition'],
    description: m['description'],
    photoPath: m['photo_path'],
    audioPath: m['audio_path'],
    createdAt: m['created_at'],
  );
}
