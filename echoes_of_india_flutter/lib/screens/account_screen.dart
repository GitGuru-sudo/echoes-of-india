import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../client.dart';
import '../core/labels.dart';
import '../core/theme.dart';
import '../data/contribution.dart';
import '../data/local_cache.dart';
import '../data/moderation.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/story_card.dart';
import 'sign_in_screen.dart';
import 'story_detail_screen.dart';

/// The visitor's own corner: account, queued submissions, their stories in
/// every moderation state, and what is stored on this device.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _signingOut = false;
  bool _flushing = false;

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      ref.read(moderationDeskProvider).lock();
      await ref.read(authProvider).signOut();
      if (!mounted) return;
      ref.invalidate(mySubmissionsProvider);
      _snack('Signed out on this device.');
    } catch (error) {
      if (!mounted) return;
      _snack(friendlyError(error));
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  Future<void> _flushOutbox() async {
    if (_flushing) return;
    setState(() => _flushing = true);
    try {
      final result = await ref.read(outboxProvider.notifier).flush();
      if (!mounted) return;
      if (result.error != null) {
        _snack(result.error!);
      } else if (result.sent > 0 && result.rejected > 0) {
        _snack(
          'Sent ${result.sent} ${result.sent == 1 ? 'story' : 'stories'}; '
          '${result.rejected} need${result.rejected == 1 ? 's' : ''} attention.',
        );
      } else if (result.sent > 0) {
        ref.invalidate(mySubmissionsProvider);
        _snack(
          'Sent ${result.sent} saved ${result.sent == 1 ? 'story' : 'stories'} for review.',
        );
      } else if (result.rejected > 0) {
        _snack('Some saved stories need attention before they can be sent.');
      } else if (result.remaining == 0) {
        _snack('Nothing is waiting to send.');
      }
    } catch (error) {
      if (!mounted) return;
      _snack(friendlyError(error));
    } finally {
      if (mounted) setState(() => _flushing = false);
    }
  }

  Future<void> _retryOutboxItem(String id) async {
    await ref.read(outboxProvider.notifier).retryItem(id);
    if (!mounted) return;
    await _flushOutbox();
  }

  Future<void> _removeOutboxItem(String id) async {
    await ref.read(outboxProvider.notifier).remove(id);
    if (!mounted) return;
    _snack('Removed from this device.');
  }

  Future<void> _clearSavedStories() async {
    await ref.read(localCacheProvider).clearPublicStories();
    if (!mounted) return;
    _snack('Saved offline stories were cleared from this device.');
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authProvider).isSignedIn;
    final isWide = MediaQuery.sizeOf(context).width >= 1000;
    final publicState = ref.watch(publicStoriesProvider).valueOrNull;
    final savedName = ref.read(localCacheProvider).contributorName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: EchoPageHeader(
            title: 'You',
            subtitle: signedIn
                ? 'Your stories, queued submissions and what is stored on this device.'
                : 'Sign in to share stories and follow their review.',
            padding: EdgeInsets.fromLTRB(
              isWide ? 36 : 20,
              isWide ? 24 : 12,
              isWide ? 36 : 20,
              8,
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              isWide ? 36 : 20,
              8,
              isWide ? 36 : 20,
              44,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!signedIn)
                      _buildSignedOut()
                    else ...[
                      _buildAccountCard(savedName: savedName),
                      const SizedBox(height: 16),
                      _buildOutbox(),
                      const SizedBox(height: 16),
                      _buildMyStories(),
                    ],
                    const SizedBox(height: 16),
                    _buildOnDevice(publicState),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignedOut() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration: BoxDecoration(
        color: EchoColors.ivoryRaised,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EchoColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SignInPromptCard(
            icon: Icons.person_outline_rounded,
            title: 'Your Echoes account',
            message:
                'Browsing the map and reading stories needs no account. Sign in when you want to share a story, '
                'follow its review status, or open the review desk as a moderator.',
            onPressed: () => SignInScreen.open(
              context,
              reason:
                  'Sign in or create an account to share stories and follow their review.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard({String? savedName}) {
    ref.watch(authProvider);
    final authInfo = ref.read(clientProvider).auth.authInfo;
    final reference = authInfo?.authUserId.toString() ?? '';
    final shortRef = reference.length > 8
        ? '${reference.substring(0, 8)}…'
        : reference;
    final displayName = (savedName != null && savedName.trim().isNotEmpty)
        ? savedName.trim()
        : 'Contributor';
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      decoration: BoxDecoration(
        color: EchoColors.charcoal,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EchoColors.charcoalLine),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: EchoColors.gold.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(color: EchoColors.gold.withValues(alpha: 0.5)),
            ),
            alignment: Alignment.center,
            child: Text(
              displayName.characters.first.toUpperCase(),
              style: EchoTheme.serif(
                22,
                FontWeight.w600,
                color: EchoColors.goldBright,
                height: 1,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EchoTheme.serif(
                          21,
                          FontWeight.w600,
                          height: 1.1,
                          color: EchoColors.ivory,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: EchoColors.sage.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: EchoColors.sage.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        'Signed in',
                        style: EchoTheme.sans(
                          10.5,
                          FontWeight.w600,
                          height: 1.1,
                          color: EchoColors.sageSoft,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  shortRef.isEmpty
                      ? 'Contributor account on this device'
                      : 'Account ref $shortRef · this device only',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EchoTheme.sans(
                    12,
                    FontWeight.w400,
                    color: EchoColors.stoneOnDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _signingOut ? null : _signOut,
            style: TextButton.styleFrom(
              foregroundColor: EchoColors.goldBright,
              visualDensity: VisualDensity.compact,
            ),
            child: Text(_signingOut ? 'Signing out…' : 'Sign out'),
          ),
        ],
      ),
    );
  }

  Widget _buildOutbox() {
    final outbox = ref.watch(outboxProvider);
    final userId = ref.watch(authProvider).isSignedIn
        ? ref.read(clientProvider).auth.authInfo?.authUserId.toString()
        : null;
    final all = outbox.valueOrNull ?? const <OutboxItem>[];
    // Drafts belong to the account that wrote them; other accounts on a
    // shared device never see or send them.
    final items = [
      for (final item in all)
        if (item.belongsTo(userId)) item,
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    final sendable = items.where((item) => !item.isBlocked).length;
    return _SectionCard(
      title: 'Waiting to send',
      subtitle:
          'Saved on this device while offline. They are delivered automatically when the connection returns.',
      trailing: items.isEmpty
          ? null
          : TextButton.icon(
              onPressed: _flushing || sendable == 0 ? null : _flushOutbox,
              icon: _flushing
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined, size: 17),
              label: Text(_flushing ? 'Sending…' : 'Send now'),
            ),
      children: [
        for (final item in items) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            decoration: BoxDecoration(
              color: item.isBlocked ? EchoColors.rustSoft : EchoColors.ivory,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: item.isBlocked
                    ? EchoColors.rust.withValues(alpha: 0.35)
                    : EchoColors.line,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.submission.title,
                            style: EchoTheme.sans(
                              14,
                              FontWeight.w600,
                              height: 1.3,
                              color: EchoColors.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${item.submission.placeTitle} · saved ${timeAgo(item.savedAt)}${item.photoBytes != null ? ' · photo attached' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EchoTheme.sans(
                              12,
                              FontWeight.w400,
                              color: EchoColors.stoneDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove from device',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _removeOutboxItem(item.id),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: EchoColors.stoneDeep,
                      ),
                    ),
                  ],
                ),
                if (item.lastError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    item.lastError!,
                    style: EchoTheme.sans(
                      12.5,
                      FontWeight.w500,
                      height: 1.5,
                      color: EchoColors.rust,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextButton.icon(
                    onPressed: _flushing
                        ? null
                        : () => _retryOutboxItem(item.id),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Try sending again'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildMyStories() {
    final submissions = ref.watch(mySubmissionsProvider);
    return _SectionCard(
      title: 'Your stories',
      subtitle:
          'Pending stories are not on the public map. Approved stories appear there straight away.',
      trailing: IconButton(
        tooltip: 'Refresh your stories',
        onPressed: () => ref.invalidate(mySubmissionsProvider),
        icon: const Icon(Icons.refresh_rounded, size: 20),
      ),
      children: [
        submissions.when(
          loading: () => const LoadingState(
            message: 'Loading your stories…',
            compact: true,
          ),
          error: (error, _) => ErrorState(
            message: friendlyError(error),
            onRetry: () => ref.invalidate(mySubmissionsProvider),
            compact: true,
          ),
          data: (stories) {
            if (stories.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    const Icon(
                      Icons.auto_stories_outlined,
                      size: 30,
                      color: EchoColors.goldDeep,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You have not filed a story yet.',
                      textAlign: TextAlign.center,
                      style: EchoTheme.sans(
                        13.5,
                        FontWeight.w500,
                        color: EchoColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Share a memory, tradition or piece of local history from the Share tab.',
                      textAlign: TextAlign.center,
                      style: EchoTheme.sans(
                        12.5,
                        FontWeight.w400,
                        height: 1.45,
                        color: EchoColors.stoneDeep,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () =>
                          ref.read(homeTabProvider.notifier).state = 1,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Share a story'),
                    ),
                  ],
                ),
              );
            }
            final photoUrls =
                ref.watch(publicStoriesProvider).valueOrNull?.photoUrls ??
                const <String, String>{};
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final story in stories) ...[
                  Builder(
                    builder: (context) {
                      final key = story.photoStorageKey;
                      final url = key == null
                          ? null
                          : (photoUrls[key] ??
                                ref.watch(photoUrlProvider(key)).valueOrNull);
                      return StoryCard(
                        story: story,
                        photoUrl: url,
                        showStatus: true,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => StoryDetailScreen(story: story),
                          ),
                        ),
                      );
                    },
                  ),
                  if (story.reviewerNotes?.trim().isNotEmpty ?? false) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                      decoration: BoxDecoration(
                        color:
                            story.moderationStatus == ModerationStatus.rejected
                            ? EchoColors.rustSoft
                            : EchoColors.goldSoft.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 1),
                            child: Icon(
                              Icons.sticky_note_2_outlined,
                              size: 15,
                              color: EchoColors.goldDeep,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              'Reviewer note: ${story.reviewerNotes!.trim()}',
                              style: EchoTheme.sans(
                                12.5,
                                FontWeight.w500,
                                height: 1.45,
                                color: EchoColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildOnDevice(PublicStoriesState? publicState) {
    final count = publicState?.stories.length ?? 0;
    final fetchedAt = publicState?.fetchedAt;
    return _SectionCard(
      title: 'On this device',
      subtitle: 'What Echoes of India keeps locally — and what it never keeps.',
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(
                Icons.offline_pin_outlined,
                size: 17,
                color: EchoColors.goldDeep,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                publicState == null
                    ? 'No offline copy of the story catalog has been saved yet.'
                    : 'Offline copy: $count published ${count == 1 ? 'story' : 'stories'} saved${fetchedAt == null ? '' : ' · updated ${formatShortDate(fetchedAt)}'}. '
                          'Photos you have viewed are cached by the image loader.',
                style: EchoTheme.sans(
                  12.5,
                  FontWeight.w400,
                  height: 1.5,
                  color: EchoColors.stoneDeep,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(
                Icons.privacy_tip_outlined,
                size: 17,
                color: EchoColors.goldDeep,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Your location is used on this device only to rank nearby stories and draw the discovery circle. '
                'It is never sent to the server or saved. The review-desk passcode is never saved either.',
                style: EchoTheme.sans(
                  12.5,
                  FontWeight.w400,
                  height: 1.5,
                  color: EchoColors.stoneDeep,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: publicState == null ? null : _clearSavedStories,
            icon: const Icon(Icons.delete_sweep_outlined, size: 17),
            label: const Text('Clear saved stories'),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    this.subtitle,
    this.trailing,
    required this.children,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: EchoColors.ivoryRaised,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EchoColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: EchoTheme.serif(
                        23,
                        FontWeight.w600,
                        height: 1.1,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 5),
                      Text(
                        subtitle!,
                        style: EchoTheme.sans(
                          12.5,
                          FontWeight.w400,
                          height: 1.5,
                          color: EchoColors.stoneDeep,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
