import 'package:material_ui/material_ui.dart';

import 'screens/progress.dart';
import 'screens/study.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(SocDrillApp(store: await Store.load()));
}

class SocDrillApp extends StatelessWidget {
  const SocDrillApp({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => StoreScope(
    store: store,
    child: MaterialApp(
      title: 'SOC Drill',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      home: const Home(),
    ),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Opening the app on a new day should show what is due that day.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_tab == 0 ? 'SOC Drill' : 'Progress'),
      actions: [
        IconButton(
          tooltip: 'About',
          icon: const Icon(Icons.info_outline),
          onPressed: () => showAbout(context),
        ),
      ],
    ),
    // Not const: a resume must rebuild the tab.
    // ignore: prefer_const_constructors
    body: SafeArea(child: _tab == 0 ? StudyScreen() : ProgressScreen()),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.shield_outlined),
          label: 'Study',
        ),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Progress'),
      ],
    ),
  );
}

void showAbout(BuildContext context) => showDialog<void>(
  context: context,
  builder: (c) => AlertDialog(
    title: const Text('About SOC Drill'),
    content: const SingleChildScrollView(
      child: Text(
        'Practice reading security alerts and review core cybersecurity topics.\n\n'
        'Every alert, name and address is made up. Alerts are modelled on Wazuh, '
        'and real rule numbers and levels can differ by version. Technique names '
        'come from MITRE ATT&CK. Severity depends on the organisation, so some '
        'drills accept more than one answer.\n\n'
        'Your progress stays on this device. There is no account, no ads and no '
        'tracking.\n\n'
        'Developed by Lance Edward Dela Rosa. Independent project, not made or '
        'endorsed by Wazuh, Inc. or The MITRE Corporation.',
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close')),
    ],
  ),
);
