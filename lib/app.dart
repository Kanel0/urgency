import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/home_shell.dart';
import 'screens/onboarding/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class SignalApp extends StatelessWidget {
  const SignalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final onboarded = context.select<AppState, bool>((state) => state.onboarded);

    return MaterialApp(
      title: 'SIGNAL',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: onboarded ? const HomeShell() : const WelcomeScreen(),
    );
  }
}
