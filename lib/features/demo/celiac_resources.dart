import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme.dart';
import 'demo_config.dart';

/// One entry in the celiac resources directory (spec section 7):
/// extracted from Gluten-Free From Day One, Appendix B and the
/// book's resource sections. Bundled only in the demo flavors; the
/// directory works fully offline. The manuscript marks these
/// "verified current as of late 2026"; that wording travels with
/// the data.
class CeliacResource {
  const CeliacResource({
    required this.name,
    required this.category,
    required this.description,
    this.url,
  });

  final String name;
  final String category;
  final String description;
  final String? url;

  factory CeliacResource.fromJson(Map<String, dynamic> json) =>
      CeliacResource(
        name: json['name'] as String,
        category: (json['category'] as String?) ?? 'other',
        description: (json['description'] as String?) ?? '',
        url: json['url'] as String?,
      );
}

const Map<String, String> _categoryLabels = {
  'app': 'Apps',
  'website-organization': 'Websites and organizations',
  'pantry-staple-brand': 'Pantry staples',
  'kitchen-tool': 'Kitchen tools',
  'dining-out': 'Dining out',
  'travel': 'Travel',
};

Future<List<CeliacResource>> loadCeliacResources({AssetBundle? bundle}) async {
  final text = await (bundle ?? rootBundle).loadString(
    DemoConfig.resourcesAsset,
  );
  final rows = (jsonDecode(text) as List).cast<Map<String, dynamic>>();
  return [for (final row in rows) CeliacResource.fromJson(row)];
}

/// A read-only directory page listing the seeded celiac resources,
/// grouped by category. Linked from the Care page in demo builds.
class CeliacResourcesPage extends StatelessWidget {
  const CeliacResourcesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Celiac resources')),
      body: FutureBuilder<List<CeliacResource>>(
        future: loadCeliacResources(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final resources = snapshot.data ?? const <CeliacResource>[];
          if (resources.isEmpty) {
            return const Center(
              child: Text('No resources are bundled in this build.'),
            );
          }
          final grouped = <String, List<CeliacResource>>{};
          for (final resource in resources) {
            grouped
                .putIfAbsent(resource.category, () => [])
                .add(resource);
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const Text(
                'From Gluten-Free From Day One, Appendix B. '
                'Verified current as of late 2026.',
              ),
              const SizedBox(height: AppSpacing.md),
              for (final entry in grouped.entries) ...[
                Text(
                  _categoryLabels[entry.key] ?? entry.key,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final resource in entry.value)
                  Card(
                    child: ListTile(
                      title: Text(resource.name),
                      subtitle: Text(
                        resource.url == null
                            ? resource.description
                            : '${resource.description}\n${resource.url}',
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          );
        },
      ),
    );
  }
}
