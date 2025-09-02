import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/grades_controller.dart';
import '../../../data/models/grade_model.dart';
import '../../../shared/widgets/section_header.dart';

class GradesPage extends StatelessWidget {
  const GradesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GradesController());
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('الدرجات'),
        actions: [
          IconButton(
            onPressed: () => _showAddGradeDialog(context, controller),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          // فلتر الطلاب والمواد
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).cardColor,
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'المادة',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'الرياضيات', child: Text('الرياضيات')),
                      DropdownMenuItem(value: 'العلوم', child: Text('العلوم')),
                      DropdownMenuItem(value: 'اللغة العربية', child: Text('اللغة العربية')),
                      DropdownMenuItem(value: 'اللغة الإنجليزية', child: Text('اللغة الإنجليزية')),
                      DropdownMenuItem(value: 'التربية الإسلامية', child: Text('التربية الإسلامية')),
                      DropdownMenuItem(value: 'التاريخ', child: Text('التاريخ')),
                      DropdownMenuItem(value: 'الجغرافيا', child: Text('الجغرافيا')),
                    ],
                    onChanged: (value) {
                      controller.selectedSubject.value = value!;
                      controller.filterGrades();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => controller.clearFilters(),
                  icon: const Icon(Icons.clear),
                  label: const Text('إعادة تعيين'),
                ),
              ],
            ),
          ),
          
          // قائمة الدرجات
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final grades = controller.filteredGrades.isEmpty 
                  ? controller.grades 
                  : controller.filteredGrades;

              if (grades.isEmpty) {
                return  Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.grade_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'لا توجد درجات',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'اضغط على + لإضافة درجة جديدة',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              // تجميع الدرجات حسب الطالب والمادة
              Map<String, List<GradeModel>> groupedGrades = {};
              for (var grade in grades) {
                String key = '${grade.studentId}_${grade.subject}';
                if (!groupedGrades.containsKey(key)) {
                  groupedGrades[key] = [];
                }
                groupedGrades[key]!.add(grade);
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: groupedGrades.length,
                itemBuilder: (context, index) {
                  String key = groupedGrades.keys.elementAt(index);
                  List<GradeModel> studentGrades = groupedGrades[key]!;
                  GradeModel firstGrade = studentGrades.first;
                  
                  double totalGrade = studentGrades.fold(0.0, (sum, grade) => sum + grade.grade);
                  double maxGrade = studentGrades.fold(0.0, (sum, grade) => sum + grade.maxGrade);
                  double percentage = maxGrade > 0 ? (totalGrade / maxGrade) * 100 : 0;
                  
                  Color gradeColor = _getGradeColor(percentage);
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: gradeColor,
                        child: Text(
                          '${percentage.round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text('طالب ${firstGrade.studentId}'),
                      subtitle: Text('${firstGrade.subject} - ${studentGrades.length} درجة'),
                      children: studentGrades.map((grade) {
                        double gradePercentage = (grade.grade / grade.maxGrade) * 100;
                        return ListTile(
                          leading: Container(
                            width: 50,
                            height: 30,
                            decoration: BoxDecoration(
                              color: _getGradeColor(gradePercentage).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: _getGradeColor(gradePercentage)),
                            ),
                            child: Center(
                              child: Text(
                                '${grade.grade}/${grade.maxGrade}',
                                style: TextStyle(
                                  color: _getGradeColor(gradePercentage),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                          title: Text('${grade.grade} من ${grade.maxGrade}'),
                          subtitle: grade.notes != null ? Text(grade.notes!) : null,
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                               PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit),
                                    SizedBox(width: 8),
                                    Text('تعديل'),
                                  ],
                                ),
                              ),
                                PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('حذف', style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showEditGradeDialog(context, controller, grade);
                              } else if (value == 'delete') {
                                _showDeleteConfirmation(context, controller, grade);
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showAddGradeDialog(BuildContext context, GradesController controller) {
    final gradeController = TextEditingController();
    final maxGradeController = TextEditingController(text: '100');
    final notesController = TextEditingController();
    String selectedSubject = 'الرياضيات';
    String selectedStudentId = '1';

    Get.dialog(
      AlertDialog(
        title: const Text('إضافة درجة جديدة'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'الطالب',
                  border: OutlineInputBorder(),
                ),
                value: selectedStudentId,
                items: List.generate(25, (index) => index + 1)
                    .map((id) => DropdownMenuItem(
                          value: id.toString(),
                          child: Text('طالب $id'),
                        ))
                    .toList(),
                onChanged: (value) => selectedStudentId = value!,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'المادة',
                  border: OutlineInputBorder(),
                ),
                value: selectedSubject,
                items: const [
                  DropdownMenuItem(value: 'الرياضيات', child: Text('الرياضيات')),
                  DropdownMenuItem(value: 'العلوم', child: Text('العلوم')),
                  DropdownMenuItem(value: 'اللغة العربية', child: Text('اللغة العربية')),
                  DropdownMenuItem(value: 'اللغة الإنجليزية', child: Text('اللغة الإنجليزية')),
                  DropdownMenuItem(value: 'التربية الإسلامية', child: Text('التربية الإسلامية')),
                  DropdownMenuItem(value: 'التاريخ', child: Text('التاريخ')),
                  DropdownMenuItem(value: 'الجغرافيا', child: Text('الجغرافيا')),
                ],
                onChanged: (value) => selectedSubject = value!,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: gradeController,
                      decoration: const InputDecoration(
                        labelText: 'الدرجة',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('/'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: maxGradeController,
                      decoration: const InputDecoration(
                        labelText: 'الدرجة الكاملة',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final grade = double.tryParse(gradeController.text);
              final maxGrade = double.tryParse(maxGradeController.text);
              
              if (grade != null && maxGrade != null && grade <= maxGrade) {
                controller.addGrade(
                  studentId: int.parse(selectedStudentId),
                  subject: selectedSubject,
                  grade: grade,
                  maxGrade: maxGrade,
                  notes: notesController.text.isEmpty ? null : notesController.text,
                );
                Get.back();
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showEditGradeDialog(BuildContext context, GradesController controller, GradeModel grade) {
    final gradeController = TextEditingController(text: grade.grade.toString());
    final maxGradeController = TextEditingController(text: grade.maxGrade.toString());
    final notesController = TextEditingController(text: grade.notes ?? '');

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل الدرجة'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: gradeController,
                      decoration: const InputDecoration(
                        labelText: 'الدرجة',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('/'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: maxGradeController,
                      decoration: const InputDecoration(
                        labelText: 'الدرجة الكاملة',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final newGrade = double.tryParse(gradeController.text);
              final newMaxGrade = double.tryParse(maxGradeController.text);
              
              if (newGrade != null && newMaxGrade != null && newGrade <= newMaxGrade) {
                // controller.updateGrade(grade.id!, newGrade, newMaxGrade, notesController.text);
                Get.back();
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, GradesController controller, GradeModel grade) {
    Get.dialog(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف درجة "${grade.grade}/${grade.maxGrade}"؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              // controller.deleteGrade(grade.id!);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  Color _getGradeColor(double percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 80) return Colors.blue;
    if (percentage >= 70) return Colors.orange;
    if (percentage >= 60) return Colors.amber;
    return Colors.red;
  }
}