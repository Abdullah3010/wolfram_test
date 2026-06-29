import 'package:flutter/material.dart';
import '../models/service_models.dart';
import 'full_results_screen.dart';
import 'service_screens.dart';

/// The eight Wolfram|Alpha services as home-screen tiles.
const List<ServiceInfo> kServices = [
  ServiceInfo(
      id: 'full', nameAr: 'النتائج الكاملة', nameEn: 'Full Results',
      descAr: 'كل ما يعرفه Wolfram: نص وصور وخطوات الحل',
      icon: Icons.dashboard_customize, color: Colors.teal),
  ServiceInfo(
      id: 'llm', nameAr: 'واجهة الذكاء الاصطناعي', nameEn: 'LLM API',
      descAr: 'ملخّص نصي مختصر مع روابط صور',
      icon: Icons.smart_toy, color: Colors.indigo),
  ServiceInfo(
      id: 'simple', nameAr: 'الصورة المبسّطة', nameEn: 'Simple',
      descAr: 'صورة واحدة لصفحة النتيجة (رسوم ومعادلات)',
      icon: Icons.image, color: Colors.orange),
  ServiceInfo(
      id: 'short', nameAr: 'إجابات قصيرة', nameEn: 'Short Answers',
      descAr: 'سطر واحد بالإجابة المباشرة',
      icon: Icons.short_text, color: Colors.green),
  ServiceInfo(
      id: 'spoken', nameAr: 'نتائج منطوقة', nameEn: 'Spoken Results',
      descAr: 'جملة كاملة + زر نطق صوتي',
      icon: Icons.record_voice_over, color: Colors.purple),
  ServiceInfo(
      id: 'recognizer', nameAr: 'مُصنّف الطلبات', nameEn: 'Query Recognizer',
      descAr: 'هل يستطيع Wolfram الإجابة؟ + التصنيف والثقة',
      icon: Icons.checklist, color: Colors.blue),
  ServiceInfo(
      id: 'summary', nameAr: 'صناديق الملخّص', nameEn: 'Summary Boxes',
      descAr: 'بطاقة حقائق منسّقة عن كيان معروف',
      icon: Icons.article, color: Colors.brown),
  ServiceInfo(
      id: 'calculator', nameAr: 'الحاسبات الفورية', nameEn: 'Instant Calculators',
      descAr: 'نموذج تفاعلي يحسب صيغة (مثال: مصفوفة RAID)',
      icon: Icons.calculate, color: Colors.redAccent),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _screenFor(String id) {
    switch (id) {
      case 'full':
        return const FullResultsScreen();
      case 'llm':
        return const LlmScreen();
      case 'simple':
        return const SimpleScreen();
      case 'short':
        return const ShortAnswersScreen();
      case 'spoken':
        return const SpokenScreen();
      case 'recognizer':
        return const RecognizerScreen();
      case 'summary':
        return const SummaryScreen();
      case 'calculator':
        return const CalculatorScreen();
      default:
        return const FullResultsScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('واجهات Wolfram|Alpha'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(22),
          child: Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('ثماني خدمات — اضغط أي بطاقة',
                style: TextStyle(fontSize: 12)),
          ),
        ),
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(12),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.92,
        children: [
          for (final s in kServices)
            _ServiceTile(
              info: s,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => _screenFor(s.id)),
              ),
            ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final ServiceInfo info;
  final VoidCallback onTap;
  const _ServiceTile({required this.info, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: info.color.withValues(alpha: 0.18),
                foregroundColor: info.color,
                child: Icon(info.icon),
              ),
              const Spacer(),
              Text(info.nameAr,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Text(info.nameEn,
                  style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.outline)),
              const SizedBox(height: 6),
              Text(info.descAr,
                  style: const TextStyle(fontSize: 12),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
