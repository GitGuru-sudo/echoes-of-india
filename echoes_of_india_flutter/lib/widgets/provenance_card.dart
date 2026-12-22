import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/labels.dart';
import '../core/theme.dart';
import 'common.dart';

/// The Story Provenance card.
///
/// It answers three separate questions and never lets one stand in for
/// another: where the wording came from, whether an editor approved it for
/// publication, and whether permission to publish exists. Approval is shown
/// as a publishing decision, never as a certificate of historical truth.
class ProvenanceCard extends StatelessWidget {
  const ProvenanceCard({super.key, required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: EchoColors.charcoal,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: EchoColors.charcoalLine),
        boxShadow: [
          BoxShadow(
            color: EchoColors.ink.withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gold hairline at the very top of the card.
          Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  EchoColors.goldDeep,
                  EchoColors.goldBright,
                  EchoColors.goldDeep,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(
                        Icons.verified_outlined,
                        color: EchoColors.goldBright,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Overline(
                            'Story provenance',
                            color: EchoColors.goldBright,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Where this story comes from — and what approval means',
                            style: EchoTheme.serif(
                              26,
                              FontWeight.w500,
                              height: 1.12,
                              color: EchoColors.ivory,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Source, editorial review and permission to publish are three '
                  'separate things. A story can have all three and still be '
                  'incomplete, contested or simply a good tale.',
                  style: EchoTheme.sans(
                    13.5,
                    FontWeight.w400,
                    height: 1.55,
                    color: EchoColors.stoneOnDark,
                  ),
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final sections = [
                      _sourceSection(context),
                      _reviewSection(),
                      _permissionSection(),
                    ];
                    if (constraints.maxWidth >= 720) {
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: sections[0]),
                            const _VerticalRule(),
                            Expanded(child: sections[1]),
                            const _VerticalRule(),
                            Expanded(child: sections[2]),
                          ],
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        sections[0],
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(color: EchoColors.charcoalLine),
                        ),
                        sections[1],
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(color: EchoColors.charcoalLine),
                        ),
                        sections[2],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                _ReadingNote(story: story),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sourceSection(BuildContext context) {
    final sourceTitle = story.sourceTitle?.trim();
    final sourceNote = story.sourceNote?.trim();
    final sourceUrl = story.sourceUrl?.trim();
    final isDemoText = story.sourceKind == StorySourceKind.illustrativeDemo;
    return _Section(
      index: '01',
      icon: Icons.menu_book_outlined,
      title: 'Source & attribution',
      lead: sourceTitle == null || sourceTitle.isEmpty
          ? sourceKindLabel(story.sourceKind)
          : sourceTitle,
      body: story.sourceAttribution,
      extra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          _MetaLine(text: 'Form: ${sourceKindLabel(story.sourceKind)}'),
          if (story.place != null)
            _MetaLine(
              text:
                  'Place: ${story.place!.title}, '
                  '${story.place!.neighborhood ?? story.place!.city}',
            ),
          if (sourceNote != null && sourceNote.isNotEmpty) ...[
            const SizedBox(height: 10),
            _NoteBox(text: sourceNote),
          ],
          if (sourceUrl != null && sourceUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SourceLink(url: sourceUrl),
          ],
          if (isDemoText) ...[
            const SizedBox(height: 10),
            const _Flag(
              icon: Icons.auto_awesome_outlined,
              text:
                  'This wording was written for the demo. Nobody told or '
                  'recorded it — it is shown as an invented sample.',
            ),
          ],
          const SizedBox(height: 10),
          _FinePrint(
            isDemoText
                ? 'A labelled sample is not evidence of anything about the place.'
                : 'Naming a source does not by itself verify the story. '
                      'Sources can be incomplete, mistranslated or disputed.',
          ),
        ],
      ),
    );
  }

  Widget _reviewSection() {
    final status = story.moderationStatus;
    final approved = status == ModerationStatus.approved;
    final note = story.reviewerNotes?.trim();
    return _Section(
      index: '02',
      icon: Icons.edit_note_rounded,
      title: 'Editorial review',
      lead: moderationLabel(status),
      badge: StatusChip(
        label: approved
            ? 'Publishing decision recorded'
            : status == ModerationStatus.rejected
            ? 'Held back from the map'
            : 'Not yet decided',
        foreground: approved
            ? EchoColors.goldBright
            : status == ModerationStatus.rejected
            ? const Color(0xFFF0B4A2)
            : EchoColors.ivory,
        background: approved
            ? EchoColors.gold.withValues(alpha: 0.16)
            : status == ModerationStatus.rejected
            ? EchoColors.rust.withValues(alpha: 0.28)
            : EchoColors.charcoalSoft,
        borderColor: approved
            ? EchoColors.gold.withValues(alpha: 0.45)
            : status == ModerationStatus.rejected
            ? EchoColors.rust.withValues(alpha: 0.6)
            : EchoColors.charcoalLine,
      ),
      body: moderationMeaning(status),
      extra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          _MetaLine(
            text: story.reviewedAt == null
                ? 'Reviewed: not yet'
                : 'Reviewed: ${formatDate(story.reviewedAt)}',
          ),
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 10),
            _NoteBox(text: note),
          ],
          const SizedBox(height: 10),
          const _FinePrint(
            'Editorial approval is a publishing decision. It means an editor '
            'allowed the story on the map — not that the story is historically '
            'or factually verified.',
          ),
        ],
      ),
    );
  }

  Widget _permissionSection() {
    final basis = story.permissionBasis;
    final granted = story.permissionGranted;
    final established = granted && basis != PermissionBasis.unclear;
    return _Section(
      index: '03',
      icon: Icons.handshake_outlined,
      title: 'Permission to publish',
      lead: established ? permissionLabel(basis) : 'Permission not established',
      badge: StatusChip(
        label: established ? 'Permission recorded' : 'Cannot be published yet',
        foreground: established
            ? EchoColors.goldBright
            : const Color(0xFFF0B4A2),
        background: established
            ? EchoColors.gold.withValues(alpha: 0.16)
            : EchoColors.rust.withValues(alpha: 0.28),
        borderColor: established
            ? EchoColors.gold.withValues(alpha: 0.45)
            : EchoColors.rust.withValues(alpha: 0.6),
      ),
      body: permissionMeaning(basis),
      extra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          _MetaLine(
            text: story.permissionGrantedAt == null
                ? 'Permission recorded: not available'
                : 'Permission recorded: '
                      '${formatDate(story.permissionGrantedAt)}',
          ),
          if (story.isCuratedDemo == true) ...[
            const SizedBox(height: 10),
            const _Flag(
              icon: Icons.collections_bookmark_outlined,
              text:
                  'Curated demo story. Permission and review are recorded as '
                  'part of the demo dataset.',
            ),
          ],
          const SizedBox(height: 10),
          const _FinePrint(
            'Permission is about the right to share the wording and the '
            'photograph. It says nothing about whether the account is true.',
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.index,
    required this.icon,
    required this.title,
    required this.lead,
    required this.body,
    this.extra,
    this.badge,
  });

  final String index;
  final IconData icon;
  final String title;
  final String lead;
  final String body;
  final Widget? extra;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              index,
              style: EchoTheme.serif(
                20,
                FontWeight.w500,
                color: EchoColors.goldBright,
                height: 1,
              ),
            ),
            const SizedBox(width: 8),
            Icon(icon, size: 16, color: EchoColors.goldBright),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: EchoTheme.sans(
                  11,
                  FontWeight.w600,
                  letterSpacing: 1.6,
                  color: EchoColors.stoneOnDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (badge != null) ...[badge!, const SizedBox(height: 10)],
        Text(
          lead,
          style: EchoTheme.serif(
            21,
            FontWeight.w600,
            height: 1.2,
            color: EchoColors.ivory,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          body,
          style: EchoTheme.sans(
            13,
            FontWeight.w400,
            height: 1.55,
            color: EchoColors.stoneOnDark,
          ),
        ),
        if (extra != null) extra!,
      ],
    );
  }
}

class _VerticalRule extends StatelessWidget {
  const _VerticalRule();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      color: EchoColors.charcoalLine,
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Text(
        text,
        style: EchoTheme.sans(
          12.5,
          FontWeight.w500,
          height: 1.45,
          color: EchoColors.ivory.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

class _NoteBox extends StatelessWidget {
  const _NoteBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: EchoColors.charcoalSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EchoColors.charcoalLine),
      ),
      child: Text(
        text,
        style: EchoTheme.sans(
          12.5,
          FontWeight.w400,
          height: 1.5,
          color: EchoColors.ivory,
        ),
      ),
    );
  }
}

class _Flag extends StatelessWidget {
  const _Flag({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 15, color: EchoColors.goldBright),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: EchoTheme.sans(
              12,
              FontWeight.w500,
              height: 1.5,
              color: EchoColors.goldSoft,
            ),
          ),
        ),
      ],
    );
  }
}

class _FinePrint extends StatelessWidget {
  const _FinePrint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: EchoTheme.sans(
        11.5,
        FontWeight.w400,
        height: 1.5,
        color: EchoColors.stoneOnDark.withValues(alpha: 0.82),
      ),
    );
  }
}

class _SourceLink extends StatefulWidget {
  const _SourceLink({required this.url});

  final String url;

  @override
  State<_SourceLink> createState() => _SourceLinkState();
}

class _SourceLinkState extends State<_SourceLink> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    var ok = false;
    try {
      final uri = Uri.parse(widget.url);
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() => _opening = false);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'The source link could not be opened on this device. '
            'You can copy it from the source details.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _open,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: EchoColors.charcoalSoft,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: EchoColors.gold.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.open_in_new_rounded,
              size: 14,
              color: EchoColors.goldBright,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'View source · ${urlHost(widget.url)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EchoTheme.sans(
                  12.5,
                  FontWeight.w600,
                  color: EchoColors.goldSoft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadingNote extends StatelessWidget {
  const _ReadingNote({required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    final type = story.contentType;
    final isAttributedAccount =
        type == StoryContentType.folklore ||
        type == StoryContentType.communityMemory;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: EchoColors.charcoalSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EchoColors.gold.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.format_quote_rounded,
                size: 18,
                color: EchoColors.goldBright,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isAttributedAccount
                      ? 'Labelled as ${contentTypeLabel(type).toLowerCase()} — an attributed account, not established fact'
                      : 'Labelled as a ${contentTypeLabel(type).toLowerCase()} — documented, not infallible',
                  style: EchoTheme.sans(
                    13,
                    FontWeight.w600,
                    height: 1.4,
                    color: EchoColors.ivory,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            contentTypeMeaning(type),
            style: EchoTheme.sans(
              12.5,
              FontWeight.w400,
              height: 1.55,
              color: EchoColors.stoneOnDark,
            ),
          ),
        ],
      ),
    );
  }
}
