class Transacao {
  final int? id;
  final String descricao;
  final double valor;
  final String tipo;
  final String data;
  final double? latitude;
  final double? longitude;
  final String? estabelecimento;

  Transacao({
    this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.data,
    this.latitude,
    this.longitude,
    this.estabelecimento,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'descricao': descricao,
      'valor': valor,
      'tipo': tipo,
      'data': data,
      'latitude': latitude,
      'longitude': longitude,
      'estabelecimento': estabelecimento,
    };
  }

  factory Transacao.fromMap(Map<String, dynamic> map) {
    return Transacao(
      id: map['id'],
      descricao: map['descricao'],
      valor: map['valor'],
      tipo: map['tipo'],
      data: map['data'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      estabelecimento: map['estabelecimento'],
    );
  }
}
