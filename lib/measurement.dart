import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Type de mesure selon la pose du téléphone.
enum MeasureKind { flat, plumb, level }

extension MeasureKindLabel on MeasureKind {
  String get storageKey => switch (this) {
        MeasureKind.flat => 'flat',
        MeasureKind.plumb => 'plumb',
        MeasureKind.level => 'level',
      };

  static MeasureKind fromKey(String key) => switch (key) {
        'plumb' => MeasureKind.plumb,
        'level' => MeasureKind.level,
        _ => MeasureKind.flat,
      };
}

/// Une mesure enregistrée par l'utilisateur.
class Measurement {
  Measurement({
    required this.id,
    required this.timestamp,
    required this.kind,
    required this.primary,
    this.roll,
    this.pitch,
    this.label = '',
    this.rating = 0,
  });

  /// Identifiant unique (millisecondes de création).
  final String id;

  /// Date/heure de la mesure.
  final DateTime timestamp;

  /// Pose lors de la mesure.
  final MeasureKind kind;

  /// Valeur principale : inclinaison totale (à plat) ou écart (tranche), en °.
  final double primary;

  /// Composantes gauche-droite / avant-arrière (mode à plat uniquement).
  final double? roll;
  final double? pitch;

  /// Étiquette libre donnée par l'utilisateur (ex. « Étagère salon »).
  String label;

  /// Note de 0 à 5 étoiles.
  int rating;

  bool get isLevel => primary.abs() < 0.4;

  Map<String, dynamic> toJson() => {
        'id': id,
        'ts': timestamp.millisecondsSinceEpoch,
        'kind': kind.storageKey,
        'primary': primary,
        'roll': roll,
        'pitch': pitch,
        'label': label,
        'rating': rating,
      };

  factory Measurement.fromJson(Map<String, dynamic> j) => Measurement(
        id: j['id'] as String,
        timestamp: DateTime.fromMillisecondsSinceEpoch(j['ts'] as int),
        kind: MeasureKindLabel.fromKey(j['kind'] as String),
        primary: (j['primary'] as num).toDouble(),
        roll: (j['roll'] as num?)?.toDouble(),
        pitch: (j['pitch'] as num?)?.toDouble(),
        label: (j['label'] as String?) ?? '',
        rating: (j['rating'] as num?)?.toInt() ?? 0,
      );
}

/// Stockage local des mesures via [SharedPreferences] (liste JSON).
class MeasurementStore {
  static const String _key = 'measurements_v1';

  /// Charge les mesures, de la plus récente à la plus ancienne.
  static Future<List<Measurement>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      final items = list
          .map((e) => Measurement.fromJson(e as Map<String, dynamic>))
          .toList();
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return items;
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveAll(List<Measurement> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  /// Ajoute une mesure et renvoie la liste mise à jour.
  static Future<List<Measurement>> add(Measurement m) async {
    final items = await load();
    items.insert(0, m);
    await _saveAll(items);
    return items;
  }

  /// Remplace une mesure existante (même id).
  static Future<void> update(Measurement m) async {
    final items = await load();
    final i = items.indexWhere((e) => e.id == m.id);
    if (i != -1) {
      items[i] = m;
      await _saveAll(items);
    }
  }

  /// Supprime une mesure par id.
  static Future<void> delete(String id) async {
    final items = await load();
    items.removeWhere((e) => e.id == id);
    await _saveAll(items);
  }
}
