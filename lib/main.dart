import 'package:material_ui/material_ui.dart';

import 'browse_screen.dart';
import 'detail_screen.dart';
import 'home_screen.dart';
import 'models.dart';
import 'report_screen.dart';
import 'staff_screen.dart';
import 'store.dart';

// Development note: AI tools (Antigravity/Gemini) were used to assist in
// scaffolding, debugging, and code suggestions during the development of this project,
// as disclosed per the course guidelines (Section E).

/// Entry point of the Campus Lost & Found app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final LostFoundStore store = await LostFoundStore.open();
  runApp(CampusLostAndFoundApp(store: store));
}

class CampusLostAndFoundApp extends StatelessWidget {
  const CampusLostAndFoundApp({super.key, required this.store});

  final LostFoundStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Lost & Found',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      home: PortalShell(store: store),
    );
  }
}

class PortalShell extends StatefulWidget {
  const PortalShell({super.key, required this.store});
  final LostFoundStore store;

  @override
  State<PortalShell> createState() => _PortalShellState();
}

class _PortalShellState extends State<PortalShell> {
  int _tab = 1; // Opens on Found Items portal just like the Figma wireframe.

  void _openItem(FoundItem item) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext _) =>
            DetailScreen(itemId: item.id, store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, Widget? _) {
        final List<Widget> screens = <Widget>[
          HomeScreen(
            store: widget.store,
            onBrowse: () => setState(() => _tab = 1),
            onReport: () => setState(() => _tab = 2),
            onStaff: () => setState(() => _tab = 3),
            onOpenItem: _openItem,
          ),
          BrowseScreen(store: widget.store, onOpenItem: _openItem),
          ReportScreen(
            store: widget.store,
            onSaved: () => setState(() => _tab = 1),
          ),
          StaffScreen(store: widget.store, onOpenItem: _openItem),
        ];

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            titleSpacing: 16,
            title: Row(
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'L&F',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Campus Lost & Found',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'STUDENT PORTAL',
                      style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ],
            ),
            actions: <Widget>[
              Center(
                child: Text(
                  widget.store.isStaff ? 'Staff View' : 'Public View',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: OutlinedButton(
                  onPressed: () => setState(() => _tab = 3),
                  child: Text(widget.store.isStaff ? 'Staff Panel' : 'Log In'),
                ),
              ),
            ],
          ),
          body: screens[_tab],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (int i) => setState(() => _tab = i),
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.search_outlined),
                selectedIcon: Icon(Icons.search),
                label: 'Found Items',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_box_outlined),
                selectedIcon: Icon(Icons.add_box),
                label: 'Log Item',
              ),
              NavigationDestination(
                icon: Icon(Icons.admin_panel_settings_outlined),
                selectedIcon: Icon(Icons.admin_panel_settings),
                label: 'Staff',
              ),
            ],
          ),
        );
      },
    );
  }
}
