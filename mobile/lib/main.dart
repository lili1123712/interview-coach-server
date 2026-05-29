import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'interview_provider.dart';
import 'screens/setup_screen.dart';
import 'screens/interview_screen.dart';
import 'screens/evaluate_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => InterviewProvider()..loadConfig(),
      child: const InterviewCoachApp(),
    ),
  );
}

class InterviewCoachApp extends StatelessWidget {
  const InterviewCoachApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Interview Coach',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF8B5CF6),       // 紫色主色调
          secondary: const Color(0xFF22D3EE),      // 青色辅助
          tertiary: const Color(0xFFF59E0B),       // 琥珀色强调
          surface: const Color(0xFF1E293B),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E293B),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InterviewProvider>();
    final inInterview = provider.isInterviewStarted;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          SetupScreen(),
          InterviewScreen(),
          EvaluateResultScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1E293B),
        indicatorColor: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) {
          if (i == 1 && !provider.isInterviewStarted) return;
          if (i == 2 && provider.latestResult == null) return;
          setState(() => _currentIndex = i);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: const Color(0xFF8B5CF6)),
            label: '准备',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.record_voice_over_outlined,
              color: inInterview ? null : const Color(0xFF475569),
            ),
            selectedIcon: Icon(Icons.record_voice_over, color: const Color(0xFF22D3EE)),
            label: '面试',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.leaderboard_outlined,
              color: provider.latestResult != null ? null : const Color(0xFF475569),
            ),
            selectedIcon: Icon(Icons.leaderboard, color: const Color(0xFFF59E0B)),
            label: '评分',
          ),
        ],
      ),
    );
  }
}
