import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/exams_controller.dart';
import '../../../data/models/exam_model.dart';

class ExamsPage extends StatelessWidget {
  const ExamsPage({super.key});
  
  ExamsController get controller => Get.find<ExamsController>();


  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ExamsController());
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('جدول الامتحانات'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () => _showAddExamDialog(context, controller),
            icon: const Icon(Icons.add),
            tooltip: 'إضافة امتحان',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.upload_file),
            tooltip: 'رفع جدول الامتحانات',
            onSelected: (value) {
              if (value == 'upload') {
                controller.uploadExamSchedule();
              }
            },
            itemBuilder: (context) => [
               PopupMenuItem(
                value: 'upload',
                child: Row(
                  children: [
                    Icon(Icons.upload_file, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('رفع جدول امتحانات'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط البحث والفلترة
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // شريط البحث
                TextField(
                  onChanged: controller.searchExams,
                  decoration: InputDecoration(
                    hintText: 'البحث في الامتحانات...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            onPressed: controller.clearSearch,
                            icon: const Icon(Icons.clear),
                          )
                        : const SizedBox()),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: colorScheme.surface,
                  ),
                ),
                const SizedBox(height: 12),
                
                // فلاتر الحالة
                Obx(() => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'الكل', controller),
                      const SizedBox(width: 8),
                      _buildFilterChip('scheduled', 'مجدولة', controller),
                      const SizedBox(width: 8),
                      _buildFilterChip('completed', 'مكتملة', controller),
                      const SizedBox(width: 8),
                      _buildFilterChip('cancelled', 'ملغية', controller),
                    ],
                  ),
                )),
              ],
            ),
          ),
          
          // قائمة الامتحانات
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final filteredExams = controller.filteredExams;
              
              if (filteredExams.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.quiz_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.searchQuery.value.isNotEmpty
                            ? 'لا توجد نتائج للبحث'
                            : 'لا توجد امتحانات مجدولة',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.searchQuery.value.isNotEmpty
                            ? 'جرب البحث بكلمات مختلفة'
                            : 'اضغط على + لإضافة امتحان جديد',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: filteredExams.length,
                itemBuilder: (context, index) {
                  final exam = filteredExams[index];
                  return _buildExamCard(context, exam, controller);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, ExamsController controller) {
    final isSelected = controller.selectedFilter.value == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        controller.filterExams(selected ? value : 'all');
      },
      backgroundColor: Colors.transparent,
      selectedColor: Get.theme.colorScheme.primary.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected 
            ? Get.theme.colorScheme.primary 
            : Get.theme.colorScheme.onSurface.withOpacity(0.7),
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildExamCard(BuildContext context, ExamModel exam, ExamsController controller) {
    final colorScheme = Theme.of(context).colorScheme;
    final isUpcoming = exam.date.isAfter(DateTime.now());
    final daysDifference = exam.date.difference(DateTime.now()).inDays;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () => _showExamDetails(context, exam),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: controller.getExamStatusColor(exam.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getExamIcon(exam.type),
                      color: controller.getExamStatusColor(exam.status),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${exam.subject} - ${exam.className}',
                          style: TextStyle(
                            color: colorScheme.onSurface.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                       PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.blue),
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
                        _showEditExamDialog(context, controller, exam);
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(context, controller, exam);
                      }
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // تفاصيل الامتحان
              Row(
                children: [
                  _buildInfoChip(
                    Icons.calendar_today,
                    DateFormat('dd/MM/yyyy').format(exam.date),
                    isUpcoming && daysDifference <= 3 ? Colors.orange : Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    Icons.access_time,
                    '${exam.duration} دقيقة',
                    Colors.green,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    Icons.grade,
                    '${exam.totalMarks.toInt()} درجة',
                    Colors.purple,
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // حالة الامتحان
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: controller.getExamStatusColor(exam.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: controller.getExamStatusColor(exam.status).withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      controller.getExamStatusText(exam.status),
                      style: TextStyle(
                        color: controller.getExamStatusColor(exam.status),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (isUpcoming && daysDifference <= 7)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: daysDifference <= 3 ? Colors.red.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        daysDifference == 0 
                            ? 'اليوم' 
                            : daysDifference == 1
                                ? 'غداً'
                                : 'بعد $daysDifference أيام',
                        style: TextStyle(
                          color: daysDifference <= 3 ? Colors.red : Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getExamIcon(String type) {
    switch (type) {
      case 'monthly':
        return Icons.calendar_month;
      case 'midterm':
        return Icons.quiz;
      case 'final_exam':
        return Icons.school;
      case 'quiz':
        return Icons.help_outline;
      case 'assignment':
        return Icons.assignment;
      case 'project':
        return Icons.work;
      case 'oral':
        return Icons.record_voice_over;
      case 'practical':
        return Icons.science;
      default:
        return Icons.quiz;
    }
  }

  void _showAddExamDialog(BuildContext context, ExamsController controller) {
    final nameController = TextEditingController();
    final subjectController = TextEditingController();
    final classNameController = TextEditingController();
    final instructionsController = TextEditingController();
    
    DateTime selectedDate = DateTime.now().add(const Duration(days: 7));
    String selectedType = 'monthly';
    double totalMarks = 100.0;
    int duration = 60;

    Get.dialog(
      AlertDialog(
        title: const Text('إضافة امتحان جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الامتحان',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: 'المادة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: classNameController,
                decoration: const InputDecoration(
                  labelText: 'الفصل',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              
              // نوع الامتحان
              StatefulBuilder(
                builder: (context, setState) => DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'نوع الامتحان',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'monthly', child: Text('شهري')),
                    DropdownMenuItem(value: 'midterm', child: Text('نصف السنة')),
                    DropdownMenuItem(value: 'final_exam', child: Text('نهائي')),
                    DropdownMenuItem(value: 'quiz', child: Text('اختبار قصير')),
                    DropdownMenuItem(value: 'oral', child: Text('شفوي')),
                    DropdownMenuItem(value: 'practical', child: Text('عملي')),
                  ],
                  onChanged: (value) {
                    setState(() => selectedType = value!);
                  },
                ),
              ),
              const SizedBox(height: 12),
              
              // تاريخ الامتحان
              StatefulBuilder(
                builder: (context, setState) => ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('تاريخ الامتحان'),
                  subtitle: Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
              ),
              
              // الدرجات والوقت
              Row(
                children: [
                  Expanded(
                    child: StatefulBuilder(
                      builder: (context, setState) => TextField(
                        decoration: const InputDecoration(
                          labelText: 'الدرجات',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          totalMarks = double.tryParse(value) ?? 100.0;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatefulBuilder(
                      builder: (context, setState) => TextField(
                        decoration: const InputDecoration(
                          labelText: 'المدة (دقيقة)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          duration = int.tryParse(value) ?? 60;
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              TextField(
                controller: instructionsController,
                decoration: const InputDecoration(
                  labelText: 'تعليمات الامتحان (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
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
              if (nameController.text.isNotEmpty &&
                  subjectController.text.isNotEmpty &&
                  classNameController.text.isNotEmpty) {
                controller.addExam(
                  name: nameController.text,
                  subject: subjectController.text,
                  className: classNameController.text,
                  classId: 1, // افتراضي
                  type: selectedType,
                  date: selectedDate,
                  totalMarks: totalMarks,
                  duration: duration,
                  instructions: instructionsController.text.isEmpty 
                      ? null 
                      : instructionsController.text,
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

  void _showEditExamDialog(BuildContext context, ExamsController controller, ExamModel exam) {
    final nameController = TextEditingController(text: exam.name);
    final subjectController = TextEditingController(text: exam.subject);
    final classNameController = TextEditingController(text: exam.className);
    final instructionsController = TextEditingController(text: exam.instructions ?? '');
    
    DateTime selectedDate = exam.date;
    String selectedType = exam.type;
    double totalMarks = exam.totalMarks;
    int duration = exam.duration;

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل الامتحان'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الامتحان',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: 'المادة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: classNameController,
                decoration: const InputDecoration(
                  labelText: 'الفصل',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              
              // نوع الامتحان
              StatefulBuilder(
                builder: (context, setState) => DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'نوع الامتحان',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'monthly', child: Text('شهري')),
                    DropdownMenuItem(value: 'midterm', child: Text('نصف السنة')),
                    DropdownMenuItem(value: 'final_exam', child: Text('نهائي')),
                    DropdownMenuItem(value: 'quiz', child: Text('اختبار قصير')),
                    DropdownMenuItem(value: 'oral', child: Text('شفوي')),
                    DropdownMenuItem(value: 'practical', child: Text('عملي')),
                  ],
                  onChanged: (value) {
                    setState(() => selectedType = value!);
                  },
                ),
              ),
              const SizedBox(height: 12),
              
              // تاريخ الامتحان
              StatefulBuilder(
                builder: (context, setState) => ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('تاريخ الامتحان'),
                  subtitle: Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
              ),
              
              TextField(
                controller: instructionsController,
                decoration: const InputDecoration(
                  labelText: 'تعليمات الامتحان (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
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
              if (nameController.text.isNotEmpty &&
                  subjectController.text.isNotEmpty &&
                  classNameController.text.isNotEmpty) {
                final updatedExam = exam.copyWith(
                  name: nameController.text,
                  subject: subjectController.text,
                  className: classNameController.text,
                  type: selectedType,
                  date: selectedDate,
                  totalMarks: totalMarks,
                  duration: duration,
                  instructions: instructionsController.text.isEmpty 
                      ? null 
                      : instructionsController.text,
                );
                controller.updateExam(updatedExam);
                Get.back();
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, ExamsController controller, ExamModel exam) {
    Get.dialog(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف امتحان "${exam.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (exam.id != null) {
                controller.deleteExam(exam.id!);
              }
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _showExamDetails(BuildContext context, ExamModel exam) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Get.find<ExamsController>().getExamStatusColor(exam.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getExamIcon(exam.type),
                    color: Get.find<ExamsController>().getExamStatusColor(exam.status),
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${exam.subject} - ${exam.className}',
                        style: const TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            _buildDetailRow(Icons.calendar_today, 'التاريخ', DateFormat('dd/MM/yyyy').format(exam.date)),
            _buildDetailRow(Icons.access_time, 'المدة', '${exam.duration} دقيقة'),
            _buildDetailRow(Icons.grade, 'الدرجات', '${exam.totalMarks.toInt()} درجة'),
            _buildDetailRow(Icons.person, 'المعلم', exam.teacherName),
            
            if (exam.instructions != null && exam.instructions!.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'تعليمات الامتحان:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                exam.instructions!,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
            
            const SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.back();
                      _showEditExamDialog(context, controller, exam);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('تعديل'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.back();
                      // TODO: إضافة وظيفة طباعة أو مشاركة
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('مشاركة'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}