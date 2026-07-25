import '../entities/leave_entity.dart';
abstract class LeaveRepository {
  Future<List<LeaveEntity>> getLeaves();
  Future<LeaveBalance> getLeaveBalance();
  Future<Map<String,dynamic>> applyLeave({required String leaveType, required String reason, DateTime? startDate, DateTime? endDate});
  Future<Map<String,dynamic>> cancelLeave(int leaveId);
}
