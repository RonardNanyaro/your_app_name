import 'package:flutter/material.dart';
import '../../app/di/injector.dart';
import '../../core/services/offline_sync_service.dart';

class OfflineIndicator extends StatefulWidget {
  const OfflineIndicator({super.key});

  @override
  State<OfflineIndicator> createState() => _OfflineIndicatorState();
}

class _OfflineIndicatorState extends State<OfflineIndicator> {
  bool _hasPendingSync = false;

  @override
  void initState() {
    super.initState();
    _checkPendingSync();
  }

  Future<void> _checkPendingSync() async {
    final offlineSync = getIt<OfflineSyncService>();
    final hasPending = await offlineSync.hasPendingSync();
    if (mounted) {
      setState(() {
        _hasPendingSync = hasPending;
      });
    }
  }

  Future<void> _syncNow() async {
    final offlineSync = getIt<OfflineSyncService>();
    await offlineSync.forceSync();
    await _checkPendingSync();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sync completed successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasPendingSync) return const SizedBox.shrink();
    
    return Container(
      color: Colors.orange,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.sync, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'You have offline data. Please connect to internet and sync.',
              style: TextStyle(color: Colors.white, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: _syncNow,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Sync Now', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
