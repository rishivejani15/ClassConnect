import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screens/concept_review_screen.dart';
import 'screens/pbl_detail_screen.dart';
import 'screens/class_mini_projects_screen.dart';
import 'screens/pbl_editor_screen.dart';
import 'models/pbl_project.dart';
import '../../../widgets/cc_breadcrumb_bar.dart';

class PblMainScreen extends StatefulWidget {
  final String classId;
  final String className;
  final String classCode;

  const PblMainScreen({
    super.key,
    required this.classId,
    required this.className,
    required this.classCode,
  });

  @override
  State<PblMainScreen> createState() => _PblMainScreenState();
}

class _PblMainScreenState extends State<PblMainScreen> {
  late Stream<QuerySnapshot> _pblStream;

  Future<void> _openConceptReviewFromStoredChapters() async {
    final chaptersSnapshot = await FirebaseFirestore.instance
        .collection('classes')
        .doc(widget.classId)
        .collection('chapters')
        .orderBy('order')
        .get();

    final syllabus = <String, List<String>>{};
    for (final doc in chaptersSnapshot.docs) {
      final data = doc.data();
      final chapterName = (data['title'] ?? data['name'] ?? '').toString();
      final concepts = List<String>.from(
        data['concepts'] ?? const <String>[],
      ).where((value) => value.trim().isNotEmpty).toList();

      if (chapterName.isNotEmpty) {
        syllabus[chapterName] = concepts;
      }
    }

    if (!mounted) return;

    if (syllabus.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No syllabus chapters found for this class. Add syllabus during class creation.',
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConceptReviewScreen(
          syllabus: syllabus,
          classId: widget.classId,
          className: widget.className,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _pblStream = FirebaseFirestore.instance
        .collection('classes')
        .doc(widget.classId)
        .collection('PBL')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    if (isDesktop) {
      return _buildDesktopLayout();
    }

    return _buildMobileLayout();
  }

  Widget _buildDesktopLayout() {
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
                label: widget.className,
                onTap: () => Navigator.pop(context),
              ),
              const BreadcrumbItem(
                label: 'PBL Projects',
              ),
            ],
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ClassMiniProjectsScreen(
                        classId: widget.classId,
                        className: widget.className,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.list_alt, size: 16),
                  label: const Text('All Projects'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF8B5CF6),
                    side: const BorderSide(color: Color(0xFF8B5CF6)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _openConceptReviewFromStoredChapters,
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('Generate PBL'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                ),
              ],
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
    return StreamBuilder<QuerySnapshot>(
      stream: _pblStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CcLoadingAnimation(color: Color(0xFF8B5CF6)),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Color(0xFF0D1B3D)),
            ),
          );
        }

        final pblDocs = snapshot.data?.docs ?? [];

        if (pblDocs.isEmpty) {
          return _buildDesktopEmptyState();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Active Projects',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${pblDocs.length} ${pblDocs.length == 1 ? 'Project' : 'Projects'}',
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: pblDocs.length,
                itemBuilder: (context, index) {
                  final pblDoc = pblDocs[index];
                  final pblData = pblDoc.data() as Map<String, dynamic>;
                  return _buildDesktopPblCard(context, pblData, pblDoc.id);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesktopEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lightbulb_outline_rounded, size: 54, color: Color(0xFF8B5CF6)),
          ),
          const SizedBox(height: 20),
          const Text(
            'No PBL projects yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Generate from the chapters and concepts\nextracted at class creation.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: _openConceptReviewFromStoredChapters,
            icon: const Icon(Icons.auto_awesome, color: Colors.white),
            label: const Text('Generate PBL from Stored Chapters'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5CF6),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopPblCard(BuildContext context, Map<String, dynamic> pblData, String pblId) {
    final title = pblData['title'] ?? 'Untitled Project';
    final problemStatement = pblData['problemStatement'] ?? 'No problem statement';
    final objectives = pblData['learningObjectives'] as List<dynamic>?;
    final milestones = pblData['milestones'] as List<dynamic>?;

    return Container(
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PblDetailScreen(
                  classId: widget.classId,
                  pblId: pblId,
                  title: title,
                  pblData: pblData,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)]),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.psychology, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  problemStatement,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    if (objectives != null && objectives.isNotEmpty)
                      _buildDesktopInfoChip(Icons.track_changes, '${objectives.length}', Colors.blueAccent),
                    if (milestones != null && milestones.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      _buildDesktopInfoChip(Icons.flag, '${milestones.length}', Colors.greenAccent),
                    ],
                    const Spacer(),
                    const Icon(Icons.arrow_forward_ios, color: Color(0xFFA5B2C8), size: 14),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FF),
      appBar: AppBar(
        title: Text(
          '${widget.className} - PBL',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: const Color(0xFFF4F8FF),
        foregroundColor: const Color(0xFF0D1B3D),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ClassMiniProjectsScreen(classId: widget.classId),
                ),
              );
            },
            icon: const Icon(Icons.list_alt, color: Color(0xFF2E6BFF)),
            tooltip: 'View All Mini Projects',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _pblStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2E6BFF)),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Color(0xFF0D1B3D)),
              ),
            );
          }

          final pblDocs = snapshot.data?.docs ?? [];

          if (pblDocs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 54,
                      color: Color(0xFF2E6BFF),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No PBL projects yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D1B3D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Generate from the chapters and concepts extracted at class creation.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Color(0xFF5C6B8C)),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton.icon(
                      onPressed: _openConceptReviewFromStoredChapters,
                      icon: const Icon(Icons.auto_awesome, color: Colors.white),
                      label: const Text('Generate PBL from Stored Chapters'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E6BFF),
                        foregroundColor: const Color(0xFF0D1B3D),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2E6BFF).withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(color: const Color(0x1A2E6BFF)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.className,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D1B3D),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E6BFF).withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Class Code: ${widget.classCode}',
                            style: const TextStyle(
                              color: Color(0xFF0D1B3D),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'ACTIVE PBL PROJECTS',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5C6B8C),
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pblDocs.length,
                  itemBuilder: (context, index) {
                    final pblDoc = pblDocs[index];
                    final pblData = pblDoc.data() as Map<String, dynamic>;
                    return _buildPblCard(context, pblData, pblDoc.id);
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openConceptReviewFromStoredChapters,
        backgroundColor: const Color(0xFF2E6BFF),
        foregroundColor: const Color(0xFF0D1B3D),
        tooltip: 'Create New PBL',
        child: const Icon(Icons.add_task, fontWeight: FontWeight.bold),
      ),
    );
  }

  // Mobile layout card builder
  Widget _buildPblCard(BuildContext context, Map<String, dynamic> pblData, String pblId) {
    final title = pblData['title'] ?? 'Untitled Project';
    final problemStatement = pblData['problemStatement'] ?? 'No problem statement';
    final objectives = pblData['learningObjectives'] as List<dynamic>?;
    final milestones = pblData['milestones'] as List<dynamic>?;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x1A2E6BFF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E6BFF).withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PblDetailScreen(
                  classId: widget.classId,
                  pblId: pblId,
                  title: title,
                  pblData: pblData,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0D1B3D),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: Color(0xFFA5B2C8),
                      size: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  problemStatement,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF5C6B8C),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (objectives != null && objectives.isNotEmpty)
                      _buildMobileInfoChip(Icons.track_changes, '${objectives.length} Objectives', Colors.blueAccent),
                    if (objectives != null && objectives.isNotEmpty)
                      const SizedBox(width: 8),
                    if (milestones != null && milestones.isNotEmpty)
                      _buildMobileInfoChip(Icons.flag, '${milestones.length} Milestones', Colors.greenAccent),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0x1A2E6BFF)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PblEditorScreen(
                              classId: widget.classId,
                              className: widget.className,
                              project: PblProject.fromJson(pblData),
                              pblId: pblId,
                            ),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFF2E6BFF)),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit'),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () => _deletePbl(context, pblId),
                      style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _deletePbl(BuildContext context, String pblId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Delete PBL?', style: TextStyle(color: Color(0xFF0D1B3D))),
        content: const Text('This action cannot be undone.', style: TextStyle(color: Color(0xFF5C6B8C))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF5C6B8C))),
          ),
          TextButton(
            onPressed: () {
              FirebaseFirestore.instance
                  .collection('classes')
                  .doc(widget.classId)
                  .collection('PBL')
                  .doc(pblId)
                  .delete();
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}






