// lib/features/leave/presentation/screens/leave_details_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/leave_provider.dart';
import '../../domain/entities/leave_entity.dart';

class LeaveDetailsScreen extends StatefulWidget {
  final LeaveEntity leave;

  const LeaveDetailsScreen({super.key, required this.leave});

  @override
  State<LeaveDetailsScreen> createState() => _LeaveDetailsScreenState();
}

class _LeaveDetailsScreenState extends State<LeaveDetailsScreen>
    with SingleTickerProviderStateMixin {
  bool _isCancelling = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leave = widget.leave;
    final statusColor = leave.getStatusColor();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Leave Details'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        actions: [
          if (leave.status == LeaveStatus.pending && !_isCancelling)
            TextButton(
              onPressed: () => _confirmCancel(context),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Cancel'),
            ),
        ],
      ),
      body: _isCancelling
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  FadeTransition(
                    opacity: _animationController,
                    child: _buildStatusCard(leave, statusColor),
                  ),
                  const SizedBox(height: 20),
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(_animationController),
                    child: _buildDetailsCard(leave),
                  ),
                  const SizedBox(height: 20),
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(_animationController),
                    child: _buildTimeline(leave),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusCard(LeaveEntity leave, Color statusColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            statusColor.withAlpha(38),
            statusColor.withAlpha(13),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: statusColor.withAlpha(51),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(38),
              shape: BoxShape.circle,
            ),
            child: Text(
              _getStatusLabel(leave.status),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            leave.getStatusDisplayName(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          if (leave.status == LeaveStatus.pending) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.amber.withAlpha(26),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Awaiting Approval',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.amber[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (leave.status == LeaveStatus.approved) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withAlpha(26),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Approved',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.green[700],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailsCard(LeaveEntity leave) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: leave.getTypeColor().withAlpha(26),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    leave.getTypeDisplayName().substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: leave.getTypeColor(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    leave.getTypeDisplayName(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildDetailRow(
              'Reason',
              leave.reason,
              Colors.grey.shade700,
            ),
            const Divider(height: 24),
            _buildDetailRow(
              'Requested On',
              DateFormat('dd MMM yyyy • HH:mm').format(leave.requestedAt),
              Colors.grey.shade700,
            ),
            if (leave.startDate != null) ...[
              const Divider(height: 24),
              _buildDetailRow(
                'Start Date',
                DateFormat('dd MMM yyyy').format(leave.startDate!),
                Colors.grey.shade700,
              ),
            ],
            if (leave.endDate != null) ...[
              const Divider(height: 24),
              _buildDetailRow(
                'End Date',
                DateFormat('dd MMM yyyy').format(leave.endDate!),
                Colors.grey.shade700,
              ),
            ],
            if (leave.daysCount != null) ...[
              const Divider(height: 24),
              _buildDetailRow(
                'Total Days',
                '${leave.daysCount} day${leave.daysCount! > 1 ? 's' : ''}',
                const Color(0xFF2563EB),
              ),
            ],
            if (leave.approvedAt != null) ...[
              const Divider(height: 24),
              _buildDetailRow(
                'Approved On',
                DateFormat('dd MMM yyyy • HH:mm').format(leave.approvedAt!),
                const Color(0xFF22C55E),
              ),
            ],
            if (leave.approvedBy != null && leave.approvedBy!.isNotEmpty) ...[
              const Divider(height: 24),
              _buildDetailRow(
                'Approved By',
                leave.approvedBy!,
                const Color(0xFF22C55E),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(LeaveEntity leave) {
    final items = <Map<String, dynamic>>[
      {
        'label': 'Requested',
        'date': leave.requestedAt,
        'color': const Color(0xFF2563EB),
      },
    ];

    if (leave.approvedAt != null) {
      items.add({
        'label': 'Approved',
        'date': leave.approvedAt!,
        'color': const Color(0xFF22C55E),
      });
    }

    if (leave.status == LeaveStatus.rejected) {
      items.add({
        'label': 'Rejected',
        'date': leave.approvedAt ?? DateTime.now(),
        'color': const Color(0xFFEF4444),
      });
    }

    if (leave.status == LeaveStatus.cancelled) {
      items.add({
        'label': 'Cancelled',
        'date': DateTime.now(),
        'color': Colors.grey,
      });
    }

    final timelineChildren = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final isLast = i == items.length - 1;

      timelineChildren.add(
        Row(
          children: [
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: item['color'].withAlpha(26),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    (i + 1).toString(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: item['color'],
                    ),
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: Colors.grey[300],
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['label'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    DateFormat('dd MMM yyyy • HH:mm').format(item['date']),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                  if (!isLast) const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Timeline',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            ...timelineChildren,
          ],
        ),
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cancel Leave Request',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Are you sure you want to cancel this leave request?',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(13),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withAlpha(26)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.leave.getTypeColor().withAlpha(26),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          widget.leave.getTypeDisplayName().substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: widget.leave.getTypeColor(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.leave.getTypeDisplayName(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.leave.reason,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withAlpha(13),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This action cannot be undone',
                      style: TextStyle(
                        color: Colors.amber[700],
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Keep Request'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final capturedContext = context;
                      Navigator.pop(capturedContext);
                      
                      if (mounted) {
                        setState(() => _isCancelling = true);
                      }

                      try {
                        final provider = capturedContext.read<LeaveProvider>();
                        final result = await provider.cancelLeave(widget.leave.id);

                        if (!mounted) return;
                        setState(() => _isCancelling = false);

                        if (result['success'] == true) {
                          ScaffoldMessenger.of(capturedContext).showSnackBar(
                            const SnackBar(
                              content: Text('Leave cancelled successfully'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Navigator.pop(capturedContext, true);
                        } else {
                          final errorMsg = result['error'] ?? 'Failed to cancel';
                          ScaffoldMessenger.of(capturedContext).showSnackBar(
                            SnackBar(
                              content: Text(errorMsg),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } catch (e) {
                        if (!mounted) return;
                        setState(() => _isCancelling = false);
                        ScaffoldMessenger.of(capturedContext).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancel Request'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(LeaveStatus status) {
    switch (status) {
      case LeaveStatus.pending:
        return '⏳';
      case LeaveStatus.approved:
        return '✓';
      case LeaveStatus.rejected:
        return '✗';
      case LeaveStatus.cancelled:
        return '✕';
    }
  }
}