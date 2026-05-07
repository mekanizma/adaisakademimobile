import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_page.dart';
import '../../features/corporate/candidate_detail_page.dart';
import '../../features/corporate/company_page.dart';
import '../../features/corporate/dashboard_page.dart';
import '../../features/corporate/new_posting_page.dart';
import '../../features/corporate/operations_page.dart';
import '../../features/corporate/posting_detail_page.dart';
import '../../features/corporate/postings_page.dart';
import '../../features/individual/applications_page.dart';
import '../../features/individual/checkin_page.dart';
import '../../features/individual/home_page.dart';
import '../../features/individual/job_detail_page.dart';
import '../../features/individual/profile_page.dart';
import '../../features/individual/search_page.dart';
import '../../features/misc/not_found_page.dart';
import '../../features/onboarding/onboarding_page.dart';
import '../theme/app_colors.dart';
import '../widgets/app_shell.dart';
import '../widgets/bottom_nav.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

CustomTransitionPage<T> _fadeUpPage<T>({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondary, child) {
      const curve = Cubic(0.4, 0, 0.2, 1);
      final fade = CurvedAnimation(parent: animation, curve: curve);
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.04),
        end: Offset.zero,
      ).chain(CurveTween(curve: curve)).animate(animation);
      return FadeTransition(
        opacity: fade,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (ctx, state) =>
            _fadeUpPage(state: state, child: const OnboardingPage()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (ctx, state) =>
            _fadeUpPage(state: state, child: const LoginPage()),
      ),
      ShellRoute(
        // Shell seviyesinde ekstra animasyon uygulamayip, yalnizca icerik
        // sayfalarini animasyonladigimizda gecisler daha pürüzsüz olur.
        pageBuilder: (ctx, state, child) => NoTransitionPage(
          key: state.pageKey,
          child: AppShell(bottom: const IndividualBottomNav(), child: child),
        ),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (ctx, state) =>
                _fadeUpPage(state: state, child: const HomePage()),
          ),
          GoRoute(
            path: '/search',
            pageBuilder: (ctx, state) =>
                _fadeUpPage(state: state, child: const SearchPage()),
          ),
          GoRoute(
            path: '/applications',
            pageBuilder: (ctx, state) =>
                _fadeUpPage(state: state, child: const ApplicationsPage()),
          ),
          GoRoute(
            path: '/checkin',
            pageBuilder: (ctx, state) =>
                _fadeUpPage(state: state, child: const CheckInPage()),
          ),
        ],
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (ctx, state) => _fadeUpPage(
          state: state,
          child: const _ProfileScaffold(child: ProfilePage()),
        ),
      ),
      GoRoute(
        path: '/job/:id',
        pageBuilder: (ctx, state) => _fadeUpPage(
          state: state,
          child: JobDetailPage(id: state.pathParameters['id']!),
        ),
      ),
      ShellRoute(
        pageBuilder: (ctx, state, child) => NoTransitionPage(
          key: state.pageKey,
          child: _CorporateScaffold(child: child),
        ),
        routes: [
          GoRoute(
            path: '/corporate',
            pageBuilder: (ctx, state) =>
                _fadeUpPage(state: state, child: const DashboardPage()),
          ),
          GoRoute(
            path: '/corporate/postings',
            pageBuilder: (ctx, state) =>
                _fadeUpPage(state: state, child: const PostingsPage()),
          ),
          GoRoute(
            path: '/corporate/operations',
            pageBuilder: (ctx, state) {
              final extra = state.extra;
              final initialTab = extra is Map<String, Object?>
                  ? extra['tab'] as String?
                  : null;
              return _fadeUpPage(
                state: state,
                child: OperationsPage(initialTab: initialTab),
              );
            },
          ),
          GoRoute(
            path: '/corporate/candidates',
            redirect: (_, _) => '/corporate/operations',
          ),
          GoRoute(
            path: '/corporate/company',
            pageBuilder: (ctx, state) =>
                _fadeUpPage(state: state, child: const CompanyPage()),
          ),
        ],
      ),
      GoRoute(
        path: '/corporate/postings/new',
        pageBuilder: (ctx, state) =>
            _fadeUpPage(state: state, child: const NewPostingPage()),
      ),
      GoRoute(
        path: '/corporate/postings/:id',
        pageBuilder: (ctx, state) => _fadeUpPage(
          state: state,
          child: PostingDetailPage(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/corporate/candidates/:id',
        pageBuilder: (ctx, state) => _fadeUpPage(
          state: state,
          child: CandidateDetailPage(id: state.pathParameters['id']!),
        ),
      ),
    ],
    errorPageBuilder: (ctx, state) =>
        _fadeUpPage(state: state, child: const NotFoundPage()),
  );
});

class _ProfileScaffold extends StatelessWidget {
  const _ProfileScaffold({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AppShell(
      child: Stack(
        children: [
          child,
          Positioned(
            left: 16,
            top: 16,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  context.canPop() ? context.pop() : context.go('/home'),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.card.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.border),
                ),
                child: Icon(
                  LucideIcons.arrowLeft,
                  size: 16,
                  color: c.foreground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CorporateScaffold extends StatelessWidget {
  const _CorporateScaffold({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final pathname = GoRouterState.of(context).uri.path;
    final showFab =
        pathname == '/corporate' || pathname.startsWith('/corporate/postings');

    return AppShell(
      bottom: const CorporateBottomNav(),
      fab: showFab
          ? GestureDetector(
              onTap: () => context.push('/corporate/postings/new'),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c.accent, c.primary],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: c.accent.withValues(alpha: 0.4),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  LucideIcons.plus,
                  size: 24,
                  color: c.accentForeground,
                ),
              ),
            )
          : null,
      child: child,
    );
  }
}
