// lib/features/dashboard/presentation/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dashboard_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../app/di/injector.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../verification/selfie/screens/selfie_screen.dart';
import '../../../verification/fingerprint/screens/fingerprint_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late DashboardProvider _dashboardProvider;
  late AttendanceProvider _attendanceProvider;

  @override
  void initState() {
    super.initState();
    _dashboardProvider = getIt<DashboardProvider>();
    _attendanceProvider = getIt<AttendanceProvider>();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    await _refreshAll(_dashboardProvider, _attendanceProvider);
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _dashboardProvider),
        ChangeNotifierProvider.value(value: _attendanceProvider),
      ],
      child: Consumer2<DashboardProvider, AttendanceProvider>(
        builder: (context, dashboardProvider, attendanceProvider, _) {
          final stats = dashboardProvider.stats;
          final error = dashboardProvider.error;

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.blue.shade50,
                  Colors.white,
                ],
              ),
            ),
            child: RefreshIndicator(
              onRefresh: () => _refreshAll(dashboardProvider, attendanceProvider),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(bottom: bottomPadding + 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 20),

                    if (error != null) _buildErrorWidget(error, dashboardProvider),

                    if (dashboardProvider.isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        ),
                      ),

                    if (!dashboardProvider.isLoading && stats != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCheckOutCard(
                              context,
                              attendanceProvider,
                            ),
                            const SizedBox(height: 16),

                            _buildTodayStatus(stats, attendanceProvider),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    'Attendance Rate',
                                    '${stats.attendancePercentage.toStringAsFixed(1)}%',
                                    _getAttendanceColor(stats.attendancePercentage),
                                    _getAttendanceSubtitle(stats),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildStatCard(
                                    'Present Days',
                                    stats.presentDays.toString(),
                                    Colors.green,
                                    'out of ${stats.workingDays} days',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    'Working Days',
                                    stats.workingDays.toString(),
                                    Colors.orange,
                                    _getWorkingDaysSubtitle(stats),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildStatCard(
                                    'Absent Days',
                                    stats.absentDays.toString(),
                                    Colors.red,
                                    _getAbsentSubtitle(stats),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _buildRecentActivity(stats),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade700,
            Colors.blue.shade400,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getUserName(context),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(50),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _getUserInitial(context),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _getFormattedDate(),
            style: TextStyle(
              color: Colors.white.withAlpha(200),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckOutCard(
    BuildContext context,
    AttendanceProvider attendanceProvider,
  ) {
    final isCheckedIn = attendanceProvider.isCheckedIn;
    final isCheckedOut = attendanceProvider.isCheckedOut;
    final isCheckingOut = attendanceProvider.isCheckingOut;
    final checkInTime = attendanceProvider.checkInTime;
    final checkOutTime = attendanceProvider.checkOutTime;
    final pendingVerifications = attendanceProvider.pendingVerifications;
    final missedVerifications = attendanceProvider.missedVerifications;
    final hasVerificationIssues = pendingVerifications > 0 || missedVerifications > 0;

    final bool isActive = isCheckedIn && !isCheckedOut;
    final bool isLoading = isCheckingOut;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isActive ? Colors.green.shade200 : Colors.grey.shade200,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    isActive ? 'Checked In' : 'Not Checked In',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isActive ? Colors.green.shade700 : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? Colors.green.shade100 : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    fontSize: 12,
                    color: isActive ? Colors.green.shade700 : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (isActive && checkInTime != null)
            Text(
              'Checked in at: $checkInTime',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),

          if (isCheckedOut && checkOutTime != null)
            Text(
              'Checked out at: $checkOutTime',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),

          if (isActive && hasVerificationIssues)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Verification Issue',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _getVerificationMessage(pendingVerifications, missedVerifications),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade600,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          if (isActive)
            Column(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.shade700.withAlpha(80),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Container(
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.red.shade700,
                              Colors.red.shade500,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.shade300.withAlpha(60),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 80,
                        child: ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () => _handleCheckOutWithBiometrics(context, attendanceProvider),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shadowColor: Colors.transparent,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: Colors.white.withAlpha(100),
                                width: 2,
                              ),
                            ),
                            minimumSize: const Size(double.infinity, 80),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isLoading)
                                const SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color: Colors.white,
                                  ),
                                )
                              else
                                const Text(
                                  'CHECK OUT',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 1,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (hasVerificationIssues)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Text(
                      'You have pending verifications. Checkout will still work.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (!hasVerificationIssues)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: const Text(
                      'All verifications completed. Ready to checkout!',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),

          if (!isCheckedIn)
            SizedBox(
              width: double.infinity,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        'Not Checked In',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Check in first using your mobile app',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          if (isCheckedOut)
            SizedBox(
              width: double.infinity,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        'Checked Out',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (checkOutTime != null)
                        Text(
                          'Checked out at: $checkOutTime',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.green.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleCheckOutWithBiometrics(
    BuildContext context,
    AttendanceProvider provider,
  ) async {
    final shouldProceed = await _showCheckoutConfirmation(
      context,
      provider.pendingVerifications,
      provider.missedVerifications,
    );

    if (!shouldProceed) return;

    try {
      final facePhoto = await _captureFacePhoto(context);
      if (facePhoto == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Face capture cancelled'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      final fingerprintData = await _captureFingerprint(context);
      if (fingerprintData == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fingerprint scan cancelled'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      final result = await provider.checkout(
        facePhotoBase64: facePhoto,
        fingerprintData: fingerprintData,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final hasIssues = provider.pendingVerifications > 0 || provider.missedVerifications > 0;
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(result['message'] ?? 'Checked out successfully'),
                  if (hasIssues)
                    const Text(
                      'Verification issues logged for HR review',
                      style: TextStyle(fontSize: 12),
                    ),
                ],
              ),
              backgroundColor: hasIssues ? Colors.orange : Colors.green,
              duration: const Duration(seconds: 4),
            ),
          );
        }
        await _refreshAll(_dashboardProvider, _attendanceProvider);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['error'] ?? 'Checkout failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<String?> _captureFacePhoto(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SelfieScreen(purpose: 'check_out'),
      ),
    );
    
    if (result is Map) {
      return result['image'] as String?;
    }
    return result as String?;
  }

  Future<String?> _captureFingerprint(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FingerprintScreen(purpose: 'check_out'),
      ),
    );
    return result as String?;
  }

  Future<bool> _showCheckoutConfirmation(BuildContext context, int pending, int missed) async {
    final hasIssues = pending > 0 || missed > 0;
    
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(hasIssues ? 'Checkout with Issues' : 'Confirm Checkout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to check out?'),
            if (hasIssues) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Verification Issues Detected',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (pending > 0)
                      Text('• $pending pending verification(s)'),
                    if (missed > 0)
                      Text('• $missed missed verification(s)'),
                    const SizedBox(height: 8),
                    Text(
                      'You can still checkout. HR will be notified.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: hasIssues ? Colors.orange : Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(hasIssues ? 'Checkout Anyway' : 'Confirm Checkout'),
          ),
        ],
      ),
    ) ?? false;
  }

  Widget _buildTodayStatus(dynamic stats, AttendanceProvider attendanceProvider) {
    final todayIsWorking = stats.todayIsWorking ?? true;
    final isCheckedIn = attendanceProvider.isCheckedIn;
    final isCheckedOut = attendanceProvider.isCheckedOut;

    String statusMessage;
    Color statusColor;

    if (!todayIsWorking) {
      statusMessage = 'Today is not a working day';
      statusColor = Colors.grey;
    } else if (isCheckedOut) {
      statusMessage = 'Checked out for today';
      statusColor = Colors.green;
    } else if (isCheckedIn) {
      statusMessage = 'You are checked in - Ready to checkout';
      statusColor = Colors.blue;
    } else {
      statusMessage = 'Not checked in today';
      statusColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withAlpha(75)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              statusMessage,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshAll(
    DashboardProvider dashboardProvider,
    AttendanceProvider attendanceProvider,
  ) async {
    try {
      await Future.wait<void>([
        dashboardProvider.loadDashboardData(),
        attendanceProvider.loadTodayStatus(),
        attendanceProvider.getVerificationStatus(),
        attendanceProvider.loadHistory(days: 30, forceReload: true),
      ]);
      debugPrint('✅ Dashboard refreshed successfully');
    } catch (e) {
      debugPrint('❌ Error refreshing dashboard: $e');
    }
  }

  String _getVerificationMessage(int pending, int missed) {
    if (pending > 0 && missed > 0) {
      return '$pending pending and $missed missed verifications';
    } else if (pending > 0) {
      return '$pending pending verifications';
    } else if (missed > 0) {
      return '$missed missed verifications';
    }
    return '';
  }

  Widget _buildErrorWidget(String error, DashboardProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                error,
                style: TextStyle(color: Colors.red.shade700),
              ),
            ),
            TextButton(
              onPressed: () => provider.refresh(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentActivity(dynamic stats) {
    final activities = stats.recentActivities ?? [];

    final presentDays = stats.presentDays ?? 0;
    final lateDays = stats.lateDays ?? 0;
    final absentDays = stats.absentDays ?? 0;
    final earlyDepartures = stats.earlyDepartures ?? 0;
    final totalDays = stats.workingDays ?? 0;

    List<Map<String, dynamic>> attendanceActivities = [];

    if (presentDays > 0) {
      attendanceActivities.add({
        'title': 'Check In',
        'time': '$presentDays day${presentDays > 1 ? 's' : ''} present',
        'status': 'Present',
        'color': Colors.green,
        'type': 'present',
      });
    }

    if (lateDays > 0) {
      attendanceActivities.add({
        'title': 'Late Check In',
        'time': '$lateDays day${lateDays > 1 ? 's' : ''} late',
        'status': 'Late',
        'color': Colors.orange,
        'type': 'late',
      });
    }

    if (earlyDepartures > 0) {
      attendanceActivities.add({
        'title': 'Early Departure',
        'time': '$earlyDepartures day${earlyDepartures > 1 ? 's' : ''} early',
        'status': 'Early',
        'color': Colors.purple,
        'type': 'early',
      });
    }

    if (absentDays > 0) {
      attendanceActivities.add({
        'title': 'Absent',
        'time': '$absentDays day${absentDays > 1 ? 's' : ''} absent',
        'status': 'Absent',
        'color': Colors.red,
        'type': 'absent',
      });
    }

    final recentActivities = activities.map((activity) {
      return {
        'title': activity['title'] ?? 'Unknown',
        'time': activity['time'] ?? 'Just now',
        'status': activity['status'] ?? 'Completed',
        'color': _getActivityColor(activity['status']),
        'type': activity['type'] ?? 'activity',
      };
    }).toList();

    final allActivities = [
      ...attendanceActivities,
      ...recentActivities.where((a) => !attendanceActivities.any((b) => b['type'] == a['type'])),
    ];

    if (allActivities.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No recent activity',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final totalAttended = presentDays + lateDays;
    final attendanceSummary = totalDays > 0 
        ? '$totalAttended / $totalDays days attended'
        : 'No data available';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                attendanceSummary,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...allActivities.take(5).map((activity) => _buildActivityItem(
            activity['title'] ?? 'Unknown',
            activity['time'] ?? 'Just now',
            activity['status'] ?? 'Completed',
            activity['color'] as Color,
          )),
          if (allActivities.length > 5)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: Text(
                  'And ${allActivities.length - 5} more...',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getActivityColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'present':
        return Colors.green;
      case 'late':
        return Colors.orange;
      case 'early':
        return Colors.purple;
      case 'absent':
        return Colors.red;
      case 'success':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  Widget _buildActivityItem(String title, String time, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getAttendanceColor(double percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 80) return Colors.blue;
    if (percentage >= 70) return Colors.orange;
    return Colors.red;
  }

  String _getAttendanceSubtitle(dynamic stats) {
    final rate = stats.attendancePercentage;
    if (rate >= 90) return 'Excellent attendance!';
    if (rate >= 80) return 'Good attendance';
    if (rate >= 70) return 'Needs improvement';
    return 'Please check your attendance';
  }

  String _getWorkingDaysSubtitle(dynamic stats) {
    final days = stats.workingDays;
    if (days <= 15) return 'Part-time schedule';
    if (days <= 22) return 'Full-time schedule';
    return 'Extended schedule';
  }

  String _getAbsentSubtitle(dynamic stats) {
    final absent = stats.absentDays;
    if (absent == 0) return 'Perfect attendance!';
    if (absent <= 2) return 'Good attendance';
    if (absent <= 5) return 'Needs improvement';
    return 'High absenteeism';
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getUserName(BuildContext context) {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null && user.name.isNotEmpty) {
      return user.name.split(' ').first;
    }
    return 'Employee';
  }

  String _getUserInitial(BuildContext context) {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null && user.name.isNotEmpty) {
      return user.name.substring(0, 1).toUpperCase();
    }
    return 'E';
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }
}