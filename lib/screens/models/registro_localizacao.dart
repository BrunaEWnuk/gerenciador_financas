class RegistroLocalizacao {
  final int? id;
  final double latitude;
  final double longitude;
  final String data;

  RegistroLocalizacao({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.data,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'data': data,
    };
  }

  factory RegistroLocalizacao.fromMap(Map<String, dynamic> map) {
    return RegistroLocalizacao(
      id: map['id'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      data: map['data'],
    );
  }
}
