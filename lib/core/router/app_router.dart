import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/login_code_screen.dart';
import '../../features/auth/presentation/login_phone_screen.dart';
import '../../features/earnings/presentation/earnings_screen.dart';
import '../../features/jobs/domain/job.dart';
import '../../features/jobs/presentation/job_chat_screen.dart';
import '../../features/jobs/presentation/job_screen.dart';
import '../../features/jobs/presentation/jobs_providers.dart';
import '../../features/jobs/presentation/jobs_screen.dart';
import '../../features/profile/presentation/documents_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/payout_account_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/update_cul_screen.dart';
import '../../features/profile/presentation/update_identity_screen.dart';
import '../../features/radar/domain/job_request.dart';
import '../../features/radar/presentation/fixed_price_screen.dart';
import '../../features/radar/presentation/quote_screen.dart';
import '../../features/radar/presentation/radar_providers.dart';
import '../../features/radar/presentation/radar_screen.dart';
import '../../features/registration/domain/registration_draft.dart';
import '../../features/registration/presentation/registration_data_screen.dart';
import '../../features/registration/presentation/registration_exam_screen.dart';
import '../../features/registration/presentation/registration_identity_screen.dart';
import '../../features/registration/presentation/registration_providers.dart';
import '../../features/registration/presentation/registration_review_screen.dart';
import '../../features/registration/presentation/registration_sunat_screen.dart';
import '../../features/registration/presentation/registration_trade_screen.dart';
import 'app_routes.dart';
import 'app_shell.dart';

/// Pasos del registro, en orden.
const _registerSteps = <(RegistrationStep, String, Widget)>[
  (RegistrationStep.data, AppRoutes.register, RegistrationDataScreen()),
  (
    RegistrationStep.identity,
    AppRoutes.registerIdentity,
    RegistrationIdentityScreen(),
  ),
  (RegistrationStep.trade, AppRoutes.registerTrade, RegistrationTradeScreen()),
  (RegistrationStep.exam, AppRoutes.registerExam, RegistrationExamScreen()),
  (RegistrationStep.sunat, AppRoutes.registerSunat, RegistrationSunatScreen()),
];

/// Pantallas del perfil, sin barra inferior.
const _profilePages = <(String, Widget)>[
  (AppRoutes.editProfile, EditProfileScreen()),
  (AppRoutes.documents, DocumentsScreen()),
  (AppRoutes.updateIdentity, UpdateIdentityScreen()),
  (AppRoutes.updateCul, UpdateCulScreen()),
  (AppRoutes.payoutAccount, PayoutAccountScreen()),
];

final appRouterProvider = Provider<GoRouter>((ref) {
  bool isPublic(String location) =>
      location.startsWith(AppRoutes.login) ||
      location.startsWith(AppRoutes.register);

  /// Sin celular verificado va al login; con un paso previo a medias, a ese.
  String? registerGuard(RegistrationStep step) {
    final draft = ref.read(registrationProvider);
    if (draft.phone.isEmpty) return AppRoutes.login;
    for (final (previous, path, _) in _registerSteps.take(step.index)) {
      if (!draft.isComplete(previous)) return path;
    }
    return null;
  }

  JobRequest? findRequest(GoRouterState state) =>
      ref.read(radarProvider).value?.byId(state.pathParameters['id']!);

  Job? findJob(GoRouterState state) =>
      ref.read(jobsProvider).value?.byId(state.pathParameters['id']!);

  StatefulShellBranch tab(String path, Widget screen) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (context, state) => screen)],
  );

  final router = GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) =>
        ref.read(sessionProvider) || isPublic(state.matchedLocation)
        ? null
        : AppRoutes.login,
    routes: [
      GoRoute(path: '/', redirect: (context, state) => AppRoutes.radar),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPhoneScreen(),
        routes: [
          GoRoute(
            path: 'codigo',
            // Sin celular no hay a quién verificar: vuelve al inicio del login.
            redirect: (context, state) =>
                ref.read(loginDraftProvider) == null ? AppRoutes.login : null,
            builder: (context, state) =>
                LoginCodeScreen(draft: ref.read(loginDraftProvider)!),
          ),
        ],
      ),
      for (final (step, path, screen) in _registerSteps)
        GoRoute(
          path: path,
          redirect: (context, state) => registerGuard(step),
          builder: (context, state) => screen,
        ),
      GoRoute(
        path: AppRoutes.registerReview,
        redirect: (context, state) =>
            ref.read(reviewProvider) == null ? AppRoutes.login : null,
        builder: (context, state) => const RegistrationReviewScreen(),
      ),
      GoRoute(
        path: '/solicitud/:id',
        // Si ya no está en el radar (otro la tomó, o se cerró), vuelve ahí.
        redirect: (context, state) =>
            findRequest(state) == null ? AppRoutes.radar : null,
        builder: (context, state) {
          final request = findRequest(state);
          if (request == null) return const SizedBox.shrink();
          return request.fixed == null
              ? QuoteScreen(request: request)
              : FixedPriceScreen(request: request);
        },
      ),
      GoRoute(
        path: '/trabajo/:id',
        redirect: (context, state) =>
            findJob(state) == null ? AppRoutes.jobs : null,
        builder: (context, state) =>
            JobScreen(id: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'chat',
            builder: (context, state) =>
                JobChatScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
      for (final (path, screen) in _profilePages)
        GoRoute(path: path, builder: (context, state) => screen),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          tab(AppRoutes.radar, const RadarScreen()),
          tab(AppRoutes.jobs, const JobsScreen()),
          tab(AppRoutes.earnings, const EarningsScreen()),
          tab(AppRoutes.profile, const ProfileScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
