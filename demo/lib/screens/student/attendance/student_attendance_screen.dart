import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/attendance_service.dart';
import '../../../utils/date_utils.dart';
import 'package:demo/widgets/cc_breadcrumb_bar.dart';

class StudentAttendanceScreen extends StatelessWidget {
  final String classId;
  final String? className;

  const StudentAttendanceScreen({
    super.key,
    required this.classId,
    this.className,
  });

  String get studentId => FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    final classTitle = className ?? 'Class';
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          CCBreadcrumbBar(
            items: [
              BreadcrumbItem(
                label: 'Classes',
                icon: Icons.school_rounded,
                onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
              ),
              BreadcrumbItem(
                label: classTitle,
                onTap: () => Navigator.pop(context),
              ),
              const BreadcrumbItem(label: 'Attendance'),
            ],
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: FutureBuilder<Map<String, dynamic>>(
                  future: _loadAttendanceDashboard(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CcLoadingAnimation(color: _primary));
                    }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to load attendance. Please try again.',
                  style: const TextStyle(color: _textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final data = snapshot.data!;
          final todayStatus = data['todayStatus'];
          final summary = data['summary'];

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _todayStatusCard(todayStatus),
                const SizedBox(height: 16),
                _weeklySummaryCard(summary),
              ],
            ),
          );
        },
      ),
    ),
  ),
),
],
),
);
}

  Map<String, dynamic> _calculateWeeklySummary(
    List<QueryDocumentSnapshot> docs,
    String studentId,
  ) {
    int presentDays = 0;
    int absentDays = 0;

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;

      final List presentIds = List.from(data['presentStudentIds'] ?? []);
      final List absentIds = List.from(data['absentStudentIds'] ?? []);

      if (presentIds.contains(studentId)) {
        presentDays++;
      } else if (absentIds.contains(studentId)) {
        absentDays++;
      }
    }

    final totalDays = presentDays + absentDays;

    final percentage = totalDays == 0
        ? 0
        : ((presentDays / totalDays) * 100).round();

    return {
      'present': presentDays,
      'absent': absentDays,
      'total': totalDays,
      'percentage': percentage,
    };
  }

  /// 🔍 Load weekly attendance + today status
  Future<Map<String, dynamic>> _loadWeeklyAttendance(
    AttendanceService service,
  ) async {
    final now = DateTime.now();
    final start = startOfWeek(now);
    final end = endOfWeek(now);

    final weeklySnapshot = await service.fetchWeeklyAttendance(
      classId: classId,
      startDate: start,
      endDate: end,
    );

    String todayStatus = 'Not Marked';

    final todayDoc = await service.fetchAttendanceByDate(
      classId: classId,
      date: todayDate(),
    );

    if (todayDoc != null) {
      final presentIds = List<String>.from(todayDoc['presentStudentIds']);
      todayStatus = presentIds.contains(studentId) ? 'Present' : 'Absent';
    }

    final summary = AttendanceCalculator.calculateWeekly(
      studentId: studentId,
      docs: weeklySnapshot.docs,
    );

    return {'todayStatus': todayStatus, 'summary': summary};
  }

  /// 📘 Today status UI
  Widget _todayStatusCard(String status) {
    return Card(
      child: ListTile(
        title: const Text('Today'),
        trailing: Text(
          status,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: status == 'Present'
                ? Colors.green
                : status == 'Absent'
                ? Colors.red
                : Colors.grey,
          ),
        ),
      ),
    );
  }

  /// 📊 Weekly summary UI
  Widget _weeklySummaryCard(Map<String, dynamic> summary) {
    if (summary['totalDays'] == 0) {
      return const Text(
        "No attendance marked for this week yet",
        style: TextStyle(color: Colors.grey),
      );
    }

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "This Week",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text("Total Days: ${summary['totalDays']}"),
            Text("Present: ${summary['presentDays']}"),
            Text("Absent: ${summary['totalDays'] - summary['presentDays']}"),
            const SizedBox(height: 8),
            Text(
              "Attendance: ${summary['percentage']}%",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
