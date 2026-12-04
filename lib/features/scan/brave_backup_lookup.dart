import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/database/log_repository.dart';
import '../../core/models/product.dart';

/// Brave Web Search as a last-resort barcode backup (added 2026-12-01).
///
/// Open Food Facts is the only label source. When it does not know a
/// barcode, Brave web search is asked for the barcode digits and the
/// first credible result title is taken as a NAME ONLY — never as
/// ingredients or allergen data, which a search snippet cannot be
/// trusted to carry. The result is therefore always a Caution verdict
/// (see the empty label below) and is never cached, so a later Open
/// Food Facts entry for the same barcode is not locked out.
///
/// Brave AI Answers is deliberately NOT used here: a generated answer
/// can hallucinate ingredients or allergens, and in a celiac app a
/// made-up "gluten-free" is worse than no data at all.
///
/// The Brave Search key comes from the build only, via
/// --dart-define=BRAVE_SEARCH_API_KEY=... . It is never stored in the
/// app, never logged, and never sent anywhere except the Brave
/// X-Subscription-Token header. With no key, this lookup is a no-op.
class BraveBackupLookup {
  BraveBackupLookup(this._repository, {http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey =
          apiKey ??
          const String.fromEnvironment(
            'BRAVE_SEARCH_API_KEY',
            defaultValue: '',
          );

  final LogRepository _repository;
  final http.Client _client;
  final String _apiKey;

  static const String _endpoint =
      'https://api.search.brave.com/res/v1/web/search';
  static const Duration timeoutDuration = Duration(seconds: 10);

  /// True when a key was supplied at build time (or injected by a
  /// test). False means every lookup is a silent miss.
  bool get isConfigured => _apiKey.isNotEmpty;

  /// Returns a name-only candidate for [barcode], or null when Brave
  /// has no usable result, has no key, or the call fails. Never
  /// throws: a backup that fails must not turn an Open Food Facts
  /// miss into a failure screen; the caller shows its not-found path.
  /// Never caches: see the class comment.
  Future<CachedProduct?> lookup(String barcode) async {
    if (!isConfigured) return null;
    final uri = Uri.parse(_endpoint).replace(queryParameters: {'q': barcode});
    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'X-Subscription-Token': _apiKey,
            },
          )
          .timeout(timeoutDuration);
    } on TimeoutException {
      await _record(barcode, 'error', null);
      return null;
    } catch (_) {
      await _record(barcode, 'error', null);
      return null;
    }

    final responseBytes = response.bodyBytes.length;
    if (response.statusCode != 200) {
      await _record(barcode, 'error', responseBytes);
      return null;
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      await _record(barcode, 'error', responseBytes);
      return null;
    }
    final product = parseBraveSearch(barcode, decoded);
    await _record(barcode, product != null ? 'ok' : 'not_found', responseBytes);
    return product;
  }

  /// Records one Brave call in the privacy-receipt ledger (v17).
  /// Best-effort by contract: the ledger is a record OF the call,
  /// never a reason for the call itself to fail. The endpoint class
  /// is distinct from 'barcode_lookup' so the privacy page stops
  /// claiming every call was an Open Food Facts lookup once a Brave
  /// call exists; the detail is the barcode, as for Open Food Facts.
  Future<void> _record(String barcode, String outcome, int? bytes) async {
    try {
      await _repository.recordNetworkCall(
        endpointClass: 'brave_backup_lookup',
        detail: barcode,
        outcome: outcome,
        responseBytes: bytes,
      );
    } catch (_) {
      // Deliberately swallowed; see the contract above.
    }
  }
}

/// Parses a Brave Web Search response body. Returns null when no
/// result carries a usable product name. Pure, so it is
/// fixture-testable.
///
/// A result is only a name: the title's first segment is the product
/// name, and the last segment is the brand when it reads like one
/// (short, no digits, not a shop/price word). The label is always
/// empty — no ingredients, no allergen keys, hasAllergenData false —
/// so the verdict engine lands on Caution and the user must check
/// the physical label.
CachedProduct? parseBraveSearch(String barcode, Map<String, dynamic> json) {
  final web = json['web'];
  final results = web is Map<String, dynamic>
      ? web['results']
      : json['results'];
  if (results is! List) return null;
  for (final raw in results) {
    if (raw is! Map<String, dynamic>) continue;
    final title = raw['title'];
    if (title is! String) continue;
    final split = _splitTitle(title);
    if (split == null) continue;
    return CachedProduct(
      barcode: barcode,
      name: split[0],
      brands: split[1],
      label: const LabelData(
        ingredientsText: '',
        allergenKeys: {},
        traceKeys: {},
        hasAllergenData: false,
      ),
      fetchedAt: DateTime.now(),
      isBraveBackup: true,
    );
  }
  return null;
}

/// Words that mark a title's last segment as a shop or price note,
/// not a brand.
const Set<String> _genericWords = {
  'buy',
  'shop',
  'price',
  'prices',
  'cheap',
  'online',
  'sale',
  'store',
};

/// Splits a search-result title into [name, brand]. Returns null
/// when the title carries no usable name (empty, or only the barcode
/// digits themselves).
List<String>? _splitTitle(String title) {
  final parts = title
      .split(RegExp(r'\s[-|–—]\s'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return null;
  final name = parts.first;
  // A title that is only the barcode digits is not a product name.
  if (RegExp(r'^[\d\s-]+$').hasMatch(name)) return null;
  var brands = '';
  if (parts.length > 1) {
    final last = parts.last;
    if (last.length <= 40 &&
        !RegExp(r'\d').hasMatch(last) &&
        !_genericWords.contains(last.toLowerCase())) {
      brands = last;
    }
  }
  return [name, brands];
}
