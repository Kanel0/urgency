import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/signal_bottom_bar.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppState>().l10n;

    return Scaffold(
      backgroundColor: AppColors.fond,
      body: switch (_index) {
        0 => const HomeScreen(),
        1 => const HistoryScreen(),
        _ => const SettingsScreen(),
      },
      bottomNavigationBar: SignalBottomBar(
        index: _index,
        onChanged: (value) => setState(() => _index = value),
        l10n: l10n,
      ),
    );
  }
}
