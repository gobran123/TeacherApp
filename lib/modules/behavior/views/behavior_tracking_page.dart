import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/widgets/section_header.dart';
import '../controllers/behavior_controller.dart';

class BehaviorTrackingPage extends StatelessWidget {
  const BehaviorTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BehaviorController());
    
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('متابعة السلوك'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'السلوك الإيجابي', icon: Icon(Icons.sentiment_very_satisfied)),
              Tab(text: 'السلوك السلبي', icon: Icon(Icons.sentiment_very_dissatisfied)),
              Tab(text: 'التأخير الصباحي', icon: Icon(Icons.access_time)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _PositiveBehaviorTab(controller: controller),
            _NegativeBehaviorTab(controller: controller),
            _MorningDelayTab(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _PositiveBehaviorTab extends StatelessWidget {
  final BehaviorController controller;
  const _PositiveBehaviorTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SectionHeader(
            title: 'السلوك الإيجابي',
            icon: Icons.sentiment_very_satisfied,
            color: Colors.green,
          ),
          const SizedBox(height: 16),
          
          // إضافة سلوك إيجابي
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تسجيل سلوك إيجابي جديد',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'اختر الطالب',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(25, (index) => 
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
                      labelText: 'نوع السلوك الإيجابي',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'مساعدة_زملاء', child: Text('مساعدة الزملاء')),
                      DropdownMenuItem(value: 'النظافة', child: Text('المحافظة على النظافة')),
                      DropdownMenuItem(value: 'احترام_المعلم', child: Text('احترام المعلم')),
                      DropdownMenuItem(value: 'تفوق_دراسي', child: Text('التفوق الدراسي')),
                      DropdownMenuItem(value: 'مشاركة_فعالة', child: Text('المشاركة الفعالة')),
                      DropdownMenuItem(value: 'قيادة', child: Text('القيادة والمبادرة')),
                      DropdownMenuItem(value: 'صدق', child: Text('الصدق والأمانة')),
                      DropdownMenuItem(value: 'تعاون', child: Text('التعاون مع الآخرين')),
                    ],
                    onChanged: (value) {},
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات إضافية (اختيارية)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          decoration: const InputDecoration(
                            labelText: 'النقاط',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 1, child: Text('1 نقطة')),
                            DropdownMenuItem(value: 2, child: Text('2 نقطة')),
                            DropdownMenuItem(value: 3, child: Text('3 نقاط')),
                            DropdownMenuItem(value: 5, child: Text('5 نقاط')),
                          ],
                          onChanged: (value) {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () => _addPositiveBehavior(),
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // قائمة السلوك الإيجابي
          Expanded(
            child: _buildPositiveBehaviorList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPositiveBehaviorList() {
    return ListView.builder(
      itemCount: 10,
      itemBuilder: (context, index) {
        final behaviors = [
          'مساعدة الزملاء',
          'المحافظة على النظافة',
          'احترام المعلم',
          'التفوق الدراسي',
          'المشاركة الفعالة',
        ];
        final behavior = behaviors[index % behaviors.length];
        
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green,
              child: Text(
                '${index + 1}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text('الطالب ${index + 1}'),
            subtitle: Text(behavior),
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
                    '+${(index % 3) + 1} نقاط',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'اليوم',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _addPositiveBehavior() {
    Get.snackbar(
      'تم',
      'تم تسجيل السلوك الإيجابي بنجاح',
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }
}

class _NegativeBehaviorTab extends StatelessWidget {
  final BehaviorController controller;
  const _NegativeBehaviorTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SectionHeader(
            title: 'السلوك السلبي',
            icon: Icons.sentiment_very_dissatisfied,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          
          // إضافة سلوك سلبي
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تسجيل سلوك سلبي',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'اختر الطالب',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(25, (index) => 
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
                      labelText: 'نوع السلوك السلبي',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'شغب', child: Text('الشغب في الفصل')),
                      DropdownMenuItem(value: 'عدم_احترام', child: Text('عدم احترام المعلم')),
                      DropdownMenuItem(value: 'عدوانية', child: Text('السلوك العدواني')),
                      DropdownMenuItem(value: 'كذب', child: Text('الكذب')),
                      DropdownMenuItem(value: 'غش', child: Text('الغش في الامتحان')),
                      DropdownMenuItem(value: 'عدم_انتباه', child: Text('عدم الانتباه')),
                      DropdownMenuItem(value: 'تأخر_دائم', child: Text('التأخر الدائم')),
                      DropdownMenuItem(value: 'عدم_أداء_واجبات', child: Text('عدم أداء الواجبات')),
                    ],
                    onChanged: (value) {},
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'تفاصيل الحادثة',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'مستوى الخطورة',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'منخفض', child: Text('منخفض')),
                            DropdownMenuItem(value: 'متوسط', child: Text('متوسط')),
                            DropdownMenuItem(value: 'عالي', child: Text('عالي')),
                            DropdownMenuItem(value: 'خطير', child: Text('خطير جداً')),
                          ],
                          onChanged: (value) {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () => _addNegativeBehavior(),
                        icon: const Icon(Icons.warning),
                        label: const Text('تسجيل'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(value: false, onChanged: (value) {}),
                      const Text('إرسال إشعار لولي الأمر'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // قائمة السلوك السلبي
          Expanded(
            child: _buildNegativeBehaviorList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNegativeBehaviorList() {
    return ListView.builder(
      itemCount: 8,
      itemBuilder: (context, index) {
        final behaviors = [
          'الشغب في الفصل',
          'عدم احترام المعلم',
          'السلوك العدواني',
          'الكذب',
          'عدم الانتباه',
        ];
        final severities = ['منخفض', 'متوسط', 'عالي', 'خطير'];
        final colors = [Colors.yellow, Colors.orange, Colors.red, Colors.red.shade900];
        
        final behavior = behaviors[index % behaviors.length];
        final severity = severities[index % severities.length];
        final color = colors[index % colors.length];
        
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: color,
              child: const Icon(Icons.warning, color: Colors.white),
            ),
            title: Text('الطالب ${index + 1}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(behavior),
                const SizedBox(height: 4),
                Text(
                  'تفاصيل الحادثة هنا...',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    severity,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'اليوم',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _addNegativeBehavior() {
    Get.snackbar(
      'تم',
      'تم تسجيل السلوك السلبي وسيتم إرسال إشعار لولي الأمر',
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
}

class _MorningDelayTab extends StatelessWidget {
  final BehaviorController controller;
  const _MorningDelayTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SectionHeader(
            title: 'التأخير الصباحي',
            icon: Icons.access_time,
            color: Colors.orange,
          ),
          const SizedBox(height: 16),
          
          // تسجيل تأخير صباحي
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تسجيل تأخير صباحي',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'اختر الطالب',
                            border: OutlineInputBorder(),
                          ),
                          items: List.generate(25, (index) => 
                            DropdownMenuItem(
                              value: 'student_$index',
                              child: Text('الطالب ${index + 1}'),
                            ),
                          ),
                          onChanged: (value) {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'وقت الوصول',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.access_time),
                          ),
                          readOnly: true,
                          onTap: () => _selectTime(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'سبب التأخير (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'نوع العذر',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'مقبول', child: Text('عذر مقبول')),
                            DropdownMenuItem(value: 'غير_مقبول', child: Text('عذر غير مقبول')),
                            DropdownMenuItem(value: 'بدون_عذر', child: Text('بدون عذر')),
                          ],
                          onChanged: (value) {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () => _addMorningDelay(),
                        icon: const Icon(Icons.add),
                        label: const Text('تسجيل'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // قائمة التأخير الصباحي
          Expanded(
            child: _buildMorningDelayList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMorningDelayList() {
    return ListView.builder(
      itemCount: 12,
      itemBuilder: (context, index) {
        final excuses = ['عذر مقبول', 'عذر غير مقبول', 'بدون عذر'];
        final times = ['7:45', '7:50', '8:00', '8:15'];
        final reasons = [
          'زحام المرور',
          'استيقاظ متأخر',
          'مشكلة في المواصلات',
          'ظروف أسرية',
          'بدون سبب',
        ];
        
        final excuse = excuses[index % excuses.length];
        final time = times[index % times.length];
        final reason = reasons[index % reasons.length];
        
        Color excuseColor = excuse == 'عذر مقبول' 
            ? Colors.green 
            : excuse == 'عذر غير مقبول' 
                ? Colors.orange 
                : Colors.red;
        
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.orange,
              child: const Icon(Icons.access_time, color: Colors.white),
            ),
            title: Text('الطالب ${index + 1}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('وقت الوصول: $time'),
                const SizedBox(height: 4),
                Text(
                  'السبب: $reason',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: excuseColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    excuse,
                    style: TextStyle(
                      color: excuseColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'اليوم',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _selectTime(BuildContext context) async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      // Handle time selection
    }
  }

  void _addMorningDelay() {
    Get.snackbar(
      'تم',
      'تم تسجيل التأخير الصباحي',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
  }
}

