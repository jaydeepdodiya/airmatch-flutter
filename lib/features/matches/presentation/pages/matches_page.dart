import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_transitions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/match_request.dart';
import '../bloc/match_bloc.dart';
import '../widgets/match_request_tile.dart';
import 'match_detail_page.dart';

class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      SlideUpFadeRoute(
        page: BlocProvider.value(
          value: context.read<MatchBloc>(),
          child: const MatchesPage(),
        ),
      ),
    );
  }

  static Route<void> route({MatchBloc? matchBloc}) {
    return SlideUpFadeRoute(
      page: Builder(builder: (context) {
        if (matchBloc != null) {
          return BlocProvider.value(
            value: matchBloc,
            child: const MatchesPage(),
          );
        }
        return BlocProvider(
          create: (_) => sl<MatchBloc>()..add(const MatchListRequested()),
          child: const MatchesPage(),
        );
      }),
    );
  }

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    if (context.read<MatchBloc>().state.status == MatchStatus.initial) {
      context.read<MatchBloc>().add(const MatchListRequested());
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthBloc>().state.user!.uid;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [AppColors.gradientStartDark, AppColors.gradientEndDark]
                      : [AppColors.gradientStart, AppColors.gradientEnd],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.paddingLg,
                    AppDimensions.paddingMd,
                    AppDimensions.paddingLg,
                    AppDimensions.paddingXs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.matchRequests,
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Connect with airport travel companions',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingMd),
                      TabBar(
                        controller: _tabController,
                        labelColor: Colors.white,
                        unselectedLabelColor:
                            Colors.white.withValues(alpha: 0.6),
                        indicatorColor: Colors.white,
                        indicatorWeight: 3,
                        dividerColor: Colors.transparent,
                        labelStyle: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        unselectedLabelStyle: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                        tabs: const [
                          Tab(text: AppStrings.tabPending),
                          Tab(text: AppStrings.tabAccepted),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        body: BlocBuilder<MatchBloc, MatchState>(
          builder: (context, state) {
            if (state.status == MatchStatus.loading &&
                state.pendingRequests.isEmpty &&
                state.acceptedRequests.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == MatchStatus.failure &&
                state.pendingRequests.isEmpty &&
                state.acceptedRequests.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline,
                        size: 48,
                        color: Theme.of(context).colorScheme.error),
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage ??
                          AppStrings.failedToLoadMatches,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text(AppStrings.retry),
                      onPressed: () => context
                          .read<MatchBloc>()
                          .add(const MatchListRequested()),
                    ),
                  ],
                ),
              );
            }

            return TabBarView(
              controller: _tabController,
              children: [
                _RequestList(
                  requests: state.pendingRequests,
                  userId: userId,
                  emptyMessage: AppStrings.noPendingMatches,
                  emptyIcon: Icons.pending_actions_rounded,
                ),
                _RequestList(
                  requests: state.acceptedRequests,
                  userId: userId,
                  emptyMessage: AppStrings.noAcceptedMatches,
                  emptyIcon: Icons.handshake_rounded,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({
    required this.requests,
    required this.userId,
    required this.emptyMessage,
    required this.emptyIcon,
  });

  final List<MatchRequest> requests;
  final String userId;
  final String emptyMessage;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async =>
            context.read<MatchBloc>().add(const MatchListRequested()),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.4,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(emptyIcon,
                          size: 36, color: AppColors.primary),
                    ),
                    const SizedBox(height: AppDimensions.paddingMd),
                    Text(
                      emptyMessage,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async =>
          context.read<MatchBloc>().add(const MatchListRequested()),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppDimensions.paddingMd),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          return AnimatedListItem(
            index: index,
            child: MatchRequestTile(
              request: requests[index],
              currentUserId: userId,
              onTap: () => MatchDetailPage.open(
                  context, request: requests[index]),
            ),
          );
        },
      ),
    );
  }
}
