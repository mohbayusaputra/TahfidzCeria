import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/avatar/domain/avatar_catalog.dart';
import '../../features/avatar/presentation/screens/avatar_studio_screen.dart';
import '../../features/daily_duas/presentation/screens/daily_duas_screen.dart';
import '../../features/daily_duas/presentation/screens/dua_detail_screen.dart';
import '../../features/games/presentation/screens/games_hub_screen.dart';
import '../../features/games/presentation/screens/puzzle_ayat_screen.dart';
import '../../features/games/presentation/screens/sambung_ayat_screen.dart';
import '../../features/games/presentation/screens/tebak_surah_screen.dart';
import '../../features/gamification/presentation/screens/gamification_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/lafal_trainer/presentation/screens/lafal_trainer_screen.dart';
import '../../features/mushaf/presentation/screens/mushaf_screen.dart';
import '../../features/parent_mode/presentation/screens/parent_mode_screen.dart';
import '../../features/qibla/presentation/screens/qibla_compass_screen.dart';
import '../../features/reminder/presentation/screens/reminder_screen.dart';
import '../../features/simai/presentation/screens/simai_placeholder_screen.dart';
import '../../features/ustadz_ngaji/presentation/screens/ustadz_ngaji_screen.dart';
import '../widgets/kiblat_profile_hub_screen.dart';
import '../widgets/main_shell_scaffold.dart';

/// Provider GoRouter terpusat untuk aplikasi TahfidzCeria (Fase 1–5B).
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return MainShellScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/mushaf',
            name: 'mushaf',
            builder: (context, state) => const MushafScreen(),
          ),
          GoRoute(
            path: '/daily-duas',
            name: 'daily_duas',
            builder: (context, state) => const DailyDuasScreen(),
            routes: [
              GoRoute(
                path: ':duaId',
                name: 'dua_detail',
                builder: (context, state) => DuaDetailScreen(
                  initialDuaId: state.pathParameters['duaId'] ?? 'dua_001',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/games',
            name: 'games',
            builder: (context, state) => const GamesHubScreen(),
            routes: [
              GoRoute(
                path: 'sambung-ayat',
                name: 'game_sambung_ayat',
                builder: (context, state) {
                  final isDaily =
                      state.uri.queryParameters['daily'] == '1';
                  return SambungAyatScreen(isDailyChallenge: isDaily);
                },
              ),
              GoRoute(
                path: 'tebak-surah',
                name: 'game_tebak_surah',
                builder: (context, state) {
                  final isDaily =
                      state.uri.queryParameters['daily'] == '1';
                  return TebakSurahScreen(isDailyChallenge: isDaily);
                },
              ),
              GoRoute(
                path: 'puzzle-ayat',
                name: 'game_puzzle_ayat',
                builder: (context, state) {
                  final isDaily =
                      state.uri.queryParameters['daily'] == '1';
                  return PuzzleAyatScreen(isDailyChallenge: isDaily);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/kiblat-profil',
            name: 'kiblat_profil',
            builder: (context, state) {
              final tab = int.tryParse(
                    state.uri.queryParameters['tab'] ?? '0',
                  ) ??
                  0;
              return KiblatProfileHubScreen(initialSubTab: tab);
            },
          ),
          GoRoute(
            path: '/qibla',
            name: 'qibla',
            builder: (context, state) => const QiblaCompassScreen(),
          ),
          GoRoute(
            path: '/avatar-studio',
            name: 'avatar_studio',
            builder: (context, state) {
              final tab = state.uri.queryParameters['tab'];
              return AvatarStudioScreen(
                initialCategory: tab == 'border'
                    ? AvatarCategory.border
                    : AvatarCategory.skin,
              );
            },
          ),
          GoRoute(
            path: '/gamification',
            name: 'gamification',
            builder: (context, state) => const GamificationScreen(),
          ),
          GoRoute(
            path: '/ustadz-ngaji',
            name: 'ustadz_ngaji',
            builder: (context, state) => const UstadzNgajiScreen(),
          ),
          GoRoute(
            path: '/latihan-lafal',
            name: 'latihan_lafal',
            builder: (context, state) => const LafalTrainerScreen(),
          ),
          GoRoute(
            path: '/simai',
            name: 'simai',
            builder: (context, state) => const SimaiPlaceholderScreen(),
          ),
          GoRoute(
            path: '/reminder',
            name: 'reminder',
            builder: (context, state) => const ReminderScreen(),
          ),
          GoRoute(
            path: '/parent-mode',
            name: 'parent_mode',
            builder: (context, state) => const ParentModeScreen(),
          ),
        ],
      ),
    ],
  );
});
