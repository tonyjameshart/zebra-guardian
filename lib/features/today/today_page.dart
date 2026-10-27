import 'package:flutter/material.dart';

/// Today: the home screen. One calm view: how today looks, the next thing
/// worth doing, and nothing that scolds.
class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Today\n\nYour day at a glance will live here.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
