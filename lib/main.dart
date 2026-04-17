import 'dart:async';
import 'package:flutter/material.dart';

import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'New Year Customs',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, _, _) => const HomeScreen(),
            transitionDuration: Duration.zero,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Image.asset(
        'assets/images/splash.png',
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.fill,
      ),
    );
  }
}
// ─────────────────────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _timer;
  DateTime _currentTime = DateTime.now();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _setupNotifications();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  Future<void> _setupNotifications() async {
    final service = NotificationService();
    await service.requestPermissions();
    await service.cancelAllNotifications();

    int baseId = 100;
    for (int i = 0; i < customItems.length; i++) {
      var item = customItems[i];

      DateTime before5Min = item.targetTime.subtract(
        const Duration(minutes: 5),
      );
      if (before5Min.isAfter(DateTime.now())) {
        await service.scheduleNotification(
          id: baseId + i * 2,
          title: item.title,
          body: "නැකතට තවත් විනාඩි පහයි",
          scheduledTime: before5Min,
        );
      }

      if (item.targetTime.isAfter(DateTime.now())) {
        await service.scheduleNotification(
          id: baseId + i * 2 + 1,
          title: item.title,
          body: "නැකත ලැබුවා",
          scheduledTime: item.targetTime,
        );
      }
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToAndPopupItem(int index, CustomItem item) {
    double position = index * 166.0;
    _scrollController.animateTo(
      position,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: CustomItemCard(
            item: item,
            currentTime: DateTime.now(),
            isPopup: true,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    CustomItem? nextItem;
    int nextItemIndex = -1;

    for (int i = 0; i < customItems.length; i++) {
      var item = customItems[i];
      if (item.targetTime.isAfter(_currentTime)) {
        if (nextItem == null || item.targetTime.isBefore(nextItem.targetTime)) {
          nextItem = item;
          nextItemIndex = i;
        }
      }
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              //Fixed Greeting Banner
              const GreetingSection(),

              //Fixed Countdown Banner
              GestureDetector(
                onTap: () {
                  if (nextItem != null && nextItemIndex != -1) {
                    _scrollToAndPopupItem(nextItemIndex, nextItem);
                  }
                },
                child: CountdownSection(
                  nextItem: nextItem,
                  currentTime: _currentTime,
                ),
              ),

              const SizedBox(height: 8),

              //Scrolling list of awurudu nakath
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  itemCount: customItems.length,
                  itemBuilder: (context, index) {
                    return CustomItemCard(
                      item: customItems[index],
                      currentTime: _currentTime,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GreetingSection extends StatelessWidget {
  const GreetingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 3),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/greeting.png',
        width: double.infinity,
        fit: BoxFit.contain,
      ),
    );
  }
}

class CountdownSection extends StatelessWidget {
  final CustomItem? nextItem;
  final DateTime currentTime;

  const CountdownSection({super.key, this.nextItem, required this.currentTime});

  @override
  Widget build(BuildContext context) {
    String sinhalaVal = "සියලුම නැකැත් පසුකර ඇත";
    String tamilVal = "";

    if (nextItem != null) {
      Duration diff = nextItem!.targetTime.difference(currentTime);
      int hours = diff.inHours;
      int minutes = diff.inMinutes % 60;
      int seconds = diff.inSeconds % 60;

      String a = hours.toString().padLeft(2, '0');
      String b = minutes.toString().padLeft(2, '0');
      String c = seconds.toString().padLeft(2, '0');

      sinhalaVal = "මීළඟ නැකතට තවත් ඇත්තේ : පැය $a මිනිත්තු $b තත්පර $c";
      tamilVal = "அடுத்த சுப நாள்: $a மணி $b நிமிடம் $c வினாடி";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.yellow.shade700, width: 3),
          bottom: BorderSide(color: Colors.yellow.shade700, width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Bird image
          Image.asset(
            'assets/images/bird.png',
            width: 48,
            height: 48,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    sinhalaVal,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFA51D29),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (tamilVal.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      tamilVal,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA51D29),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CustomItemCard extends StatelessWidget {
  final CustomItem item;
  final DateTime currentTime;
  final bool isPopup;

  const CustomItemCard({
    super.key,
    required this.item,
    required this.currentTime,
    this.isPopup = false,
  });

  @override
  Widget build(BuildContext context) {
    Duration diff = item.targetTime.difference(currentTime);
    bool isPassed = diff.isNegative;

    String timeStr = "";
    if (isPassed) {
      timeStr = "passed";
    } else {
      int h = diff.inHours;
      int m = diff.inMinutes % 60;
      int s = diff.inSeconds % 60;
      if (h >= 24) {
        int d = diff.inDays;
        int hRem = h % 24;
        timeStr = "${d}d ${hRem}hrs $m min";
      } else {
        timeStr =
            "${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}Min ${s.toString().padLeft(2, '0')}Sec";
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: isPopup ? 0 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image area
                SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                    ),
                    child: item.imagePath != null
                        ? Image.asset(
                            item.imagePath!,
                            fit: BoxFit.cover,
                            width: 120,
                          )
                        : Container(
                            color: const Color(0xFFF0F0F0),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image,
                                    size: 36,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    "Image\nPlaceholder",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),

                // dividing line
                Container(
                  width: 1.5,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  color: Colors.black45,
                ),

                // Item Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 16, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Timer text on the bottom right
          Positioned(
            right: 16,
            bottom: 8,
            child: Text(
              timeStr,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isPassed ? Colors.red : Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Data Model
class CustomItem {
  final String title;
  final String description;
  final String? imagePath;
  final DateTime targetTime;

  CustomItem({
    required this.title,
    required this.description,
    this.imagePath,
    required this.targetTime,
  });
}

// Nakath List
final List<CustomItem> customItems = [
  CustomItem(
    title: "නව සඳ බැලීම",
    description:
        "අභිනව චන්ද්‍ර වර්ෂය සඳහා මාර්තු මස 10 වන සිකුරාදා දින ද අභිනව සූර්ය වර්ෂය සඳහා අප්‍රේල් මස 19 වන ඉරිදා දින ද නව සඳ බැලීම මැනවි.",
    imagePath: 'assets/images/custom_1.png',
    targetTime: DateTime(2026, 4, 19, 0, 0),
  ),
  CustomItem(
    title: "පරණ අවුරුද්ද සඳහා ස්නානය",
    description:
        "අප්‍රේල් මස 13 වන සෙනසුරාදා දින ස්නානය කොට ඉෂ්ඨ දේවතා අනුස්මරණයෙහි යෙදී වාසය මැනවි.",
    imagePath: 'assets/images/custom_2.png',
    targetTime: DateTime(2026, 4, 13, 0, 0),
  ),
  CustomItem(
    title: "අලුත් අවුරුදු උදාව",
    description:
        "අප්‍රේල් මස 14 වන ඉරිදා පූර්වභාග 09.32 ට සිංහල අලුත් අවුරුද්ද උදාවෙයි.",
    imagePath: 'assets/images/custom_3.jpg',
    targetTime: DateTime(2026, 4, 14, 9, 32),
  ),
  CustomItem(
    title: "පුණ්‍ය කාලය",
    description:
        "අප්‍රේල් මස 14 වන ඉරිදා පූර්වභාග 03.56 සිට අපරභාග 03.56 දක්වා පුණ්‍ය කාලය බැවින් ඊට පළමුව ආහාර පාන ගෙන සියලු වැඩ අත්හැර ආගමික වතාවත්වල යෙදීම මැනවි.",
    imagePath: 'assets/images/custom_4.jpg',
    targetTime: DateTime(2026, 4, 14, 3, 56),
  ),
  CustomItem(
    title: "ආහාර පිසීම",
    description:
        "අප්‍රේල් මස 14 වන ඉරිදා පූර්වභාග 10.51 ට රක්ත වර්ණ වස්ත්‍රාභරණයෙන් සැරසී දකුණු දිශාව බලා ළිප් බැඳ ගිනි මොළවා... ආහාර පිළියෙළ කිරීම මැනවි.",
    imagePath: 'assets/images/custom_5.png',
    targetTime: DateTime(2026, 4, 14, 10, 51),
  ),
  CustomItem(
    title: "වැඩ ඇල්ලීම, ගනුදෙනු කිරීම හා ආහාර අනුභවය",
    description:
        "අප්‍රේල් මස 14 වන ඉරිදා අපරභාග 12.06 ට රක්ත වර්ණ වස්ත්‍රාභරණයෙන් සැරසී දකුණු දිශාව බලා වැඩ අල්ලා ගනුදෙනු කොට ආහාර අනුභව කිරීම මැනවි.",
    imagePath: 'assets/images/custom_6.png',
    targetTime: DateTime(2026, 4, 14, 15, 11),
  ),
  CustomItem(
    title: "හිසතෙල් ගෑම",
    description:
        "අප්‍රේල් මස 15 වන සඳුදා පූර්වභාග 09.09 ට... හිසතෙල් ගෑම මැනවි.",
    imagePath: 'assets/images/custom_7.png',
    targetTime: DateTime(2026, 4, 15, 9, 9),
  ),
  CustomItem(
    title: "රැකී රක්ෂා සඳහා පිටත්ව යෑම",
    description:
        "අප්‍රේල් මස 17 වන බදාදා පූර්වභාග 06.52 ට... රැකී රක්ෂා සඳහා පිටත්ව යාම මැනවි.",
    imagePath: 'assets/images/custom_8.png',
    targetTime: DateTime(2026, 4, 17, 6, 52),
  ),
];
