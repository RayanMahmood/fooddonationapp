import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/ngo_verification_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/common/presentation/settings_screen.dart';
import '../../features/common/presentation/chat_screen.dart';
import '../../features/common/presentation/rating_screen.dart';
import '../../features/common/presentation/report_issue_screen.dart';
import '../../features/common/presentation/community_feed_screen.dart';
import '../../features/common/presentation/emergency_mode_screen.dart';
import '../../features/donor/presentation/notifications_screen.dart';

import '../../features/donor/presentation/donor_home_screen.dart';
import '../../features/donor/presentation/create_donation_screen.dart';
import '../../features/donor/presentation/donation_tracker_screen.dart';
import '../../features/donor/presentation/ngo_needs_screen.dart';
import '../../features/donor/presentation/impact_dashboard_screen.dart';
import '../../features/donor/presentation/badges_screen.dart';
import '../../features/donor/presentation/recurring_donation_screen.dart';
import '../../features/donor/presentation/receipt_screen.dart';
import '../../features/donor/presentation/favorite_ngos_screen.dart';
import '../../features/donor/presentation/map_view_screen.dart';
import '../../features/donor/presentation/donate_money_screen.dart';
import '../../features/donor/presentation/my_donations_screen.dart';
import '../../features/donor/presentation/ngo_profile_screen.dart';

import '../../features/ngo/presentation/ngo_dashboard_screen.dart';
import '../../features/ngo/presentation/request_detail_screen.dart';
import '../../features/ngo/presentation/publish_need_screen.dart';
import '../../features/ngo/presentation/inventory_screen.dart';
import '../../features/ngo/presentation/updates_posts_screen.dart';
import '../../features/ngo/presentation/fund_goal_screen.dart';
import '../../features/ngo/presentation/volunteer_mgmt_screen.dart';
import '../../features/ngo/presentation/assign_volunteer_screen.dart';
import '../../features/ngo/presentation/monthly_report_screen.dart';

import '../../features/volunteer/presentation/volunteer_home_screen.dart';
import '../../features/volunteer/presentation/pickup_detail_screen.dart';
import '../../features/volunteer/presentation/volunteer_profile_screen.dart';
import '../../features/volunteer/presentation/navigation_screen.dart';
import '../../features/volunteer/presentation/active_delivery_screen.dart';
import '../../features/volunteer/presentation/points_screen.dart';
import '../../features/volunteer/presentation/history_screen.dart';

class AuthRouterNotifier extends ChangeNotifier {
  final Ref _ref;

  AuthRouterNotifier(this._ref) {
    _ref.listen<AuthState>(
      authProvider,
      (previous, next) => notifyListeners(),
    );
  }
}

final routerNotifierProvider = Provider<AuthRouterNotifier>((ref) {
  return AuthRouterNotifier(ref);
});

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final user = authState.user;
      final isAuthRoute = state.matchedLocation == '/splash' ||
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password';

      if (user == null) {
        return isAuthRoute ? null : '/login';
      }

      if (user.role == 'ngo' &&
          user.ngoStatus == 'pending' &&
          state.matchedLocation != '/ngo-verification' &&
          state.matchedLocation != '/settings') {
        return '/ngo-verification';
      }

      if (isAuthRoute) {
        if (user.role == 'donor') return '/donor/home';
        if (user.role == 'ngo') {
          return (user.ngoStatus == 'pending') ? '/ngo-verification' : '/ngo/dashboard';
        }
        if (user.role == 'volunteer') return '/volunteer/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/ngo-verification',
        builder: (context, state) => const NgoVerificationScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),

      // Common & Cross-Role routes
      GoRoute(
        path: '/chat/:donationId',
        builder: (context, state) {
          final id = state.pathParameters['donationId'] ?? '';
          return ChatScreen(donationId: id);
        },
      ),
      GoRoute(
        path: '/rating/:donationId/:ratedUserId',
        builder: (context, state) {
          final donationId = state.pathParameters['donationId'] ?? '';
          final ratedUserId = state.pathParameters['ratedUserId'] ?? '';
          return RatingScreen(donationId: donationId, ratedUserId: ratedUserId);
        },
      ),
      GoRoute(
        path: '/report-issue/:donationId',
        builder: (context, state) {
          final id = state.pathParameters['donationId'];
          return ReportIssueScreen(donationId: id);
        },
      ),
      GoRoute(
        path: '/community-feed',
        builder: (context, state) => const CommunityFeedScreen(),
      ),
      GoRoute(
        path: '/emergency-mode',
        builder: (context, state) => const EmergencyModeScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Donor Routes
      GoRoute(
        path: '/donor/home',
        builder: (context, state) => const DonorHomeScreen(),
      ),
      GoRoute(
        path: '/donor/create-donation',
        builder: (context, state) => const CreateDonationScreen(),
      ),
      GoRoute(
        path: '/donor/tracker/:donationId',
        builder: (context, state) {
          final id = state.pathParameters['donationId'] ?? '';
          return DonationTrackerScreen(donationId: id);
        },
      ),
      GoRoute(
        path: '/donor/ngo-needs',
        builder: (context, state) => const NgoNeedsScreen(),
      ),
      GoRoute(
        path: '/donor/impact',
        builder: (context, state) => const ImpactDashboardScreen(),
      ),
      GoRoute(
        path: '/donor/badges',
        builder: (context, state) => const BadgesScreen(),
      ),
      GoRoute(
        path: '/donor/recurring',
        builder: (context, state) => const RecurringDonationScreen(),
      ),
      GoRoute(
        path: '/donor/receipt/:donationId',
        builder: (context, state) {
          final id = state.pathParameters['donationId'] ?? '';
          return ReceiptScreen(donationId: id);
        },
      ),
      GoRoute(
        path: '/donor/favorites',
        builder: (context, state) => const FavoriteNgosScreen(),
      ),
      GoRoute(
        path: '/donor/map',
        builder: (context, state) => const MapViewScreen(),
      ),
      GoRoute(
        path: '/donor/donate-money/:ngoId',
        builder: (context, state) {
          final ngoId = state.pathParameters['ngoId'] ?? '';
          return DonateMoneyScreen(ngoId: ngoId);
        },
      ),
      GoRoute(
        path: '/donor/my-donations',
        builder: (context, state) => const MyDonationsScreen(),
      ),
      GoRoute(
        path: '/donor/ngo-profile/:ngoId',
        builder: (context, state) {
          final ngoId = state.pathParameters['ngoId'] ?? '';
          return NgoProfileScreen(ngoId: ngoId);
        },
      ),

      // NGO Routes
      GoRoute(
        path: '/ngo/dashboard',
        builder: (context, state) => const NgoDashboardScreen(),
      ),
      GoRoute(
        path: '/ngo/request-detail/:donationId',
        builder: (context, state) {
          final id = state.pathParameters['donationId'] ?? '';
          return RequestDetailScreen(donationId: id);
        },
      ),
      GoRoute(
        path: '/ngo/publish-need',
        builder: (context, state) => const PublishNeedScreen(),
      ),
      GoRoute(
        path: '/ngo/inventory',
        builder: (context, state) => const InventoryScreen(),
      ),
      GoRoute(
        path: '/ngo/updates',
        builder: (context, state) => const UpdatesPostsScreen(),
      ),
      GoRoute(
        path: '/ngo/fund-goal',
        builder: (context, state) => const FundGoalScreen(),
      ),
      GoRoute(
        path: '/ngo/volunteers',
        builder: (context, state) => const VolunteerMgmtScreen(),
      ),
      GoRoute(
        path: '/ngo/assign-volunteer/:donationId',
        builder: (context, state) {
          final id = state.pathParameters['donationId'] ?? '';
          return AssignVolunteerScreen(donationId: id);
        },
      ),
      GoRoute(
        path: '/ngo/monthly-report',
        builder: (context, state) => const MonthlyReportScreen(),
      ),

      // Volunteer Routes
      GoRoute(
        path: '/volunteer/home',
        builder: (context, state) => const VolunteerHomeScreen(),
      ),
      GoRoute(
        path: '/volunteer/pickup-detail/:donationId',
        builder: (context, state) {
          final id = state.pathParameters['donationId'] ?? '';
          return PickupDetailScreen(donationId: id);
        },
      ),
      GoRoute(
        path: '/volunteer/profile',
        builder: (context, state) => const VolunteerProfileScreen(),
      ),
      GoRoute(
        path: '/volunteer/navigation/:donationId',
        builder: (context, state) {
          final id = state.pathParameters['donationId'] ?? '';
          return NavigationScreen(donationId: id);
        },
      ),
      GoRoute(
        path: '/volunteer/active-delivery/:donationId',
        builder: (context, state) {
          final id = state.pathParameters['donationId'] ?? '';
          return ActiveDeliveryScreen(donationId: id);
        },
      ),
      GoRoute(
        path: '/volunteer/points',
        builder: (context, state) => const PointsScreen(),
      ),
      GoRoute(
        path: '/volunteer/history',
        builder: (context, state) => const HistoryScreen(),
      ),
    ],
  );
});
