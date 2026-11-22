import 'dart:math';

/// Unique ids: UTC microseconds plus a random 32-bit suffix, so two ids
/// created in the same microsecond still differ. Shared by the store
/// and the photo cache (the photo cache prefixes its ids with 'ph').
final _idRandom = Random.secure();

String newId({String prefix = ''}) =>
    '$prefix${DateTime.now().toUtc().microsecondsSinceEpoch}-'
    '${_idRandom.nextInt(1 << 32)}';
