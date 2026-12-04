import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/database/log_repository.dart';
import '../../core/models/product.dart';
import 'brave_backup_lookup.dart';

/// Open Food Facts allergen tag (after the "en:" prefix) to Zebra
/// Guardian catalog key. Wheat has no tag of its own in Open Food
/// Facts; it is covered by the gluten tag and by ingredient keywords.
const Map<String, String> _tagToKey = {
  'gluten': 'gluten',
  'milk': 'milk',
  'eggs': 'egg',
  'peanuts': 'peanut',
  'nuts': 'tree_nuts',
  'soybeans': 'soy',
  'fish': 'fish',
  'crustaceans': 'shellfish',
  'molluscs': 'shellfish',
  'sesame-seeds': 'sesame',
};

Set<String> _mapTags(dynamic raw) {
  if (raw is! List) return const {};
  final keys = <String>{};
  for (final tag in raw) {
    if (tag is! String) continue;
    final stripped = tag.contains(':')
        ? tag.substring(tag.indexOf(':') + 1)
        : tag;
    final key = _tagToKey[stripped.toLowerCase()];
    if (key != null) keys.add(key);
  }
  return keys;
}

/// Parses an Open Food Facts v2 product response body. Returns null
/// when the product is not found. Pure, so it is fixture-testable.
CachedProduct? parseOpenFoodFacts(String barcode, Map<String, dynamic> json) {
  if (json['status'] != 1) return null;
  final product = json['product'];
  if (product is! Map<String, dynamic>) return null;

  String pickText(List<String> fields) {
    for (final field in fields) {
      final value = product[field];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return '';
  }

  final hasAllergenData =
      product.containsKey('allergens_tags') || product.containsKey('allergens');

  return CachedProduct(
    barcode: barcode,
    name: pickText(['product_name', 'product_name_en']),
    brands: pickText(['brands']),
    label: LabelData(
      ingredientsText: pickText(['ingredients_text', 'ingredients_text_en']),
      allergenKeys: _mapTags(product['allergens_tags']),
      traceKeys: _mapTags(product['traces_tags']),
      hasAllergenData: hasAllergenData,
    ),
    fetchedAt: DateTime.now(),
  );
}

/// User-initiated barcode lookup: Open Food Facts first, with Brave
/// web search as a name-only backup of last resort (see
/// brave_backup_lookup.dart). Only the barcode digits are sent; no
/// user data, no identifiers. Open Food Facts results are cached
/// into the encrypted local store, so repeat scans work offline and
/// the cache is checked first; Brave results are never cached.
class ProductLookupService {
  ProductLookupService(
    this._repository, {
    http.Client? client,
    String? braveApiKey,
  }) : _client = client ?? http.Client() {
    // The backup shares the caller's client so tests can mock both
    // sources with one MockClient. With no key configured (the
    // normal case until a build passes --dart-define) it is a no-op.
    _brave = BraveBackupLookup(
      _repository,
      client: _client,
      apiKey: braveApiKey,
    );
  }

  final LogRepository _repository;
  final http.Client _client;
  late final BraveBackupLookup _brave;

  static const String _endpoint =
      'https://world.openfoodfacts.org/api/v2/product/';
  static const Duration timeoutDuration = Duration(seconds: 10);

  /// Returns the product (from cache when present), or null when the
  /// barcode is unknown to Open Food Facts and not cached. Throws on
  /// network failure or timeout so the caller can offer the manual path.
  ///
  /// When Open Food Facts misses, Brave web search is tried once as
  /// a name-only backup (never cached); it returns null too when it
  /// has nothing, or when no Brave key is configured. Brave is never
  /// tried first and never runs when Open Food Facts succeeded.
  ///
  /// A barcode Open Food Facts does not know is a normal miss, not an
  /// error: the API answers it with HTTP 404 (and a "status": 0 body),
  /// which maps to null here so the caller shows its not-found path.
  /// UPC-A codes are sometimes stored under their zero-padded EAN-13
  /// spelling, and the reverse, so both spellings are tried.
  Future<CachedProduct?> lookup(String barcode) async {
    final cached = await _repository.cachedProduct(barcode);
    if (cached != null) return cached;

    for (final candidate in _spellings(barcode)) {
      if (candidate != barcode) {
        final altCached = await _repository.cachedProduct(candidate);
        if (altCached != null) return altCached;
      }
      final product = await _fetch(candidate);
      if (product != null) return product;
    }
    // Last resort only: Open Food Facts missed both spellings and
    // the cache has nothing. One Brave query, with the scanned
    // barcode only (not both spellings — a backup should not spend
    // twice), for a name-only guess that is never cached, so a later
    // Open Food Facts entry for this barcode still wins.
    return _brave.lookup(barcode);
  }

  /// Fetches fresh label data for [barcode], bypassing the cache,
  /// and updates the cache with what comes back (v17: the cache is
  /// finished, with age display and refresh). Returns null when the
  /// source does not know the barcode; throws on network failure,
  /// like [lookup]. Every attempt is a real network call and is
  /// recorded in the privacy ledger by [_fetch].
  Future<CachedProduct?> refresh(String barcode) async {
    for (final candidate in _spellings(barcode)) {
      final product = await _fetch(candidate);
      if (product != null) return product;
    }
    return null;
  }

  /// Records one network call in the privacy-receipt ledger (v17).
  /// Best-effort by contract: the ledger is a record OF the call,
  /// never a reason for the call itself to fail.
  Future<void> _record(String barcode, String outcome, int? bytes) async {
    try {
      await _repository.recordNetworkCall(
        endpointClass: 'barcode_lookup',
        detail: barcode,
        outcome: outcome,
        responseBytes: bytes,
      );
    } catch (_) {
      // Deliberately swallowed; see the contract above.
    }
  }

  static List<String> _spellings(String barcode) {
    final digits = barcode.trim();
    if (digits.length == 12) return [digits, '0$digits'];
    if (digits.length == 13 && digits.startsWith('0')) {
      return [digits, digits.substring(1)];
    }
    return [digits];
  }

  Future<CachedProduct?> _fetch(String barcode) async {
    final uri = Uri.parse('$_endpoint$barcode.json');
    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: const {'User-Agent': 'ZebraGuardian/1.0 (barcode lookup)'},
          )
          .timeout(timeoutDuration);
    } on TimeoutException {
      await _record(barcode, 'error', null);
      throw TimeoutException(
        'Lookup timed out after ${timeoutDuration.inSeconds} seconds. Check your connection.',
      );
    } catch (e) {
      await _record(barcode, 'error', null);
      rethrow;
    }

    final responseBytes = response.bodyBytes.length;
    if (response.statusCode == 404) {
      // Unknown barcode. The body carries "status": 0; the miss is
      // the answer, not a failure.
      await _record(barcode, 'not_found', responseBytes);
      return null;
    }
    if (response.statusCode == 429) {
      await _record(barcode, 'error', responseBytes);
      throw StateError('Rate limit exceeded. Please try again in a moment.');
    } else if (response.statusCode >= 500) {
      await _record(barcode, 'error', responseBytes);
      throw StateError(
        'Open Food Facts service is temporarily unavailable (HTTP ${response.statusCode}).',
      );
    } else if (response.statusCode != 200) {
      await _record(barcode, 'error', responseBytes);
      throw StateError('Lookup failed with HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      await _record(barcode, 'error', responseBytes);
      return null;
    }
    final product = parseOpenFoodFacts(barcode, decoded);
    if (product != null) {
      await _repository.cacheProduct(product);
      await _record(barcode, 'ok', responseBytes);
    } else {
      await _record(barcode, 'not_found', responseBytes);
    }
    return product;
  }
}
