class MarkerModel {
  final int? id;
  final double latitude;
  final double longitude;
  final String title;

  MarkerModel({this.id, required this.latitude, required this.longitude, required this.title});

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'title': title,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory MarkerModel.fromMap(Map<String, dynamic> map) {
    return MarkerModel(
      id: map['id'] as int?,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      title: map['title'] as String,
    );
  }
}
