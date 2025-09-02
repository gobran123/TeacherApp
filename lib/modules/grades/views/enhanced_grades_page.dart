import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/grades_controller.dart';
import '../../../data/models/grade_model.dart';
import '../../../shared/widgets/section_header.dart';

enum SemesterType { first, second }

class EnhancedGradesPage extends StatelessWidget {
  const EnhancedGradesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GradesController());
    
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة الدرجات'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'الدرجات الشهرية', icon: Icon(Icons.calendar_month)),
              Tab(text: 'الدرجات الفصلية', icon: Icon(Icons.school)),
              Tab(text: 'كشوف الدرجات', icon: Icon(Icons.assessment)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _MonthlyGradesTab(controller: controller),
            _SemesterGradesTab(controller: controller),
            _GradeReportsTab(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _MonthlyGradesTab extends StatelessWidget {
  final GradesController controller;
  const _MonthlyGradesTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SectionHeader(
            title: 'الدرجات الشهرية',
            icon: Icons.calendar_month,
            color: Colors.blue,
          ),
          const SizedBox(height: 16),
          
          // فلاتر الشهر والمادة
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'الشهر',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'سبتمبر', child: Text('سبتمبر')),
                    DropdownMenuItem(value: 'أكتوبر', child: Text('أكتوبر')),
                    DropdownMenuItem(value: 'نوفمبر', child: Text('نوفمبر')),
                    DropdownMenuItem(value: 'ديسمبر', child: Text('ديسمبر')),
                    DropdownMenuItem(value: 'يناير', child: Text('يناير')),
                    DropdownMenuItem(value: 'فبراير', child: Text('فبراير')),
                    DropdownMenuItem(value: 'مارس', child: Text('مارس')),
                    DropdownMenuItem(value: 'أبريل', child: Text('أبريل')),
                    DropdownMenuItem(value: 'مايو', child: Text('مايو')),
                  ],
                  onChanged: (value) {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'المادة',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'الرياضيات', child: Text('الرياضيات')),
                    DropdownMenuItem(value: 'العلوم', child: Text('العلوم')),
                    DropdownMenuItem(value: 'اللغة العربية', child: Text('اللغة العربية')),
                    DropdownMenuItem(value: 'اللغة الإنجليزية', child: Text('اللغة الإنجليزية')),
                    DropdownMenuItem(value: 'التربية الإسلامية', child: Text('التربية الإسلامية')),
                  ],
                  onChanged: (value) {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          ElevatedButton.icon(
            onPressed: () => _showMonthlyGradeEntry(context),
            icon: const Icon(Icons.add),
            label: const Text('إضافة درجات شهرية'),
          ),
          const SizedBox(height: 16),
          
          Expanded(
            child: _buildMonthlyGradesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyGradesList() {
    return ListView.builder(
      itemCount: 10, // عدد الطلاب التجريبي
      itemBuilder: (context, index) {
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue,
              child: Text('${index + 1}'),
            ),
            title: Text('الطالب ${index + 1}'),
            subtitle: const Text('الرياضيات - أكتوبر 2025'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${85 + index}%',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showMonthlyGradeEntry(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMonthlyGradeEntry(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إدخال الدرجة الشهرية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'اسم الطالب',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'الدرجة',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'الدرجة النهائية',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Checkbox(value: false, onChanged: (value) {}),
                const Text('غائب'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}

class _SemesterGradesTab extends StatelessWidget {
  final GradesController controller;
  const _SemesterGradesTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SectionHeader(
            title: 'الدرجات الفصلية',
            icon: Icons.school,
            color: Colors.orange,
          ),
          const SizedBox(height: 16),
          
          // اختيار الفصل الدراسي
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<SemesterType>(
                  decoration: const InputDecoration(
                    labelText: 'الفصل الدراسي',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: SemesterType.first,
                      child: Text('الفصل الدراسي الأول'),
                    ),
                    DropdownMenuItem(
                      value: SemesterType.second,
                      child: Text('الفصل الدراسي الثاني'),
                    ),
                  ],
                  onChanged: (value) {},
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => _showSemesterGradeEntry(context),
                icon: const Icon(Icons.add),
                label: const Text('إدخال درجات'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          Expanded(
            child: _buildSemesterGradesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSemesterGradesList() {
    return ListView.builder(
      itemCount: 10,
      itemBuilder: (context, index) {
        return Card(
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.orange,
              child: Text('${index + 1}'),
            ),
            title: Text('الطالب ${index + 1}'),
            subtitle: const Text('الفصل الدراسي الأول'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Table(
                  children: [
                    const TableRow(
                      decoration: BoxDecoration(color: Colors.grey),
                      children: [
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('المادة', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('الدرجة', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('النهائية', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('النسبة', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    ...['الرياضيات', 'العلوم', 'العربية', 'الإنجليزية'].map(
                      (subject) => TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(subject),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text('${85 + index}'),
                          ),
                          const Padding(
                            padding: EdgeInsets.all(8),
                            child: Text('100'),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text('${85 + index}%'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSemesterGradeEntry(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إدخال الدرجة الفصلية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'الطالب',
                border: OutlineInputBorder(),
              ),
              items: List.generate(10, (index) => 
                DropdownMenuItem(
                  value: 'student_$index',
                  child: Text('الطالب ${index + 1}'),
                ),
              ),
              onChanged: (value) {},
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'المادة',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'math', child: Text('الرياضيات')),
                DropdownMenuItem(value: 'science', child: Text('العلوم')),
                DropdownMenuItem(value: 'arabic', child: Text('اللغة العربية')),
                DropdownMenuItem(value: 'english', child: Text('اللغة الإنجليزية')),
              ],
              onChanged: (value) {},
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'الدرجة الفصلية',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'الرقم السري (اختياري)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}

class _GradeReportsTab extends StatelessWidget {
  final GradesController controller;
  const _GradeReportsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SectionHeader(
            title: 'كشوف الدرجات',
            icon: Icons.assessment,
            color: Colors.green,
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _generateFirstSemesterReport(context),
                  icon: const Icon(Icons.description),
                  label: const Text('كشف الفصل الأول'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _generateSecondSemesterReport(context),
                  icon: const Icon(Icons.description),
                  label: const Text('كشف الفصل الثاني'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _exportToExcel(),
                  icon: const Icon(Icons.file_download),
                  label: const Text('تصدير Excel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _printReport(),
                  icon: const Icon(Icons.print),
                  label: const Text('طباعة'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          Expanded(
            child: _buildReportPreview(),
          ),
        ],
      ),
    );
  }

  Widget _buildReportPreview() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child:  Row(
              children: [
                Icon(Icons.preview),
                SizedBox(width: 8),
                Text(
                  'معاينة كشف الدرجات - الفصل الدراسي الأول',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Table(
                border: TableBorder.all(color: Colors.grey.shade300),
                children: [
                  const TableRow(
                    decoration: BoxDecoration(color: Colors.blue),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'الطالب',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'الرياضيات',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'العلوم',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'العربية',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'المجموع',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ...List.generate(10, (index) => TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('الطالب ${index + 1}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('${85 + index}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('${80 + index}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('${90 + index}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('${255 + (index * 3)}'),
                      ),
                    ],
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _generateFirstSemesterReport(BuildContext context) {
    Get.snackbar(
      'تم',
      'تم إنشاء كشف درجات الفصل الدراسي الأول',
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void _generateSecondSemesterReport(BuildContext context) {
    Get.snackbar(
      'تم',
      'تم إنشاء كشف درجات الفصل الدراسي الثاني',
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void _exportToExcel() {
    Get.snackbar(
      'قريباً',
      'ميزة التصدير إلى Excel ستكون متاحة قريباً',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  void _printReport() {
    Get.snackbar(
      'قريباً',
      'ميزة الطباعة ستكون متاحة قريباً',
      backgroundColor: Colors.purple,
      colorText: Colors.white,
    );
  }
}