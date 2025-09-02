import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/schedule_controller.dart';
import '../../../data/models/schedule_model.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ScheduleController());

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الجدول الدراسي'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'الجدول الأسبوعي', icon: Icon(Icons.schedule)),
              Tab(text: 'جدول الامتحانات', icon: Icon(Icons.quiz)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _WeeklyScheduleTab(controller: controller),
            _ExamScheduleTab(controller: controller),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddDialog(context, controller),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, ScheduleController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر نوع الإضافة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('إضافة حصة دراسية'),
              onTap: () {
                Get.back();
                _showAddScheduleDialog(context, controller);
              },
            ),
            ListTile(
              leading: const Icon(Icons.quiz),
              title: const Text('إضافة امتحان'),
              onTap: () {
                Get.back();
                _showAddExamDialog(context, controller);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddScheduleDialog(BuildContext context, ScheduleController controller) {
    final subjectController = TextEditingController();
    final roomController = TextEditingController();
    String selectedDay = controller.weekDays.first;
    String startTime = '08:00';
    String endTime = '09:00';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة حصة دراسية'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(labelText: 'المادة'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedDay,
                decoration: const InputDecoration(labelText: 'اليوم'),
                items: controller.weekDays.map((day) => 
                  DropdownMenuItem(value: day, child: Text(day))).toList(),
                onChanged: (value) => selectedDay = value!,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: roomController,
                decoration: const InputDecoration(labelText: 'القاعة'),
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
              if (subjectController.text.isNotEmpty) {
                controller.addScheduleItem(
                  classId: 1, // سيتم تحديثه
                  subject: subjectController.text,
                  day: selectedDay,
                  startTime: startTime,
                  endTime: endTime,
                  room: roomController.text.isNotEmpty ? roomController.text : null,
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

  void _showAddExamDialog(BuildContext context, ScheduleController controller) {
    final subjectController = TextEditingController();
    final roomController = TextEditingController();
    final notesController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة امتحان'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(labelText: 'المادة'),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text('التاريخ: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) selectedDate = date;
                },
              ),
              TextField(
                controller: roomController,
                decoration: const InputDecoration(labelText: 'القاعة'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(labelText: 'ملاحظات'),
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
              if (subjectController.text.isNotEmpty) {
                controller.addExamSchedule(
                  classId: 1, // سيتم تحديثه
                  subject: subjectController.text,
                  examDate: selectedDate,
                  startTime: '09:00',
                  endTime: '11:00',
                  room: roomController.text.isNotEmpty ? roomController.text : null,
                  notes: notesController.text.isNotEmpty ? notesController.text : null,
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
}

class _WeeklyScheduleTab extends StatelessWidget {
  final ScheduleController controller;

  const _WeeklyScheduleTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.schedules.isEmpty) {
        return  Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.schedule, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'لا يوجد جدول دراسي',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.weekDays.length,
        itemBuilder: (context, index) {
          final day = controller.weekDays[index];
          final daySchedules = controller.getSchedulesByDay(day);

          return Card(
            child: ExpansionTile(
              title: Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${daySchedules.length} حصص'),
              children: daySchedules.map((schedule) => 
                _ScheduleItem(schedule: schedule)).toList(),
            ),
          );
        },
      );
    });
  }
}

class _ExamScheduleTab extends StatelessWidget {
  final ScheduleController controller;

  const _ExamScheduleTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.examSchedules.isEmpty) {
        return  Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.quiz, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'لا يوجد جدول امتحانات',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.examSchedules.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final exam = controller.examSchedules[index];
          return _ExamScheduleItem(examSchedule: exam);
        },
      );
    });
  }
}

class _ScheduleItem extends StatelessWidget {
  final ScheduleModel schedule;

  const _ScheduleItem({required this.schedule});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.subject),
      title: Text(schedule.subject),
      subtitle: Text('${schedule.startTime} - ${schedule.endTime}'),
      trailing: schedule.room != null 
          ? Chip(label: Text(schedule.room!))
          : null,
    );
  }
}

class _ExamScheduleItem extends StatelessWidget {
  final ExamScheduleModel examSchedule;

  const _ExamScheduleItem({required this.examSchedule});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.quiz, color: Colors.red),
                const SizedBox(width: 8),
                Text(
                  examSchedule.subject,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('التاريخ: ${examSchedule.examDate.day}/${examSchedule.examDate.month}/${examSchedule.examDate.year}'),
            Text('الوقت: ${examSchedule.startTime} - ${examSchedule.endTime}'),
            if (examSchedule.room != null)
              Text('القاعة: ${examSchedule.room}'),
            if (examSchedule.notes != null && examSchedule.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'ملاحظات: ${examSchedule.notes}',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}