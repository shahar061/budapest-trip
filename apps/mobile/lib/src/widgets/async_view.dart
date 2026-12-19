import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Loading, error with retry, or the data.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.onRetry, required this.builder});

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) => builder(value),
      AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 48, color: Sunset.muted),
                const SizedBox(height: 12),
                Text('לא הצלחנו לטעון', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('$error', textAlign: TextAlign.center, style: const TextStyle(color: Sunset.muted)),
                const SizedBox(height: 16),
                FilledButton(onPressed: onRetry, child: const Text('לנסות שוב')),
              ],
            ),
          ),
        ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
