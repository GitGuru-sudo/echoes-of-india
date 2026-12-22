import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../data/contribution.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import 'account_screen.dart';
import 'contribute_screen.dart';
import 'explore_screen.dart';
import 'review_screen.dart';
import 'sign_in_screen.dart';

const _destinations =
    <
      ({
        String label,
        String short,
        IconData icon,
        IconData activeIcon,
        String blurb,
      })
    >[
      (
        label: 'Discover',
        short: 'Discover',
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
        blurb: 'Map & nearby stories',
      ),
      (
        label: 'Share a story',
        short: 'Share',
        icon: Icons.add_circle_outline_rounded,
        activeIcon: Icons.add_circle_rounded,
        blurb: 'Contribute for review',
      ),
      (
        label: 'Review desk',
        short: 'Review',
        icon: Icons.fact_check_outlined,
        activeIcon: Icons.fact_check_rounded,
        blurb: 'Moderation queue',
      ),
      (
        label: 'You',
        short: 'You',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        blurb: 'Account & your stories',
      ),
    ];

/// Responsive application shell.
///
/// Mobile gets a bottom navigation bar with the four MVP areas; desktop gets
/// a persistent charcoal sidebar and a wider content area.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoFlushOutbox());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_autoFlushOutbox());
    }
  }

  /// Sends any stories that were saved on this device while offline, once the
  /// visitor is signed in and a connection is available.
  Future<void> _autoFlushOutbox() async {
    if (!mounted) return;
    if (!ref.read(authProvider).isSignedIn) return;
    if (!ref.read(isOnlineProvider)) return;
    final userId = ref
        .read(clientProvider)
        .auth
        .authInfo
        ?.authUserId
        .toString();
    final items = ref.read(outboxProvider).valueOrNull ?? const [];
    // Only send drafts written by the account that is signed in now.
    if (!items.any((item) => item.belongsTo(userId) && !item.isBlocked)) return;
    try {
      final result = await ref.read(outboxProvider.notifier).flush();
      if (!mounted || result.sent == 0) return;
      ref.invalidate(mySubmissionsProvider);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Sent ${result.sent} saved ${result.sent == 1 ? 'story' : 'stories'} to the review desk.',
            ),
          ),
        );
    } catch (_) {
      // Best effort: the item stays queued and can be retried from "You".
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(homeTabProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 1000;

    // When a connection returns, deliver anything waiting in the outbox.
    ref.listen<AsyncValue<List<ConnectivityResult>>>(connectivityProvider, (
      previous,
      next,
    ) {
      final nowOnline =
          next.valueOrNull?.any((r) => r != ConnectivityResult.none) ?? true;
      final wasOnline =
          previous?.valueOrNull?.any((r) => r != ConnectivityResult.none) ??
          true;
      if (nowOnline && !wasOnline) unawaited(_autoFlushOutbox());
    });

    // Signing in may unlock queued stories that were saved while signed out.
    ref.listen(authProvider, (previous, next) {
      if (next.isSignedIn && previous?.isSignedIn != true) {
        unawaited(_autoFlushOutbox());
      }
    });

    const screens = <Widget>[
      ExploreScreen(),
      ContributeScreen(),
      ReviewScreen(),
      AccountScreen(),
    ];

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            _DesktopNav(currentTab: tab),
            Expanded(
              child: ColoredBox(
                color: EchoColors.ivory,
                child: IndexedStack(index: tab, children: screens),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(index: tab, children: screens),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: EchoColors.ivoryRaised,
          indicatorColor: EchoColors.goldSoft.withValues(alpha: 0.75),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          height: 68,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => EchoTheme.sans(
              11.5,
              states.contains(WidgetState.selected)
                  ? FontWeight.w600
                  : FontWeight.w500,
              height: 1.2,
              letterSpacing: 0.2,
              color: states.contains(WidgetState.selected)
                  ? EchoColors.ink
                  : EchoColors.stoneDeep,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              size: 23,
              color: states.contains(WidgetState.selected)
                  ? EchoColors.goldDeep
                  : EchoColors.stoneDeep,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (index) =>
              ref.read(homeTabProvider.notifier).state = index,
          destinations: [
            for (final destination in _destinations)
              NavigationDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.activeIcon),
                label: destination.short,
                tooltip: destination.label,
              ),
          ],
        ),
      ),
    );
  }
}

class _DesktopNav extends ConsumerWidget {
  const _DesktopNav({required this.currentTab});

  final int currentTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authProvider).isSignedIn;
    final online = ref.watch(isOnlineProvider);
    return Container(
      width: 252,
      decoration: const BoxDecoration(
        color: EchoColors.charcoal,
        border: Border(right: BorderSide(color: EchoColors.charcoalLine)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 26, 20, 6),
              child: EchoWordmark(showTagline: true),
            ),
            const SizedBox(height: 22),
            for (var index = 0; index < _destinations.length; index++) ...[
              _SideNavItem(
                destination: _destinations[index],
                selected: currentTab == index,
                onTap: () => ref.read(homeTabProvider.notifier).state = index,
              ),
              const SizedBox(height: 4),
            ],
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                decoration: BoxDecoration(
                  color: EchoColors.charcoalSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: EchoColors.charcoalLine),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: !online
                                ? EchoColors.rust
                                : signedIn
                                ? EchoColors.goldBright
                                : EchoColors.stoneOnDark,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            !online
                                ? 'Offline — saved stories'
                                : signedIn
                                ? 'Signed in'
                                : 'Browsing as a guest',
                            style: EchoTheme.sans(
                              12.5,
                              FontWeight.w600,
                              height: 1.3,
                              color: EchoColors.ivory,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      signedIn
                          ? 'Share stories, follow their review, or open the review desk if you are a moderator.'
                          : 'Reading the map is open to everyone. Sign in when you want to share a story.',
                      style: EchoTheme.sans(
                        11.5,
                        FontWeight.w400,
                        height: 1.5,
                        color: EchoColors.stoneOnDark,
                      ),
                    ),
                    if (!signedIn) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => SignInScreen.open(context),
                          style: TextButton.styleFrom(
                            foregroundColor: EchoColors.goldBright,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                          ),
                          icon: const Icon(Icons.login_rounded, size: 16),
                          label: const Text('Sign in'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Divider(color: EchoColors.charcoalLine, height: 1),
                    const SizedBox(height: 8),
                    Text(
                      'Your location stays on this device. Place-level coordinates only.',
                      style: EchoTheme.sans(
                        11,
                        FontWeight.w400,
                        height: 1.45,
                        color: EchoColors.stoneOnDark.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final ({
    String label,
    String short,
    IconData icon,
    IconData activeIcon,
    String blurb,
  })
  destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Material(
        color: selected
            ? EchoColors.gold.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? EchoColors.gold.withValues(alpha: 0.4)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected ? destination.activeIcon : destination.icon,
                  size: 20,
                  color: selected
                      ? EchoColors.goldBright
                      : EchoColors.stoneOnDark,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.label,
                        style: EchoTheme.sans(
                          13.5,
                          selected ? FontWeight.w600 : FontWeight.w500,
                          height: 1.2,
                          color: selected
                              ? EchoColors.ivory
                              : EchoColors.stoneOnDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        destination.blurb,
                        style: EchoTheme.sans(
                          11,
                          FontWeight.w400,
                          height: 1.3,
                          color: EchoColors.stoneOnDark.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: EchoColors.goldBright,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
