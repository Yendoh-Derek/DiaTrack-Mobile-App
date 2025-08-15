import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'history_controller.dart';
import 'prediction_detail_page.dart';
import '../../widgets/loading_indicator.dart';
import '../home/main_scaffold.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Fetch predictions after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(historyControllerProvider.notifier).fetchPredictions(context);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Prediction'),
        content: const Text('Are you sure you want to delete this prediction?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true) {
      final success = await ref.read(historyControllerProvider.notifier).deletePrediction(context, id);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Prediction deleted.'), backgroundColor: Colors.green),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyControllerProvider);
    final theme = Theme.of(context);
    return MainScaffold(
      selectedIndex: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('Prediction History')),
        floatingActionButton: state.predictions.length > 8
            ? FloatingActionButton(
                onPressed: () => _scrollController.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOut),
                child: const Icon(Icons.arrow_upward),
                tooltip: 'Scroll to top',
              )
            : null,
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: state.isLoading
              ? const LoadingIndicator()
              : state.predictions.isEmpty
                  ? const Center(child: Text('No predictions found.'))
                  : AnimatedList(
                      key: ValueKey(state.predictions.length),
                      controller: _scrollController,
                      initialItemCount: state.predictions.length,
                      itemBuilder: (context, i, animation) {
                        final p = state.predictions[i];
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(animation),
                            child: Card(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              elevation: 4,
                              color: theme.colorScheme.surfaceVariant,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                splashColor: theme.colorScheme.primary.withOpacity(0.1),
                                highlightColor: theme.colorScheme.primary.withOpacity(0.05),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => PredictionDetailPage(predictionId: p.id),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: theme.colorScheme.primary.withOpacity(0.15),
                                        child: Icon(Icons.analytics, color: theme.colorScheme.primary),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Risk Score: ${p.riskScore.toStringAsFixed(1)}%', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 4),
                                            Text('Time: ${p.timestamp}', style: theme.textTheme.bodySmall),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _confirmDelete(context, ref, p.id),
                                        tooltip: 'Delete',
                                      ),
                                      const Icon(Icons.chevron_right, color: Colors.grey),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }
} 