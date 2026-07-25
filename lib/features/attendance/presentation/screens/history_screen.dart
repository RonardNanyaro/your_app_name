// lib/features/attendance/presentation/screens/history_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/attendance_card.dart';
import '../../domain/entities/attendance_entity.dart';
import '/../core/theme/app_colors.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '/../features/attendance/presentation/providers/attendance_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _selectedDays = 30;
  final List<int> _daysOptions = [7, 14, 30, 60, 90];
  String _searchQuery = '';
  
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    try {
      final attendanceProvider = context.read<AttendanceProvider>();
      final dashboardProvider = context.read<DashboardProvider>();
      
      await Future.wait([
        attendanceProvider.loadHistory(days: _selectedDays),
        dashboardProvider.loadDashboardData(),
      ]);
    } catch (e) {
      debugPrint('Error loading history data: $e');
    }
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  void _changeDaysRange(int days) {
    setState(() {
      _selectedDays = days;
    });
    context.read<AttendanceProvider>().loadHistory(days: days);
  }

  List<AttendanceEntity> _getFilteredHistory() {
    final history = context.read<AttendanceProvider>().history;
    if (_searchQuery.isEmpty) return history;

    return history.where((record) {
      return record.date.contains(_searchQuery) ||
          record.status.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  String _formatTime(String? time) {
    if (time == null || time.isEmpty || time == '--' || time == 'null') {
      return '--';
    }
    return time;
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = context.watch<AttendanceProvider>();
    final dashboardProvider = context.watch<DashboardProvider>();
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    
    final filteredHistory = _getFilteredHistory();

    final stats = dashboardProvider.stats;
    final presentCount = stats?.presentDays ?? 0;
    final lateCount = stats?.lateDays ?? 0;
    final absentCount = stats?.absentDays ?? 0;
    final earlyCount = stats?.earlyDepartures ?? 0;
    final attendanceRate = stats?.attendancePercentage ?? 0.0;
    final totalDays = stats?.workingDays ?? 0;
    final hasData = totalDays > 0;

    return Container(
      color: AppColors.surface,
      child: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: _refreshData,
        color: AppColors.accent,
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search by date or status',
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  filled: true,
                  fillColor: AppColors.card,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),

            // Filter chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _daysOptions.map((days) {
                    final isSelected = days == _selectedDays;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$days days'),
                        selected: isSelected,
                        onSelected: (_) => _changeDaysRange(days),
                        backgroundColor: AppColors.card,
                        selectedColor: AppColors.accentLight,
                        side: const BorderSide(color: AppColors.border),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          color: isSelected ? AppColors.accentDark : AppColors.textSecondary,
                        ),
                        showCheckmark: false,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Stats summary
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _StatChip(label: 'Present', value: presentCount, color: AppColors.success, bg: AppColors.successBg)),
                      const SizedBox(width: 8),
                      Expanded(child: _StatChip(label: 'Late', value: lateCount, color: AppColors.warning, bg: AppColors.warningBg)),
                      const SizedBox(width: 8),
                      Expanded(child: _StatChip(label: 'Absent', value: absentCount, color: AppColors.danger, bg: AppColors.dangerBg)),
                      const SizedBox(width: 8),
                      Expanded(child: _StatChip(label: 'Early', value: earlyCount, color: AppColors.textSecondary, bg: AppColors.border)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Attendance rate',
                              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                            Text(
                              hasData ? '${attendanceRate.toStringAsFixed(1)}%' : 'No data',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: hasData ? AppColors.textPrimary : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (hasData)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: attendanceRate / 100,
                              minHeight: 6,
                              backgroundColor: AppColors.border,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                            ),
                          )
                        else
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // History list
            Expanded(
              child: attendanceProvider.isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                  : filteredHistory.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'No attendance records found',
                                style: TextStyle(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.only(
                            left: 16,
                            right: 16,
                            bottom: bottomPadding + 16,
                          ),
                          itemCount: filteredHistory.length,
                          itemBuilder: (context, index) {
                            final record = filteredHistory[index];
                            return AttendanceCard(
                              date: record.date,
                              checkIn: _formatTime(record.checkIn),
                              checkOut: _formatTime(record.checkOut),
                              status: record.status,
                              verifiedCount: record.verifiedCount ?? 0,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final Color bg;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value.toString(),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: color.withAlpha(200)),
          ),
        ],
      ),
    );
  }
}