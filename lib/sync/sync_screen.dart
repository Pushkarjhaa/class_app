import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'sync_bloc.dart';
import 'sync_event.dart';
import 'sync_state.dart';
import 'sync_repository.dart';

class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SyncBloc(SyncRepository())..add(LoadSyncData()),
      child: Scaffold(
        appBar: AppBar(title: const Text("Sync Manager")),
        body: BlocBuilder<SyncBloc, SyncState>(
          builder: (context, state) {
            if (state is SyncLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is SyncLoaded) {
              return Column(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.012),

                  // SYNC ALL BUTTON
                  Padding(
                    padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.03),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.read<SyncBloc>().add(SyncAll());
                      },
                      icon: const Icon(Icons.cloud_upload),
                      label: const Text("Sync All"),
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      children: [
                        // pending
                        _buildSection(
                          context: context,
                          title: "Pending",
                          color: Colors.orange,
                          icon: Icons.hourglass_empty,
                          items: state.pending,
                          onRetry: null,
                        ),

                        // failed
                        _buildSection(
                          context: context,
                          title: "Failed",
                          color: Colors.red,
                          icon: Icons.error_outline,
                          items: state.failed,
                          onRetry: (id) {
                            context.read<SyncBloc>().add(RetrySync(id));
                          },
                        ),

                        // synced
                        _buildSection(
                          context: context,
                          title: "Synced",
                          color: Colors.green,
                          icon: Icons.check_circle_outline,
                          items: state.synced,
                          onRetry: null,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return const Center(child: Text("Error loading sync data"));
          },
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required Color color,
    required IconData icon,
    required List<Map<String, dynamic>> items,
    required Function(String id)? onRetry,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${items.length}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          ...items.map((data) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    data["title"],
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  trailing: onRetry != null
                      ? ElevatedButton(
                          onPressed: () => onRetry(data["id"]),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: color,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                          child: const Text("Retry"),
                        )
                      : Icon(
                          Icons.check_circle,
                          color: color,
                        ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
