import 'package:material_ui/material_ui.dart';

import 'screens/explore_screen.dart';
import 'screens/my_home_screen.dart';
import 'screens/preview_screen.dart';
import 'state/home_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = HomeState();
  await state.load();
  runApp(PaintPickerApp(state: state));
}

class PaintPickerApp extends StatefulWidget {
  const PaintPickerApp({super.key, required this.state});

  final HomeState state;

  @override
  State<PaintPickerApp> createState() => _PaintPickerAppState();
}

class _PaintPickerAppState extends State<PaintPickerApp> {
  int _index = 0;

  void _openPreview() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        return MaterialApp(
          title: 'PaintPicker',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2F6A6A),
              surface: const Color(0xFFFAF8F5),
            ),
            scaffoldBackgroundColor: const Color(0xFFFAF8F5),
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0x14000000)),
              ),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFFAF8F5),
              surfaceTintColor: Colors.transparent,
              centerTitle: false,
              titleTextStyle: TextStyle(
                color: Color(0xFF26302E),
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              indicatorColor: const Color(0x1F2F6A6A),
              labelTextStyle: WidgetStateProperty.resolveWith(
                (states) => TextStyle(
                  fontSize: 12,
                  fontWeight: states.contains(WidgetState.selected)
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
          home: Scaffold(
            body: IndexedStack(
              index: _index,
              children: [
                ExploreScreen(
                  state: widget.state,
                  onOpenPreview: _openPreview,
                ),
                PreviewScreen(state: widget.state),
                MyHomeScreen(
                  state: widget.state,
                  onOpenPreview: _openPreview,
                ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (index) => setState(() => _index = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.palette_outlined),
                  selectedIcon: Icon(Icons.palette),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Preview',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'My Home',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
