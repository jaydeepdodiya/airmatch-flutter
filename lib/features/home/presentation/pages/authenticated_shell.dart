import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/di/injection.dart';
import '../../../matches/presentation/bloc/match_bloc.dart';
import '../../../matches/presentation/pages/matches_page.dart';
import '../../../trips/presentation/bloc/trip_bloc.dart';
import '../../presentation/bloc/home_bloc.dart';
import 'home_page.dart';
import 'trips_tab_page.dart';
import '../../../profile/presentation/pages/profile_tab_page.dart';

/// Authenticated app shell with bottom navigation.
///
/// **Bloc scoping:**
/// - App-scoped: [AuthBloc], [ThemeCubit]
/// - Profile gate: [ProfileBloc] (in [ProfileGatePage])
/// - This shell: [HomeBloc], [TripBloc], [MatchBloc]
/// - Route-scoped: [ChatBloc], [DestinationPickerCubit]
class AuthenticatedShell extends StatefulWidget {
  const AuthenticatedShell({super.key});

  @override
  State<AuthenticatedShell> createState() => _AuthenticatedShellState();
}

class _AuthenticatedShellState extends State<AuthenticatedShell> {
  int _currentIndex = 0;

  final _tabs = const [
    _TabItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    _TabItem(icon: Icons.flight_takeoff_outlined, activeIcon: Icons.flight_takeoff_rounded, label: 'Trips'),
    _TabItem(icon: Icons.handshake_outlined, activeIcon: Icons.handshake_rounded, label: 'Matches'),
    _TabItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<HomeBloc>()..add(const HomeStarted()),
        ),
        BlocProvider(
          create: (_) => sl<TripBloc>()..add(const TripListRequested()),
        ),
        BlocProvider(
          create: (_) => sl<MatchBloc>()..add(const MatchListRequested()),
        ),
      ],
      child: _ShellBody(
        currentIndex: _currentIndex,
        tabs: _tabs,
        onTabChanged: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class _ShellBody extends StatelessWidget {
  const _ShellBody({
    required this.currentIndex,
    required this.tabs,
    required this.onTabChanged,
  });

  final int currentIndex;
  final List<_TabItem> tabs;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: const [
          HomePage(),
          TripsTabPage(),
          MatchesPage(),
          ProfileTabPage(),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: currentIndex,
        tabs: tabs,
        onTap: onTabChanged,
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.currentIndex,
    required this.tabs,
    required this.onTap,
  });

  final int currentIndex;
  final List<_TabItem> tabs;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white10 : Colors.black12,
            width: 0.5,
          ),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(tabs.length, (i) {
              final tab = tabs[i];
              final selected = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            selected ? tab.activeIcon : tab.icon,
                            key: ValueKey(selected),
                            size: 24,
                            color: selected
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tab.label,
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: selected
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  const _TabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}
