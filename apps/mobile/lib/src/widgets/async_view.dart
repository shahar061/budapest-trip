import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/errors.dart';
import '../l10n.dart';
import '../theme.dart';

/// Loading, error with retry, or the data.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.onRetry, required this.builder});

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    // Keeps showing the data while a refresh runs, instead of a spinner.
    return value.when(
      data: builder,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 48, color: Sunset.muted),
              const SizedBox(height: 12),
              Text(context.l10n.loadFailed, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                errorText(error, context.l10n),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Sunset.muted),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: Text(context.l10n.tryAgain)),
            ],
          ),
        ),
      ),
    );
  }
}
