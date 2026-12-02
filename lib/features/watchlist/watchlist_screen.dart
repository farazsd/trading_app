import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers.dart';
import 'watchlist_detail_screen.dart';

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlists = ref.watch(watchlistsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Watchlists')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: watchlists.isEmpty
          ? const Center(
              child: Text('No watchlists yet.\nTap + to create one.',
                  textAlign: TextAlign.center),
            )
          : ListView.separated(
              itemCount: watchlists.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final w = watchlists[i];
                return ListTile(
                  title: Text(w.name,
                      style:
                          const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${w.symbols.length} stocks'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          WatchlistDetailScreen(watchlistId: w.id),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New watchlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) Navigator.pop(ctx, name);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (result != null) {
      await ref.read(watchlistsProvider.notifier).create(result);
    }
  }
}