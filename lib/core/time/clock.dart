import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Heure courante ; les tests la remplacent pour mesurer des durees fixes
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
