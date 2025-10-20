import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NationSimApp());
}

class NationSimApp extends StatelessWidget {
  const NationSimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameState()..load(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'محاكاة الأمة',
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        ),
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Roboto',
          colorSchemeSeed: Colors.green,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

// ------------------------- GAME CORE ----------------------------

class GameState extends ChangeNotifier {
  // الموارد والمؤشرات
  int month = 1;
  int year = 2025;
  double treasury = 1000; // الخزانة (مليار)
  double gdp = 5000; // الناتج المحلي (مليار)
  double approval = 60; // نسبة الرضا
  double stability = 70; // الاستقرار
  double inequality = 40; // عدم المساواة
  double environment = 65; // مؤشر البيئة
  double relations = 50; // العلاقات الدولية

  // السياسات (0 - 100)
  double taxRate = 25;
  double eduBudget = 20;
  double healthBudget = 20;
  double securityBudget = 20;
  double subsidies = 15;
  double envRegulation = 30;

  String? pendingEvent; // حدث عشوائي للنص

  Timer? _timer;
  bool isRunning = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    month = prefs.getInt('month') ?? month;
    year = prefs.getInt('year') ?? year;
    treasury = prefs.getDouble('treasury') ?? treasury;
    gdp = prefs.getDouble('gdp') ?? gdp;
    approval = prefs.getDouble('approval') ?? approval;
    stability = prefs.getDouble('stability') ?? stability;
    inequality = prefs.getDouble('inequality') ?? inequality;
    environment = prefs.getDouble('environment') ?? environment;
    relations = prefs.getDouble('relations') ?? relations;
    taxRate = prefs.getDouble('taxRate') ?? taxRate;
    eduBudget = prefs.getDouble('eduBudget') ?? eduBudget;
    healthBudget = prefs.getDouble('healthBudget') ?? healthBudget;
    securityBudget = prefs.getDouble('securityBudget') ?? securityBudget;
    subsidies = prefs.getDouble('subsidies') ?? subsidies;
    envRegulation = prefs.getDouble('envRegulation') ?? envRegulation;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('month', month);
    await prefs.setInt('year', year);
    await prefs.setDouble('treasury', treasury);
    await prefs.setDouble('gdp', gdp);
    await prefs.setDouble('approval', approval);
    await prefs.setDouble('stability', stability);
    await prefs.setDouble('inequality', inequality);
    await prefs.setDouble('environment', environment);
    await prefs.setDouble('relations', relations);
    await prefs.setDouble('taxRate', taxRate);
    await prefs.setDouble('eduBudget', eduBudget);
    await prefs.setDouble('healthBudget', healthBudget);
    await prefs.setDouble('securityBudget', securityBudget);
    await prefs.setDouble('subsidies', subsidies);
    await prefs.setDouble('envRegulation', envRegulation);
  }

  void toggleRun() {
    isRunning = !isRunning;
    _timer?.cancel();
    if (isRunning) {
      _timer = Timer.periodic(const Duration(seconds: 2), (_) => nextTurn());
    }
    notifyListeners();
  }

  void nextTurn() {
    // تحديث زمني
    month++;
    if (month > 12) {
      month = 1;
      year++;
    }

    // اقتصاد بسيط
    final policySpend = (eduBudget + healthBudget + securityBudget + subsidies) * 5; // إنفاق تقريبي
    final taxIncome = gdp * (taxRate / 100) * 0.08; // فعالية التحصيل
    treasury += taxIncome - policySpend;

    // نمو الناتج المحلي
    final eduBoost = (eduBudget - 20) * 0.02;
    final healthBoost = (healthBudget - 20) * 0.015;
    final secPenalty = (securityBudget - 25) * 0.01;
    final envPenalty = (envRegulation < 20) ? 0.01 : 0.0;
    final growth = 0.01 + eduBoost + healthBoost - secPenalty - envPenalty;
    gdp *= (1 + growth.clamp(-0.05, 0.07));

    // مؤشرات اجتماعية
    inequality += (taxRate < 20 ? 0.6 : -0.2) + (subsidies > 20 ? -0.2 : 0.2);
    inequality = inequality.clamp(10, 90);
    environment += (envRegulation > 40 ? 0.5 : -0.5);
    environment = environment.clamp(0, 100);
    stability += (securityBudget > 25 ? 0.3 : -0.4) + (inequality > 60 ? -0.3 : 0.1);
    stability = stability.clamp(0, 100);

    // رضا المواطنين
    approval += (treasury < 0 ? -1.2 : 0.4) + (inequality > 60 ? -0.8 : 0.2) + (gdpGrowthRate() > 0.02 ? 0.5 : -0.2);
    approval = approval.clamp(0, 100);

    // علاقات دولية بسيطة
    relations += (envRegulation > 50 ? 0.2 : 0) + (stability < 40 ? -0.3 : 0.1);
    relations = relations.clamp(0, 100);

    // أحداث عشوائية خفيفة
    if (DateTime.now().millisecond % 5 == 0) {
      final events = [
        'احتجاجات على غلاء المعيشة',
        'منحة تنموية من دولة صديقة',
        'موجة حر أثرت على الزراعة',
        'طفرة في صادرات التقنية',
        'فضيحة فساد محدودة'
      ];
      pendingEvent = (events..shuffle()).first;
      applyEvent(pendingEvent!);
    } else {
      pendingEvent = null;
    }

    save();
    notifyListeners();
  }

  double gdpGrowthRate() {
    // تقدير تقريبي بناءً على القيم
    return (eduBudget + healthBudget) / 200 * 0.03 + (relations / 100) * 0.01 - (inequality / 100) * 0.02;
  }

  void applyEvent(String eventName) {
    switch (eventName) {
      case 'احتجاجات على غلاء المعيشة':
        stability -= 5; approval -= 4;
        break;
      case 'منحة تنموية من دولة صديقة':
        treasury += 150; relations += 4;
        break;
      case 'موجة حر أثرت على الزراعة':
        gdp *= 0.995; environment -= 3;
        break;
      case 'طفرة في صادرات التقنية':
        gdp *= 1.01; treasury += 80; approval += 2;
        break;
      case 'فضيحة فساد محدودة':
        approval -= 6; stability -= 2;
        break;
    }
  }

  void reset() {
    month = 1; year = 2025; treasury = 1000; gdp = 5000;
    approval = 60; stability = 70; inequality = 40; environment = 65; relations = 50;
    taxRate = 25; eduBudget = 20; healthBudget = 20; securityBudget = 20; subsidies = 15; envRegulation = 30;
    save(); notifyListeners();
  }
}

// ------------------------- UI ----------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('محاكاة الأمة'),
        actions: [
          IconButton(onPressed: gs.toggleRun, icon: Icon(gs.isRunning ? Icons.pause : Icons.play_arrow)),
          IconButton(onPressed: () => context.read<GameState>().reset(), icon: const Icon(Icons.restore)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Header(year: gs.year, month: gs.month),
          const SizedBox(height: 12),
          MetricsGrid(gs: gs),
          const SizedBox(height: 12),
          if (gs.pendingEvent != null) EventCard(text: gs.pendingEvent!),
          const SizedBox(height: 12),
          PolicyCard(title: 'الضرائب (%)', value: gs.taxRate, onChanged: (v) => context.read<GameState>().taxRate = v),
          PolicyCard(title: 'التعليم (%)', value: gs.eduBudget, onChanged: (v) => context.read<GameState>().eduBudget = v),
          PolicyCard(title: 'الصحة (%)', value: gs.healthBudget, onChanged: (v) => context.read<GameState>().healthBudget = v),
          PolicyCard(title: 'الأمن (%)', value: gs.securityBudget, onChanged: (v) => context.read<GameState>().securityBudget = v),
          PolicyCard(title: 'الدعم الاجتماعي (%)', value: gs.subsidies, onChanged: (v) => context.read<GameState>().subsidies = v),
          PolicyCard(title: 'تنظيمات البيئة (%)', value: gs.envRegulation, onChanged: (v) => context.read<GameState>().envRegulation = v),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => context.read<GameState>().nextTurn(),
            child: const Text('تنفيذ شهر واحد'),
          ),
          const SizedBox(height: 24),
          const TipsBox(),
        ],
      ),
    );
  }
}

class Header extends StatelessWidget {
  final int year; final int month;
  const Header({super.key, required this.year, required this.month});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('التاريخ: شهر $month، $year', style: Theme.of(context).textTheme.titleMedium),
            const Text('اختر سياساتك بحكمة 🎯'),
          ],
        ),
      ),
    );
  }
}

class MetricsGrid extends StatelessWidget {
  final GameState gs;
  const MetricsGrid({super.key, required this.gs});
  @override
  Widget build(BuildContext context) {
    TextStyle s = Theme.of(context).textTheme.bodyMedium!;
    Widget tile(String label, String value, IconData icon) => Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: s)),
            Text(value, style: s.copyWith(fontWeight: FontWeight.bold))
          ],
        ),
      ),
    );
    return Column(
      children: [
        tile('الخزانة (مليار)', gs.treasury.toStringAsFixed(1), Icons.account_balance),
        tile('الناتج المحلي (مليار)', gs.gdp.toStringAsFixed(1), Icons.trending_up),
        tile('الرضا الشعبي', '${gs.approval.toStringAsFixed(0)}%', Icons.thumb_up),
        tile('الاستقرار', '${gs.stability.toStringAsFixed(0)}%', Icons.shield_moon),
        tile('عدم المساواة', '${gs.inequality.toStringAsFixed(0)}%', Icons.scale),
        tile('البيئة', '${gs.environment.toStringAsFixed(0)}%', Icons.park),
        tile('العلاقات الدولية', '${gs.relations.toStringAsFixed(0)}%', Icons.public),
      ],
    );
  }
}

class PolicyCard extends StatefulWidget {
  final String title;
  final double value;
  final ValueChanged<double> onChanged;
  const PolicyCard({super.key, required this.title, required this.value, required this.onChanged});

  @override
  State<PolicyCard> createState() => _PolicyCardState();
}

class _PolicyCardState extends State<PolicyCard> {
  late double _val;
  @override
  void initState() {
    super.initState();
    _val = widget.value;
  }
  @override
  void didUpdateWidget(covariant PolicyCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _val = widget.value;
  }
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: _val,
              min: 0, max: 100, divisions: 20,
              label: _val.toStringAsFixed(0),
              onChanged: (v) => setState(() => _val = v),
              onChangeEnd: (v) {
                widget.onChanged(v);
                context.read<GameState>().save();
                context.read<GameState>().notifyListeners();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class EventCard extends StatelessWidget {
  final String text;
  const EventCard({super.key, required this.text});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.campaign),
            const SizedBox(width: 8),
            Expanded(child: Text('حدث: $text')),
          ],
        ),
      ),
    );
  }
}

class TipsBox extends StatelessWidget {
  const TipsBox({super.key});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('نصائح سريعة', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('• زيادة التعليم والصحة ترفع النمو على المدى المتوسط.'),
            Text('• الضرائب المنخفضة قد تزيد عدم المساواة.'),
            Text('• الاستقرار ضروري لجذب الاستثمار.'),
            Text('• البيئة الجيدة قد تحسن العلاقات الدولية.'),
          ],
        ),
      ),
    );
  }
}
