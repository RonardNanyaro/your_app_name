import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/../core/theme/app_colors.dart';
import '/../features/attendance/presentation/providers/attendance_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AttendanceProvider>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Text(
                'Attendance',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 32),

              // Status circle
              _StatusIcon(isCheckedIn: provider.isCheckedIn),
              const SizedBox(height: 16),
              Text(
                provider.isCheckedIn ? 'Checked in' : 'Not checked in yet',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                provider.isCheckedIn
                    ? 'Today at ${provider.checkInTime ?? "--"}'
                    : 'Walk near an office beacon to check in',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Beacon status row
              _BeaconRow(
                connected: provider.isCheckedIn,
                onTap: () => Navigator.pushNamed(context, '/bluetooth'),
              ),

              const Spacer(),

              if (provider.errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    provider.errorMessage!,
                    style: const TextStyle(fontSize: 13, color: AppColors.danger),
                  ),
                ),
              ],

              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/history'),
                  icon: const Icon(Icons.history, size: 18, color: AppColors.textPrimary),
                  label: const Text(
                    'View history',
                    style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.card,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  final bool isCheckedIn;
  const _StatusIcon({required this.isCheckedIn});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: isCheckedIn ? AppColors.accentLight : AppColors.border.withValues(alpha: 0.4),
        shape: BoxShape.circle,
      ),
      child: Icon(
        isCheckedIn ? Icons.check : Icons.bluetooth_searching,
        size: 40,
        color: isCheckedIn ? AppColors.accent : AppColors.textMuted,
      ),
    );
  }
}

class _BeaconRow extends StatelessWidget {
  final bool connected;
  final VoidCallback onTap;
  const _BeaconRow({required this.connected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(
              connected ? Icons.bluetooth_connected : Icons.bluetooth,
              size: 18,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    connected ? 'Beacon connected' : 'Waiting for beacon',
                    style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                  ),
                  const Text(
                    'Office beacon',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}