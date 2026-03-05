class Metrics {
  final int bpm;
  final int spo2;
  final double anomaly;
  final bool connected;
  final double weight;
  final double movement;
  final double promedio;

  Metrics({
    required this.bpm,
    required this.spo2,
    required this.anomaly,
    required this.connected,
    required this.weight,
    required this.movement,
    required this.promedio,
  });

  factory Metrics.fromJson(Map<String, dynamic> j) => Metrics(
    bpm: (j['puls'] ?? 0).toInt(),
    spo2: (j['oxigenacion'] ?? 0).toInt(),
    anomaly: ((j['anomalia'] ?? 0) as num).toDouble(),
    connected: (j['pulseraConectada'] ?? false) == true,
    weight: ((j['weight'] ?? 0) as num).toDouble(),
    movement: ((j['movement'] ?? 0) as num).toDouble(),
    promedio: ((j['promedio'] ?? 0) as num).toDouble(),
  );
}
