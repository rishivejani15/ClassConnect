import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:demo/widgets/ui/cc_decorated_background.dart';
import '../../../../widgets/cc_breadcrumb_bar.dart';
import 'pair_submissions_screen.dart';

class PblDetailScreen extends StatefulWidget {
  final String classId;
  final String pblId;
  final String title;
  final Map<String, dynamic> pblData;
  final String? className;

  const PblDetailScreen({
    super.key,
    required this.classId,
    required this.pblId,
    required this.title,
    required this.pblData,
    this.className,
  });

  @override
  State<PblDetailScreen> createState() => _PblDetailScreenState();
}

class _PblDetailScreenState extends State<PblDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    if (isDesktop) {
      return _buildDesktopLayout();
    }

    return _buildMobileLayout();
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FF),
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF4F8FF),
        foregroundColor: const Color(0xFF0D1B3D),
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('classes')
            .doc(widget.classId)
            .collection('PBL')
            .doc(widget.pblId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pblData = snapshot.data!.data() as Map<String, dynamic>? ?? {};
          final Timestamp? deadlineTimestamp =
              pblData['deadline'] as Timestamp?;
          final DateTime? deadline = deadlineTimestamp?.toDate();

          // Calculate Stats
          final assignments = pblData['studentAssignments'] as List? ?? [];
          int totalStudents = 0;
          int submittedStudents = 0;

          for (var assignment in assignments) {
            final students = assignment['students'] as List? ?? [];
            for (var student in students) {
              totalStudents++;
              if (student['submission'] != null &&
                  student['submission']['fileUrl'] != null) {
                submittedStudents++;
              }
            }
          }

          int remainingStudents = totalStudents - submittedStudents;
          double submittedPercentage = totalStudents == 0
              ? 0
              : (submittedStudents / totalStudents) * 100;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Problem Statement
                // Problem Statement
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF0F4FF)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PROBLEM STATEMENT',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: const Color(0xFF5C6B8C),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        pblData['problemStatement'] ?? 'No problem statement',
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: const Color(0xFF0D1B3D),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Assign Students Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAssignStudentsDialog(),
                    icon: const Icon(Icons.group_add, color: Colors.black),
                    label: const Text(
                      'Assign Students to Pairs',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: const Color(0xFF2E6BFF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // View Assignments Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showAssignments(pblData),
                    icon: const Icon(
                      Icons.visibility,
                      color: const Color(0xFF2E6BFF),
                    ),
                    label: const Text(
                      'View Student Assignments',
                      style: TextStyle(color: const Color(0xFF2E6BFF)),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: const Color(0xFF2E6BFF)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Set Deadline Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDeadline(pblData),
                    icon: const Icon(
                      Icons.calendar_today,
                      color: const Color(0xFF5C6B8C),
                    ),
                    label: Text(
                      deadline == null
                          ? 'Set Project Deadline'
                          : 'Edit Deadline (Due: ${DateFormat('MMM d').format(deadline)})',
                      style: const TextStyle(color: const Color(0xFF5C6B8C)),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: const Color(0x1A2E6BFF)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Submission Stats Chart
                if (totalStudents > 0) ...[
                  const SizedBox(height: 32),
                  const Text(
                    'SUBMISSION OVERVIEW',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF5C6B8C),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 0,
                              centerSpaceRadius: 40,
                              sections: [
                                PieChartSectionData(
                                  color: Colors.green,
                                  value: submittedStudents.toDouble(),
                                  title:
                                      '${submittedPercentage.toStringAsFixed(0)}%',
                                  radius: 50,
                                  titleStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF0D1B3D),
                                  ),
                                ),
                                PieChartSectionData(
                                  color: Colors.redAccent,
                                  value: remainingStudents.toDouble(),
                                  title: '',
                                  radius: 40,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLegendItem(
                              color: Colors.green,
                              text: 'Submitted ($submittedStudents)',
                            ),
                            const SizedBox(height: 8),
                            _buildLegendItem(
                              color: Colors.redAccent,
                              text: 'Remaining ($remainingStudents)',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Total Students: $totalStudents',
                              style: const TextStyle(
                                color: const Color(0xFF5C6B8C),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAssignStudentsDialog() {
    final pairCountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Create Student Pairs',
          style: TextStyle(color: const Color(0xFF0D1B3D)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'How many students in each pair?',
              style: TextStyle(color: const Color(0xFF5C6B8C)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: pairCountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: const Color(0xFF0D1B3D)),
              decoration: InputDecoration(
                labelText: 'Students per pair',
                labelStyle: const TextStyle(color: const Color(0xFF5C6B8C)),
                hintText: 'e.g., 2 or 3',
                hintStyle: const TextStyle(color: Color(0xFF5C6B8C)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: const Color(0x1A2E6BFF)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: const Color(0xFF2E6BFF)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: const Color(0xFF5C6B8C)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final studentsPerPair =
                  int.tryParse(pairCountController.text) ?? 2;
              Navigator.pop(context);
              _assignStudents(studentsPerPair);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E6BFF)),
            child: const Text(
              'Assign',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _assignStudents(int studentsPerPair) async {
    try {
      // Fetch students enrolled in this class
      final classStudentsSnapshot = await FirebaseFirestore.instance
          .collection('class_students')
          .where('classId', isEqualTo: widget.classId)
          .get();

      if (classStudentsSnapshot.docs.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No students enrolled in this class')),
          );
        }
        return;
      }

      final studentIds = classStudentsSnapshot.docs
          .map((doc) => doc['studentId'] as String)
          .toList();

      // Fetch student details
      final students = <Map<String, dynamic>>[];

      // Firestore 'whereIn' is limited to 10 items, so we might need to batch or fetch individually
      // safely fetching individually since class size is reasonable for this demo,
      // or using whereIn in chunks if performance is critical.
      // For simplicity and robustness here, fetching individually or getting all students
      // and filtering is options.
      // Better approach: fetch all students who are in the list.

      // actually, let's just fetch individual docs to be safe and accurate
      for (final uid in studentIds) {
        final studentDoc = await FirebaseFirestore.instance
            .collection('students')
            .doc(uid)
            .get();
        if (studentDoc.exists) {
          students.add({
            'uid': uid,
            'name': studentDoc['name'] ?? 'Unknown',
            'email': studentDoc['email'] ?? 'Unknown',
          });
        }
      }

      if (students.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('No students found')));
        }
        return;
      }

      // Shuffle students randomly
      students.shuffle(Random());

      // Create pairs
      final pairs = <List<Map<String, dynamic>>>[];
      for (int i = 0; i < students.length; i += studentsPerPair) {
        final pair = students.sublist(
          i,
          (i + studentsPerPair > students.length)
              ? students.length
              : i + studentsPerPair,
        );
        pairs.add(pair);
      }

      // Save assignments to Firestore
      await FirebaseFirestore.instance
          .collection('classes')
          .doc(widget.classId)
          .collection('PBL')
          .doc(widget.pblId)
          .update({
            'studentAssignments': pairs
                .asMap()
                .entries
                .map(
                  (entry) => {
                    'pairNumber': entry.key + 1,
                    'students': entry.value,
                  },
                )
                .toList(),
            'assignedAt': FieldValue.serverTimestamp(),
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Created ${pairs.length} pair${pairs.length > 1 ? 's' : ''} successfully!',
            ),
          ),
        );
        final assignmentsList = pairs
            .asMap()
            .entries
            .map(
              (entry) => {'pairNumber': entry.key + 1, 'students': entry.value},
            )
            .toList();

        _showAssignments({'studentAssignments': assignmentsList});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  Widget _buildLegendItem({required Color color, required String text}) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0D1B3D),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDeadline(Map<String, dynamic> pblData) async {
    final Timestamp? currentTimestamp = pblData['deadline'] as Timestamp?;
    final DateTime initialDate =
        currentTimestamp?.toDate() ??
        DateTime.now().add(const Duration(days: 7));

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate == null) return;

    if (!mounted) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );

    if (pickedTime == null) return;

    final DateTime finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    try {
      await FirebaseFirestore.instance
          .collection('classes')
          .doc(widget.classId)
          .collection('PBL')
          .doc(widget.pblId)
          .update({'deadline': Timestamp.fromDate(finalDateTime)});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Deadline set to ${DateFormat('MMM d, yyyy h:mm a').format(finalDateTime)}',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error setting deadline: $e')));
      }
    }
  }

  void _showAssignments(Map<String, dynamic> pblData) {
    final assignments = pblData['studentAssignments'] as List? ?? [];

    if (assignments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No student assignments yet. Create pairs first!'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xFF0F1C3F),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Student Assignments',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0D1B3D),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: const Color(0xFF5C6B8C)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: assignments.length,
                itemBuilder: (context, index) {
                  final assignment = assignments[index];
                  final pairNumber = assignment['pairNumber'] ?? index + 1;
                  final students = (assignment['students'] as List?) ?? [];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF0F4FF)),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PairSubmissionsScreen(
                                classId: widget.classId,
                                pblId: widget.pblId,
                                pairNumber: pairNumber,
                                students: students,
                                problemStatement:
                                    widget.pblData['problemStatement'] ??
                                    'No Description',
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pair $pairNumber',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2E6BFF),
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...students.map((student) {
                                final bool isSubmitted =
                                    student['submission'] != null &&
                                    student['submission']['fileUrl'] != null;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.person,
                                        size: 16,
                                        color: Colors.black38,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              student['name'] ?? 'Unknown',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                color: const Color(0xFF0D1B3D),
                                              ),
                                            ),
                                            Text(
                                              student['email'] ?? '',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black38,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Tooltip(
                                        message: isSubmitted
                                            ? 'Submitted'
                                            : 'Pending',
                                        child: Icon(
                                          isSubmitted
                                              ? Icons.check_circle
                                              : Icons.circle_outlined,
                                          color: isSubmitted
                                              ? Colors.greenAccent
                                              : const Color(0x1A2E6BFF),
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    final currentClassName = widget.className ?? 'Class';
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          CCBreadcrumbBar(
            items: [
              BreadcrumbItem(
                label: 'Classes',
                onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
              ),
              BreadcrumbItem(
                label: currentClassName,
                onTap: () => Navigator.pop(context),
              ),
              BreadcrumbItem(
                label: 'PBL Projects',
                onTap: () => Navigator.pop(context),
              ),
              BreadcrumbItem(
                label: widget.title,
              ),
            ],
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.3)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.psychology, size: 16, color: Color(0xFF8B5CF6)),
                  SizedBox(width: 6),
                  Text(
                    'PBL Details',
                    style: TextStyle(
                      color: Color(0xFF8B5CF6),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: _buildDesktopContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopContent() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('classes')
          .doc(widget.classId)
          .collection('PBL')
          .doc(widget.pblId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CcLoadingAnimation(color: Color(0xFF8B5CF6)));
        }

        final pblData = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        final Timestamp? deadlineTimestamp = pblData['deadline'] as Timestamp?;
        final DateTime? deadline = deadlineTimestamp?.toDate();

        final assignments = pblData['studentAssignments'] as List? ?? [];
        int totalStudents = 0;
        int submittedStudents = 0;

        for (var assignment in assignments) {
          final students = assignment['students'] as List? ?? [];
          for (var student in students) {
            totalStudents++;
            if (student['submission'] != null &&
                student['submission']['fileUrl'] != null) {
              submittedStudents++;
            }
          }
        }

        int remainingStudents = totalStudents - submittedStudents;
        double submittedPercentage = totalStudents == 0
            ? 0
            : (submittedStudents / totalStudents) * 100;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Problem Statement',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  Row(
                    children: [
                      _buildDesktopActionButton(Icons.groups, 'Manage Pairs', _showAssignStudentsDialog),
                      const SizedBox(width: 12),
                      _buildDesktopActionButton(Icons.calendar_today, 'Set Deadline', () => _pickDeadline(pblData)),
                      const SizedBox(width: 12),
                      _buildDesktopActionButton(Icons.visibility, 'View All', () => _showAssignments(pblData)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  pblData['problemStatement'] ?? 'No problem statement',
                  style: const TextStyle(fontSize: 15, color: Color(0xFF64748B), height: 1.6),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Learning Objectives',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...(pblData['learningObjectives'] as List? ?? []).map((obj) =>
                          Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_outline, color: Color(0xFF8B5CF6), size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    obj.toString(),
                                    style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ).toList(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 32),
                  SizedBox(
                    width: 340,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF8B5CF6).withValues(alpha: 0.06),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Submission Progress',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                height: 160,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: PieChart(
                                        PieChartData(
                                          sectionsSpace: 0,
                                          centerSpaceRadius: 40,
                                          sections: [
                                            PieChartSectionData(
                                              color: Colors.green,
                                              value: submittedStudents.toDouble(),
                                              title: '${submittedPercentage.toStringAsFixed(0)}%',
                                              radius: 50,
                                              titleStyle: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: _textPrimary,
                                              ),
                                            ),
                                            PieChartSectionData(
                                              color: Colors.redAccent,
                                              value: remainingStudents.toDouble(),
                                              title: '',
                                              radius: 40,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Column(
                                      children: [
                                        _buildDesktopLegendItem(color: Colors.green, text: 'Submitted'),
                                        const SizedBox(height: 6),
                                        _buildDesktopLegendItem(color: Colors.redAccent, text: 'Remaining'),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Total:', style: TextStyle(color: Colors.grey.shade600)),
                                  Text('$totalStudents students', style: const TextStyle(fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (deadline != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.event, color: Color(0xFF8B5CF6), size: 18),
                                    SizedBox(width: 8),
                                    Text(
                                      'Deadline',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  DateFormat('EEE, MMM d, yyyy • h:mm a').format(deadline),
                                  style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesktopActionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF8B5CF6), size: 18),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF8B5CF6))),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLegendItem({required Color color, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
      ],
    );
  }
}





