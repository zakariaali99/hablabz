// نقطة البداية: تحميل البيانات المحفوظة، ثم فتح الشاشة المناسبة.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/shell.dart';
import 'screens/welcome.dart';
import 'services/device.dart';
import 'services/reminders.dart';
import 'state/app_store.dart';
import 'state/storage.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'IBM Plex Sans Arabic',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final store = AppStore(
    storage: PhoneStorage(),
    device: PhoneDevice(),
    reminders: PhoneReminders(),
  );
  await store.load();
  runApp(HablabzApp(store: store));
}

class HablabzApp extends StatefulWidget {
  const HablabzApp({super.key, required this.store});
  final AppStore store;

  @override
  State<HablabzApp> createState() => _HablabzAppState();
}

class _HablabzAppState extends State<HablabzApp> {
  // عند العودة إلى التطبيق نتأكد من الحساس، فقد يكون الإذن تغيّر.
  late final _life = AppLifecycleListener(
    onResume: () {
      if (widget.store.started) widget.store.connectSensor();
    },
  );

  @override
  void initState() {
    super.initState();
    _life;
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StoreScope(
    store: widget.store,
    child: MaterialApp(
      title: 'نوض تحرك',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // نحترم حجم الخط في الهاتف، بحد أعلى حتى لا تتكسر الشاشات.
      builder: (context, child) =>
          MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child!),
      home: widget.store.started ? const Shell() : const WelcomeScreen(),
    ),
  );
}
