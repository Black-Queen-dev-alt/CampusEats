import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_eats_mobile/app/di/injection.dart';
import 'package:campus_eats_mobile/app/router/app_shell.dart';
import 'package:campus_eats_mobile/app/router/go_router_refresh_stream.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/dashboard_cubit.dart';
import 'package:campus_eats_mobile/features/admin/presentation/pages/admin_dashboard_page.dart';
import 'package:campus_eats_mobile/features/admin/presentation/pages/admin_page.dart';
import 'package:campus_eats_mobile/features/auth/domain/user.dart';
import 'package:campus_eats_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_eats_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:campus_eats_mobile/features/auth/presentation/pages/register_page.dart';
import 'package:campus_eats_mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:campus_eats_mobile/features/auth/presentation/pages/welcome_page.dart';
import 'package:campus_eats_mobile/features/cart/presentation/pages/cart_page.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/pages/kitchen_page.dart';
import 'package:campus_eats_mobile/features/menu/presentation/pages/dish_detail_page.dart';
import 'package:campus_eats_mobile/features/menu/presentation/pages/menu_page.dart';
import 'package:campus_eats_mobile/features/orders/presentation/pages/checkout_page.dart';
import 'package:campus_eats_mobile/features/orders/presentation/pages/orders_page.dart';
import 'package:campus_eats_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:campus_eats_mobile/features/time_slots/domain/time_slot.dart';
import 'package:campus_eats_mobile/features/time_slots/presentation/pages/slot_picker_page.dart';

class AppRouter {
  static const _publicRoutes = {'/welcome', '/login', '/register'};

  static List<String> _allowedPrefixes(UserRole role) => switch (role) {
    UserRole.etudiant => ['/menu', '/cart', '/orders', '/profile'],
    UserRole.personnel => ['/kitchen', '/personnel/profile'],
    UserRole.admin => ['/admin'],
  };

  static String homeFor(UserRole role) => switch (role) {
    UserRole.etudiant => '/menu',
    UserRole.personnel => '/kitchen',
    UserRole.admin => '/admin',
  };

  static String? redirect(AuthState auth, String location) {
    if (auth is AuthInitial) {
      return location == '/splash' ? null : '/splash';
    }

    if (auth is! Authenticated) {
      return _publicRoutes.contains(location) ? null : '/welcome';
    }

    final role = auth.user.role;
    final home = homeFor(role);

    if (location == '/splash' || _publicRoutes.contains(location)) {
      return home;
    }

    final allowed = _allowedPrefixes(role).any(location.startsWith);
    return allowed ? null : home;
  }

  static GoRouter create(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) =>
          redirect(authBloc.state, state.matchedLocation),
      routes: [
        GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
        GoRoute(path: '/welcome', builder: (_, __) => const WelcomePage()),
        GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
        GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
        GoRoute(
          path: '/admin/menus',
          redirect: (_, __) => '/admin/manage?tab=1',
        ),
        GoRoute(
          path: '/admin/orders',
          redirect: (_, __) => '/admin/manage?tab=4',
        ),

        // ESPACE ÉTUDIANT
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AppShell(
            navigationShell: shell,
            destinations: AppShell.studentDestinations,
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/menu', builder: (_, __) => const MenuPage()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/orders',
                  builder: (_, __) => const OrdersPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (_, __) => const ProfilePage(),
                ),
              ],
            ),
          ],
        ),

        GoRoute(
          path: '/menu/dishes/:dishId',
          builder: (context, state) {
            final extra = state.extra;
            if (extra is DishDetailArgs) {
              return DishDetailPage(args: extra);
            }

            return Scaffold(
              appBar: AppBar(title: const Text('Plat introuvable')),
              body: const Center(
                child: Text('Ouvrez le détail depuis le menu du jour.'),
              ),
            );
          },
        ),

        GoRoute(path: '/cart', builder: (_, __) => const CartPage()),
        GoRoute(
          path: '/orders/checkout/slots',
          builder: (_, __) => const SlotPickerPage(),
        ),
        GoRoute(
          path: '/orders/checkout',
          builder: (_, state) {
            final extra = state.extra;
            if (extra is TimeSlot) {
              return CheckoutPage(slot: extra);
            }
            return const SlotPickerPage();
          },
        ),
        GoRoute(
          path: '/orders/:id',
          builder: (_, state) =>
              OrderDetailPage(orderId: state.pathParameters['id'] ?? ''),
        ),

        // ESPACE PERSONNEL
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AppShell(
            navigationShell: shell,
            destinations: AppShell.personnelDestinations,
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/kitchen',
                  builder: (_, __) => const KitchenPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/personnel/profile',
                  builder: (_, __) => const ProfilePage(),
                ),
              ],
            ),
          ],
        ),

        // ESPACE ADMINISTRATEUR
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AppShell(
            navigationShell: shell,
            destinations: AppShell.adminDestinations,
            onDestinationSelected: (index) {
              if (index == 0) getIt<DashboardCubit>().refresh();
            },
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin',
                  builder: (_, __) => const AdminDashboardPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/manage',
                  builder: (_, state) => AdminPage(
                    initialTabIndex:
                        int.tryParse(state.uri.queryParameters['tab'] ?? '') ??
                        0,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/settings',
                  builder: (_, __) => const ProfilePage(title: 'Paramètres'),
                ),
              ],
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Text(state.error?.toString() ?? 'Page introuvable'),
        ),
      ),
    );
  }
}
