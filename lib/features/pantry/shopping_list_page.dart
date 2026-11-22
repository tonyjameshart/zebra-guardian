/// Shopping list derived from live pantry stock.
/// Items appear when their quantity drops to or below the low-stock threshold
/// and disappear automatically upon restocking. Never a hand-maintained copy.
library;

import 'package:flutter/material.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'pantry.dart';

class ShoppingListPage extends StatelessWidget {
  const ShoppingListPage({super.key, required this.repository});
  final LogRepository repository;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.shoppingListTitle),
      ),
      body: StreamBuilder<List<PantryItem>>(
        stream: repository.watchPantryItems(),
        builder: (context, snapshot) {
          final items = lowStockItems(snapshot.data ?? const <PantryItem>[]);

          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              pageBottomInset(context, AppSpacing.lg),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(strings.shoppingListBody),
              ),
              if (items.isEmpty)
                Center(child: Text(strings.shoppingListEmpty))
              else
                ...items.map((item) {
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                    child: ListTile(
                      title: Text(item.name),
                      subtitle: Text(strings.leftCount(item.quantityLabel)),
                      trailing: FilledButton(
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          await repository.restockPantryItem(item.id);
                          final msg = strings.boughtSnack(item.name);
                          messenger.showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                          if (context.mounted) {
                            announceForScreenReader(context, msg);
                          }
                        },
                        child: Text(strings.boughtAction),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}