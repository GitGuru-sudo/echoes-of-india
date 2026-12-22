import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/labels.dart';
import '../core/theme.dart';
import '../data/moderation.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/story_card.dart';
import 'sign_in_screen.dart';

/// Feature 4 — the editorial review desk.
///
/// Moderation endpoints are protected on the server: a signed-in user and the
/// review-desk passcode are both required. The passcode is typed by the
/// moderator, checked by the server, and kept only in memory for this session.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  final TextEditingController _passcodeController = TextEditingController();
  bool _unlocking = false;
  String? _unlockError;
  int? _busyStoryId;

  @override
  void dispose() {
    _passcodeController.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    if (_unlocking) return;
    final passcode = _passcodeController.text.trim();
    if (passcode.isEmpty) {
      setState(() => _unlockError = 'Enter the review-desk passcode.');
      return;
    }
    setState(() {
      _unlocking = true;
      _unlockError = null;
    });
    try {
      await ref.read(moderationDeskProvider).unlock(passcode);
      if (!mounted) return;
      _passcodeController.clear();
      setState(() => _unlocking = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _unlocking = false;
        _unlockError = friendlyError(error);
      });
    }
  }

  void _lock() {
    ref.read(moderationDeskProvider).lock();
    _passcodeController.clear();
    setState(() {
      _unlockError = null;
      _busyStoryId = null;
    });
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _decide(Story story, {required bool approve}) async {
    if (_busyStoryId != null || story.id == null) return;
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _DecisionDialog(story: story, approve: approve),
    );
    if (note == null || !mounted) return;
    final trimmed = note.trim().isEmpty ? null : note.trim();
    setState(() => _busyStoryId = story.id);
    final desk = ref.read(moderationDeskProvider);
    try {
      if (approve) {
        await desk.approve(story.id!, note: trimmed);
        if (!mounted) return;
        _snack(
          'Approved — “${story.title}” is now live on the public map. '
          'Approval is a publishing decision, not factual verification.',
        );
      } else {
        await desk.reject(story.id!, note: trimmed);
        if (!mounted) return;
        _snack('Rejected — “${story.title}” is held back from the public map.');
      }
    } catch (error) {
      if (!mounted) return;
      _snack(friendlyError(error));
    } finally {
      if (mounted) setState(() => _busyStoryId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authProvider).isSignedIn;
    final isWide = MediaQuery.sizeOf(context).width >= 1000;

    if (!signedIn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SafeArea(
            bottom: false,
            child: EchoPageHeader(
              title: 'Review desk',
              subtitle:
                  'Editorial moderation for submitted stories. Access is controlled on the server.',
            ),
          ),
          Expanded(
            child: SignInPromptCard(
              icon: Icons.shield_outlined,
              title: 'Moderator sign-in required',
              message:
                  'The review desk needs a signed-in moderator account and the review-desk passcode. '
                  'Both are checked by the server on every moderation request — nothing secret is stored in this app.',
              onPressed: () => SignInScreen.open(
                context,
                reason:
                    'Sign in with a moderator account to open the review desk.',
              ),
            ),
          ),
        ],
      );
    }

    final passcode = ref.watch(moderationPasscodeProvider);
    if (passcode == null || passcode.isEmpty) {
      return _buildLocked(isWide);
    }
    return _buildDesk(isWide);
  }

  // --- Locked -------------------------------------------------------------

  Widget _buildLocked(bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: EchoPageHeader(
            title: 'Review desk',
            subtitle: 'Unlock with the review-desk passcode to work the queue.',
            padding: EdgeInsets.fromLTRB(
              isWide ? 36 : 20,
              isWide ? 24 : 12,
              20,
              8,
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              isWide ? 36 : 20,
              12,
              isWide ? 36 : 20,
              40,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                  decoration: BoxDecoration(
                    color: EchoColors.ivoryRaised,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: EchoColors.line),
                    boxShadow: [
                      BoxShadow(
                        color: EchoColors.ink.withValues(alpha: 0.08),
                        blurRadius: 26,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            color: EchoColors.charcoal,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lock_outline_rounded,
                            color: EchoColors.goldBright,
                            size: 27,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Open the review desk',
                        textAlign: TextAlign.center,
                        style: EchoTheme.serif(
                          27,
                          FontWeight.w600,
                          height: 1.08,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'The passcode is verified by the server and kept in memory only for this session. '
                        'It is never saved on this device or bundled in the app. In local development it is the '
                        'moderatorPasscode value in the server config.',
                        textAlign: TextAlign.center,
                        style: EchoTheme.sans(
                          13,
                          FontWeight.w400,
                          height: 1.55,
                          color: EchoColors.stoneDeep,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: _passcodeController,
                        obscureText: true,
                        enabled: !_unlocking,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _unlock(),
                        style: EchoTheme.sans(14.5, FontWeight.w500),
                        decoration: InputDecoration(
                          labelText: 'Review-desk passcode',
                          prefixIcon: const Icon(
                            Icons.key_outlined,
                            size: 19,
                            color: EchoColors.stoneDeep,
                          ),
                          errorText: _unlockError,
                          errorMaxLines: 3,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: _unlocking ? null : _unlock,
                        icon: _unlocking
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: EchoColors.ivory,
                                ),
                              )
                            : const Icon(Icons.lock_open_rounded, size: 18),
                        label: Text(
                          _unlocking ? 'Checking with the server…' : 'Unlock',
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 1),
                            child: Icon(
                              Icons.security_rounded,
                              size: 15,
                              color: EchoColors.goldDeep,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Repeated wrong passcodes are rate-limited per account. '
                              'Stories without an established permission basis can never be approved.',
                              style: EchoTheme.sans(
                                12,
                                FontWeight.w400,
                                height: 1.5,
                                color: EchoColors.stoneDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- Unlocked desk ------------------------------------------------------

  Widget _buildDesk(bool isWide) {
    final tab = ref.watch(moderationTabProvider);
    final queue = ref.watch(moderationQueueProvider(tab));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EchoPageHeader(
                title: 'Review desk',
                subtitle:
                    'Inspect the narrative, photograph, source and permission declaration before deciding.',
                padding: EdgeInsets.fromLTRB(
                  isWide ? 36 : 20,
                  isWide ? 24 : 12,
                  isWide ? 20 : 12,
                  8,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Refresh queue',
                      onPressed: () =>
                          ref.invalidate(moderationQueueProvider(tab)),
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    TextButton.icon(
                      onPressed: _lock,
                      icon: const Icon(Icons.lock_outline_rounded, size: 17),
                      label: const Text('Lock'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isWide ? 36 : 20),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: EchoColors.paper.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: EchoColors.line),
                  ),
                  child: Row(
                    children: [
                      for (final status in const [
                        ModerationStatus.pending,
                        ModerationStatus.approved,
                        ModerationStatus.rejected,
                      ])
                        Expanded(
                          child: _DeskTab(
                            status: status,
                            selected: tab == status,
                            onTap: () =>
                                ref.read(moderationTabProvider.notifier).state =
                                    status,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        Expanded(
          child: _buildQueue(queue, tab, isWide),
        ),
      ],
    );
  }

  Widget _buildQueue(
    AsyncValue<List<Story>> queue,
    ModerationStatus tab,
    bool isWide,
  ) {
    final items = queue.valueOrNull;
    if (items == null) {
      if (queue.hasError) {
        return ErrorState(
          title: 'The queue could not be loaded',
          message: friendlyError(queue.error!),
          onRetry: () => ref.invalidate(moderationQueueProvider(tab)),
        );
      }
      return const LoadingState(message: 'Opening the review queue…');
    }
    if (items.isEmpty) {
      return EmptyState(
        icon: switch (tab) {
          ModerationStatus.pending => Icons.inbox_outlined,
          ModerationStatus.approved => Icons.verified_outlined,
          ModerationStatus.rejected => Icons.block_outlined,
        },
        title: switch (tab) {
          ModerationStatus.pending => 'Nothing waiting for review',
          ModerationStatus.approved => 'No approved stories yet',
          ModerationStatus.rejected => 'No rejected stories',
        },
        message: switch (tab) {
          ModerationStatus.pending =>
            'New community submissions arrive here as Pending. They stay off the public map until you approve them.',
          ModerationStatus.approved =>
            'Stories you approve appear on the public map straight away and are listed here.',
          ModerationStatus.rejected =>
            'Stories held back from the public map stay here so the decision and note remain visible.',
        },
      );
    }
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(moderationQueueProvider(tab)),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          isWide ? 36 : 20,
          8,
          isWide ? 36 : 20,
          40,
        ),
        itemCount: items.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Text(
              '${items.length} ${items.length == 1 ? 'story' : 'stories'} · ${moderationShort(tab).toLowerCase()}',
              style: EchoTheme.sans(
                12.5,
                FontWeight.w500,
                color: EchoColors.stoneDeep,
              ),
            );
          }
          final story = items[index - 1];
          return _QueueCard(
            key: ValueKey(story.id),
            story: story,
            busy: _busyStoryId != null,
            deciding: _busyStoryId == story.id,
            onApprove: () => _decide(story, approve: true),
            onReject: () => _decide(story, approve: false),
          );
        },
      ),
    );
  }
}

class _DeskTab extends StatelessWidget {
  const _DeskTab({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final ModerationStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? EchoColors.charcoal : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                switch (status) {
                  ModerationStatus.pending => Icons.hourglass_top_rounded,
                  ModerationStatus.approved =>
                    Icons.check_circle_outline_rounded,
                  ModerationStatus.rejected => Icons.block_outlined,
                },
                size: 15,
                color: selected ? EchoColors.goldBright : EchoColors.stoneDeep,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  moderationShort(status),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EchoTheme.sans(
                    12.5,
                    FontWeight.w600,
                    height: 1.2,
                    color: selected ? EchoColors.ivory : EchoColors.stoneDeep,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QueueCard extends ConsumerWidget {
  const _QueueCard({
    super.key,
    required this.story,
    required this.busy,
    required this.deciding,
    required this.onApprove,
    required this.onReject,
  });

  final Story story;
  final bool busy;
  final bool deciding;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = story.moderationStatus;
    final place = story.place;
    final photoKey = story.photoStorageKey;
    final photoUrl = photoKey == null || photoKey.isEmpty
        ? null
        : ref.watch(photoUrlProvider(photoKey)).valueOrNull;
    final basis = story.permissionBasis;
    final permissionEstablished =
        story.permissionGranted && basis != PermissionBasis.unclear;
    final canApprove = permissionEstablished;
    final canReject = status != ModerationStatus.rejected;
    final sourceUrl = story.sourceUrl?.trim();

    return Container(
      decoration: BoxDecoration(
        color: EchoColors.ivoryRaised,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EchoColors.line),
        boxShadow: [
          BoxShadow(
            color: EchoColors.ink.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photoUrl != null && photoUrl.isNotEmpty)
            EchoPhoto(url: photoUrl, height: 190)
          else
            Container(
              height: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    contentTypeColors(story.contentType).background,
                    EchoColors.ivoryRaised,
                  ],
                ),
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.image_not_supported_outlined,
                    size: 16,
                    color: EchoColors.stoneDeep,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'No photograph attached',
                    style: EchoTheme.sans(
                      12,
                      FontWeight.w500,
                      color: EchoColors.stoneDeep,
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ContentTypeChip(type: story.contentType),
                    ModerationChip(status: status),
                    if (story.id != null)
                      Text(
                        'Ref #${story.id}',
                        style: EchoTheme.sans(
                          11.5,
                          FontWeight.w500,
                          color: EchoColors.stoneDeep,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  story.title,
                  style: EchoTheme.serif(25, FontWeight.w600, height: 1.1),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    _Meta(
                      icon: Icons.place_outlined,
                      text: place == null
                          ? 'Place unavailable'
                          : '${place.title}, ${place.city}',
                    ),
                    _Meta(
                      icon: Icons.person_outline_rounded,
                      text: story.contributorName,
                    ),
                    _Meta(
                      icon: Icons.schedule_rounded,
                      text: 'Submitted ${timeAgo(story.submittedAt)}',
                    ),
                    if (story.eraLabel != null &&
                        story.eraLabel!.trim().isNotEmpty)
                      _Meta(
                        icon: Icons.hourglass_empty_rounded,
                        text: story.eraLabel!.trim(),
                      ),
                  ],
                ),
                if (place != null) ...[
                  const SizedBox(height: 4),
                  _Meta(
                    icon: Icons.explore_outlined,
                    text:
                        '${formatCoordinates(place.latitude, place.longitude)} · ${placeCategoryLabel(place.category)}',
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    color: EchoColors.ivory,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        story.excerpt,
                        style: EchoTheme.serif(
                          17,
                          FontWeight.w500,
                          height: 1.35,
                          italic: true,
                          color: EchoColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        story.narrative,
                        style: EchoTheme.sans(
                          13.5,
                          FontWeight.w400,
                          height: 1.62,
                          color: EchoColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _InspectBlock(
                  title: 'Source & attribution',
                  children: [
                    _InspectRow(
                      label: 'Form',
                      value: sourceKindLabel(story.sourceKind),
                    ),
                    _InspectRow(
                      label: 'Source name',
                      value: (story.sourceTitle?.trim().isNotEmpty ?? false)
                          ? story.sourceTitle!.trim()
                          : '—',
                    ),
                    _InspectRow(
                      label: 'Attribution',
                      value: story.sourceAttribution,
                    ),
                    if (sourceUrl != null && sourceUrl.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 108,
                              child: Text(
                                'Source link',
                                style: EchoTheme.sans(
                                  12,
                                  FontWeight.w500,
                                  color: EchoColors.stoneDeep,
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () => launchUrl(
                                  Uri.parse(sourceUrl),
                                  mode: LaunchMode.externalApplication,
                                ),
                                child: Text(
                                  sourceUrl,
                                  style:
                                      EchoTheme.sans(
                                        12.5,
                                        FontWeight.w500,
                                        height: 1.45,
                                        color: EchoColors.goldDeep,
                                      ).copyWith(
                                        decoration: TextDecoration.underline,
                                        decorationColor: EchoColors.goldDeep,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (story.sourceNote?.trim().isNotEmpty ?? false)
                      _InspectRow(
                        label: 'Source note',
                        value: story.sourceNote!.trim(),
                      ),
                    if (story.sourceKind == StorySourceKind.illustrativeDemo)
                      const _InspectRow(
                        label: 'Flag',
                        value: 'Invented sample wording (curated demo data).',
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _InspectBlock(
                  title: 'Permission declaration',
                  children: [
                    _InspectRow(
                      label: 'Basis',
                      value: permissionLabel(basis),
                    ),
                    _InspectRow(
                      label: 'Status',
                      value: permissionEstablished
                          ? 'Permission recorded${story.permissionGrantedAt == null ? '' : ' on ${formatShortDate(story.permissionGrantedAt!)}'}'
                          : 'Not established — cannot be approved',
                    ),
                    _InspectRow(
                      label: 'Meaning',
                      value: permissionMeaning(basis),
                    ),
                  ],
                ),
                if (!canApprove) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: EchoColors.rustSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: EchoColors.rust.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.gpp_maybe_outlined,
                            size: 17,
                            color: EchoColors.rust,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Permission to publish is not established. This story stays off the public map and cannot be approved until the contributor provides a permission basis.',
                            style: EchoTheme.sans(
                              12.5,
                              FontWeight.w500,
                              height: 1.5,
                              color: EchoColors.rust,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (story.reviewedAt != null) ...[
                  const SizedBox(height: 12),
                  _InspectBlock(
                    title: 'Editorial record',
                    children: [
                      _InspectRow(
                        label: 'Reviewed',
                        value: formatDate(story.reviewedAt),
                      ),
                      _InspectRow(
                        label: 'Reviewer note',
                        value: (story.reviewerNotes?.trim().isNotEmpty ?? false)
                            ? story.reviewerNotes!.trim()
                            : '—',
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                if (deciding)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Recording the decision…',
                          style: TextStyle(
                            fontFamily: EchoFonts.sans,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      if (canReject)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: busy ? null : onReject,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: EchoColors.rust,
                              side: BorderSide(
                                color: EchoColors.rust.withValues(alpha: 0.45),
                              ),
                            ),
                            icon: const Icon(Icons.block_outlined, size: 17),
                            label: const Text('Reject'),
                          ),
                        ),
                      if (canReject && canApprove) const SizedBox(width: 10),
                      if (canApprove)
                        Expanded(
                          flex: canReject ? 1 : 2,
                          child: FilledButton.icon(
                            onPressed: busy ? null : onApprove,
                            style: FilledButton.styleFrom(
                              backgroundColor: EchoColors.sage,
                              foregroundColor: EchoColors.ivory,
                            ),
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 17,
                            ),
                            label: const Text('Approve'),
                          ),
                        ),
                    ],
                  ),
                if (status == ModerationStatus.approved) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Visible on the public map. Approval is a publishing decision — not a finding that the account is historically or factually verified.',
                    style: EchoTheme.sans(
                      11.5,
                      FontWeight.w400,
                      height: 1.5,
                      color: EchoColors.stoneDeep,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: EchoColors.goldDeep),
        const SizedBox(width: 4),
        Text(
          text,
          style: EchoTheme.sans(
            12.5,
            FontWeight.w500,
            height: 1.35,
            color: EchoColors.stoneDeep,
          ),
        ),
      ],
    );
  }
}

class _InspectBlock extends StatelessWidget {
  const _InspectBlock({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: EchoColors.ivoryRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EchoColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: EchoTheme.overline(),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _InspectRow extends StatelessWidget {
  const _InspectRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: EchoTheme.sans(
                12,
                FontWeight.w500,
                height: 1.45,
                color: EchoColors.stoneDeep,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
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
    );
  }
}

class _DecisionDialog extends StatefulWidget {
  const _DecisionDialog({required this.story, required this.approve});

  final Story story;
  final bool approve;

  @override
  State<_DecisionDialog> createState() => _DecisionDialogState();
}

class _DecisionDialogState extends State<_DecisionDialog> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final approve = widget.approve;
    return AlertDialog(
      title: Text(approve ? 'Approve for publication?' : 'Reject this story?'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.story.title,
                style: EchoTheme.serif(21, FontWeight.w600, height: 1.15),
              ),
              const SizedBox(height: 10),
              Text(
                approve
                    ? 'This publishes the story to the public map straight away. Approval is a publishing decision, not a finding that the account is factually or historically accurate.'
                    : 'This holds the story back from the public map. The story and your note stay here in the review desk.',
                style: EchoTheme.sans(
                  13,
                  FontWeight.w400,
                  height: 1.55,
                  color: EchoColors.stoneDeep,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _note,
                maxLines: 3,
                maxLength: 500,
                style: EchoTheme.sans(14, FontWeight.w400),
                decoration: InputDecoration(
                  labelText: approve
                      ? 'Reviewer note (optional)'
                      : 'Reason for holding back (optional)',
                  hintText: approve
                      ? 'e.g. Source recorded; clear attribution.'
                      : 'e.g. Permission unclear; please confirm the photo rights.',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_note.text),
          style: approve
              ? FilledButton.styleFrom(
                  backgroundColor: EchoColors.sage,
                  foregroundColor: EchoColors.ivory,
                )
              : FilledButton.styleFrom(
                  backgroundColor: EchoColors.rust,
                  foregroundColor: EchoColors.ivory,
                ),
          child: Text(approve ? 'Approve & publish' : 'Reject & hold back'),
        ),
      ],
    );
  }
}
