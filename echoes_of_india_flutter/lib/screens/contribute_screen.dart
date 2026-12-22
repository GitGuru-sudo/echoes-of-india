import 'dart:typed_data';

import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/labels.dart';
import '../core/theme.dart';
import '../data/contribution.dart';
import '../data/discovery.dart';
import '../data/local_cache.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/story_card.dart';
import 'sign_in_screen.dart';

const double _maxPhotoBytes = 5 * 1024 * 1024;
const _fallbackCenter = LatLng(28.6129, 77.2295);

/// Feature 3 — community story submission.
///
/// Signed-in contributors file a story against an existing place or a point
/// they pick on the map, add one photograph, declare source and permission,
/// and send it for review. Nothing submitted here appears on the public map
/// until an editor approves it.
class ContributeScreen extends ConsumerStatefulWidget {
  const ContributeScreen({super.key});

  @override
  ConsumerState<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends ConsumerState<ContributeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _excerpt = TextEditingController();
  final _narrative = TextEditingController();
  final _era = TextEditingController();
  final _contributor = TextEditingController();
  final _sourceTitle = TextEditingController();
  final _sourceUrl = TextEditingController();
  final _sourceAttribution = TextEditingController();
  final _sourceNote = TextEditingController();
  final _newPlaceTitle = TextEditingController();
  final _newPlaceNeighborhood = TextEditingController();
  final _newPlaceCity = TextEditingController();
  final _newPlaceDescription = TextEditingController();

  bool _useExistingPlace = true;
  int? _existingPlaceId;
  LatLng? _pickedPoint;
  PlaceCategory _newPlaceCategory = PlaceCategory.heritage;

  StoryContentType? _contentType;
  StorySourceKind? _sourceKind;
  PermissionBasis _permissionBasis = PermissionBasis.contributorGranted;
  bool _permissionConfirmed = false;

  Uint8List? _photoBytes;
  String? _photoMimeType;
  String? _photoName;
  String? _photoError;
  bool _pickingPhoto = false;

  bool _submitting = false;
  String? _formError;

  Story? _confirmation;
  bool _confirmationQueued = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final saved = ref.read(localCacheProvider).contributorName;
      if (saved != null && _contributor.text.isEmpty) {
        _contributor.text = saved;
      }
    });
  }

  @override
  void dispose() {
    for (final controller in [
      _title,
      _excerpt,
      _narrative,
      _era,
      _contributor,
      _sourceTitle,
      _sourceUrl,
      _sourceAttribution,
      _sourceNote,
      _newPlaceTitle,
      _newPlaceNeighborhood,
      _newPlaceCity,
      _newPlaceDescription,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  // --- Helpers ------------------------------------------------------------

  List<Place> _placesFrom(PublicStoriesState? state) {
    final seen = <int>{};
    final places = <Place>[];
    for (final story in state?.stories ?? const <Story>[]) {
      final place = story.place;
      if (place?.id != null && seen.add(place!.id!)) places.add(place);
    }
    places.sort((a, b) => a.title.compareTo(b.title));
    return places;
  }

  Place? _selectedPlace(List<Place> places) {
    if (places.isEmpty) return null;
    if (_existingPlaceId == null) return places.first;
    for (final place in places) {
      if (place.id == _existingPlaceId) return place;
    }
    return places.first;
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_pickingPhoto) return;
    setState(() {
      _pickingPhoto = true;
      _photoError = null;
    });
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 82,
      );
      if (file == null) {
        if (mounted) setState(() => _pickingPhoto = false);
        return;
      }
      final bytes = await file.readAsBytes();
      final mime = _resolveMime(file);
      if (bytes.isEmpty) {
        if (mounted) {
          setState(() {
            _pickingPhoto = false;
            _photoError = 'That file was empty. Please choose another photo.';
          });
        }
        return;
      }
      if (bytes.lengthInBytes > _maxPhotoBytes) {
        if (mounted) {
          setState(() {
            _pickingPhoto = false;
            _photoError =
                'That photo is larger than 5 MB. Please choose a smaller one.';
          });
        }
        return;
      }
      if (mime == null) {
        if (mounted) {
          setState(() {
            _pickingPhoto = false;
            _photoError = 'Photos must be JPEG, PNG or WebP.';
          });
        }
        return;
      }
      if (!mounted) return;
      setState(() {
        _pickingPhoto = false;
        _photoBytes = bytes;
        _photoMimeType = mime;
        _photoName = file.name;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _pickingPhoto = false;
        _photoError = source == ImageSource.camera
            ? 'The camera is not available on this device. Choose a photo from your files instead.'
            : 'The photo could not be read. Please try another one.';
      });
    }
  }

  String? _resolveMime(XFile file) {
    const allowed = {'image/jpeg', 'image/png', 'image/webp'};
    var declared = file.mimeType?.trim().toLowerCase();
    if (declared == 'image/jpg') declared = 'image/jpeg';
    if (declared != null && declared.isNotEmpty) {
      return allowed.contains(declared) ? declared : null;
    }
    final name = file.name.toLowerCase();
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.webp')) return 'image/webp';
    return null;
  }

  Future<void> _pickLocation() async {
    final initial =
        _pickedPoint ?? ref.read(discoveryProvider).position ?? _fallbackCenter;
    final picked = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute<LatLng>(
        builder: (_) => _LocationPickerScreen(initial: initial),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _pickedPoint = picked);
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    for (final controller in [
      _title,
      _excerpt,
      _narrative,
      _era,
      _sourceTitle,
      _sourceUrl,
      _sourceAttribution,
      _sourceNote,
      _newPlaceTitle,
      _newPlaceNeighborhood,
      _newPlaceCity,
      _newPlaceDescription,
    ]) {
      controller.clear();
    }
    setState(() {
      _contentType = null;
      _sourceKind = null;
      _permissionBasis = PermissionBasis.contributorGranted;
      _permissionConfirmed = false;
      _photoBytes = null;
      _photoMimeType = null;
      _photoName = null;
      _photoError = null;
      _pickedPoint = null;
      _newPlaceCategory = PlaceCategory.heritage;
      _formError = null;
    });
  }

  String? _validateExtras(Place? existingPlace) {
    if (existingPlace == null) {
      if (_pickedPoint == null) {
        return 'Pick the place location on the map before filing the story.';
      }
    }
    if (_contentType == null) {
      return 'Choose what kind of story this is — historical reference, folklore or community memory.';
    }
    if (_sourceKind == null) {
      return 'Choose where the story came from.';
    }
    final needsTitle =
        _sourceKind == StorySourceKind.publication ||
        _sourceKind == StorySourceKind.historicalRecord;
    if (needsTitle && _sourceTitle.text.trim().isEmpty) {
      return 'Name the publication or record this story comes from.';
    }
    final url = _sourceUrl.text.trim();
    if (url.isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri == null ||
          !(uri.scheme == 'http' || uri.scheme == 'https') ||
          uri.host.isEmpty) {
        return 'Source link must be a full http:// or https:// address.';
      }
    }
    if (_permissionBasis == PermissionBasis.unclear) {
      return 'Permission to publish is not established. Choose a permission basis you can confirm before filing the story.';
    }
    if (!_permissionConfirmed) {
      return 'Please tick the permission confirmation before filing the story.';
    }
    return null;
  }

  Future<void> _submit(List<Place> places) async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    setState(() => _formError = null);

    final formOk = _formKey.currentState?.validate() ?? false;
    final useExisting = _useExistingPlace && places.isNotEmpty;
    final existingPlace = useExisting ? _selectedPlace(places) : null;
    final extraError = _validateExtras(existingPlace);
    if (!formOk || extraError != null) {
      setState(() {
        _formError =
            extraError ??
            'Some details need attention. Please check the highlighted fields.';
      });
      return;
    }

    final point = _pickedPoint;
    String? optional(TextEditingController controller) {
      final value = controller.text.trim();
      return value.isEmpty ? null : value;
    }

    final contributorName = _contributor.text.trim();
    final submission = StorySubmission(
      placeTitle: existingPlace?.title ?? _newPlaceTitle.text.trim(),
      neighborhood: existingPlace != null
          ? existingPlace.neighborhood
          : optional(_newPlaceNeighborhood),
      city: existingPlace?.city ?? _newPlaceCity.text.trim(),
      placeDescription: existingPlace != null
          ? existingPlace.description
          : optional(_newPlaceDescription),
      latitude: existingPlace?.latitude ?? point!.latitude,
      longitude: existingPlace?.longitude ?? point!.longitude,
      category: existingPlace?.category ?? _newPlaceCategory,
      title: _title.text.trim(),
      excerpt: _excerpt.text.trim(),
      narrative: _narrative.text.trim(),
      eraLabel: optional(_era),
      contentType: _contentType!,
      sourceKind: _sourceKind!,
      sourceTitle: optional(_sourceTitle),
      sourceUrl: optional(_sourceUrl),
      sourceAttribution: _sourceAttribution.text.trim(),
      sourceNote: optional(_sourceNote),
      contributorName: contributorName,
      permissionBasis: _permissionBasis,
      permissionStatementVersion: 'v1',
    );

    setState(() => _submitting = true);
    final repo = ref.read(storyRepositoryProvider);
    final cache = ref.read(localCacheProvider);
    try {
      await cache.saveContributorName(contributorName);
      final online = ref.read(isOnlineProvider);
      if (!online) {
        await ref
            .read(outboxProvider.notifier)
            .enqueue(
              submission,
              photoBytes: _photoBytes,
              photoMimeType: _photoMimeType,
            );
        if (!mounted) return;
        setState(() {
          _submitting = false;
          _confirmationQueued = true;
          _confirmation = null;
        });
        _resetForm();
        return;
      }
      final story = await repo.submitStory(
        submission,
        photoBytes: _photoBytes,
        photoMimeType: _photoMimeType,
      );
      ref.invalidate(mySubmissionsProvider);
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _confirmationQueued = false;
        _confirmation = story;
      });
      _resetForm();
    } catch (error) {
      if (!mounted) return;
      if (isNetworkFailure(error)) {
        try {
          await ref
              .read(outboxProvider.notifier)
              .enqueue(
                submission,
                photoBytes: _photoBytes,
                photoMimeType: _photoMimeType,
              );
          if (!mounted) return;
          setState(() {
            _submitting = false;
            _confirmationQueued = true;
            _confirmation = null;
          });
          _resetForm();
          return;
        } catch (_) {
          // Fall through to the normal error message.
        }
      }
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _formError = friendlyError(error);
      });
    }
  }

  // --- Build --------------------------------------------------------------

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
              title: 'Share a story',
              subtitle:
                  'Add a memory, a tradition or a piece of documented history to the places you know.',
            ),
          ),
          Expanded(
            child: SignInPromptCard(
              icon: Icons.edit_note_rounded,
              title: 'Sign in to share a story',
              message:
                  'Your account attaches your name to the submission so an editor can follow up. '
                  'You only need to do this once. Browsing the map stays open to everyone.',
              onPressed: () => SignInScreen.open(
                context,
                reason:
                    'Sign in or create a contributor account to file a story for review.',
              ),
            ),
          ),
        ],
      );
    }

    if (_confirmation != null || _confirmationQueued) {
      return _buildConfirmation();
    }

    final state = ref.watch(publicStoriesProvider);
    final places = _placesFrom(state.valueOrNull);
    final useExisting = _useExistingPlace && places.isNotEmpty;
    final selectedPlace = useExisting ? _selectedPlace(places) : null;
    final userId = ref.watch(authProvider).isSignedIn
        ? ref.read(clientProvider).auth.authInfo?.authUserId.toString()
        : null;
    final outboxCount =
        (ref.watch(outboxProvider).valueOrNull ?? const <OutboxItem>[])
            .where((item) => item.belongsTo(userId))
            .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isWide)
          const SizedBox.shrink()
        else
          SafeArea(
            bottom: false,
            child: EchoPageHeader(
              title: 'Share a story',
              subtitle:
                  'It stays private as Pending until an editor approves it.',
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              isWide ? 36 : 20,
              isWide ? 28 : 12,
              isWide ? 36 : 20,
              48,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isWide) ...[
                        Text(
                          'Share a story',
                          style: EchoTheme.serif(
                            38,
                            FontWeight.w600,
                            height: 1.04,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Every submission is filed as Pending and stays off the public map until an editor approves it. '
                          'Approval is a publishing decision — not a certificate that the account is historically accurate.',
                          style: EchoTheme.sans(
                            14,
                            FontWeight.w400,
                            height: 1.6,
                            color: EchoColors.stoneDeep,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (outboxCount > 0) ...[
                        _OutboxHint(count: outboxCount),
                        const SizedBox(height: 16),
                      ],
                      _FormSection(
                        number: '01',
                        title: 'Where is this story set?',
                        subtitle:
                            'Choose a place already on the map, or drop a pin on a public location.',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _ModeButton(
                                    icon: Icons.place_outlined,
                                    label: 'Existing place',
                                    selected: useExisting,
                                    enabled: places.isNotEmpty,
                                    onTap: () => setState(() {
                                      _useExistingPlace = true;
                                    }),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _ModeButton(
                                    icon: Icons.add_location_alt_outlined,
                                    label: 'New location',
                                    selected: !useExisting,
                                    onTap: () => setState(() {
                                      _useExistingPlace = false;
                                    }),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (useExisting && selectedPlace != null)
                              _ExistingPlaceField(
                                place: selectedPlace,
                                places: places,
                                onSelected: (id) =>
                                    setState(() => _existingPlaceId = id),
                              )
                            else
                              _buildNewPlaceFields(),
                            const SizedBox(height: 10),
                            Text(
                              'Use place-level coordinates only — never a private home or personal address.',
                              style: EchoTheme.sans(
                                12,
                                FontWeight.w400,
                                height: 1.45,
                                color: EchoColors.stoneDeep,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _FormSection(
                        number: '02',
                        title: 'The story',
                        subtitle:
                            'A clear headline, a short summary and the account itself.',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _field(
                              controller: _title,
                              label: 'Story title',
                              hint: 'e.g. The well that the lane forgot',
                              maxLength: 140,
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.length < 3) {
                                  return 'Give the story a title of at least 3 characters.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _excerpt,
                              label: 'Short summary',
                              hint: 'One or two lines shown on story cards',
                              maxLines: 2,
                              maxLength: 500,
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.length < 10) {
                                  return 'Write a summary of at least 10 characters.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _narrative,
                              label: 'Full story',
                              hint:
                                  'Tell the account in your own words. Leave a blank line between paragraphs.',
                              maxLines: 8,
                              maxLength: 10000,
                              helper: 'At least 20 characters.',
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.length < 20) {
                                  return 'The full story needs at least 20 characters.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _era,
                              label: 'Era or period (optional)',
                              hint: 'e.g. Mughal era, 1940s, living memory',
                              maxLength: 80,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'What kind of story is this?',
                              style: EchoTheme.sans(
                                13,
                                FontWeight.w600,
                                color: EchoColors.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final type in StoryContentType.values) ...[
                              _ChoiceCard(
                                icon: contentTypeIcon(type),
                                title: contentTypeLabel(type),
                                description: contentTypeMeaning(type),
                                selected: _contentType == type,
                                onTap: () =>
                                    setState(() => _contentType = type),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _FormSection(
                        number: '03',
                        title: 'Photograph (optional)',
                        subtitle:
                            'One cover photograph, JPEG, PNG or WebP, up to 5 MB. Only upload a photo you may publish.',
                        child: _buildPhotoField(),
                      ),
                      const SizedBox(height: 18),
                      _FormSection(
                        number: '04',
                        title: 'Source & attribution',
                        subtitle:
                            'Where does this account come from? Naming a source does not make a story verified, and folklore or memory is shown as an attributed account.',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Where did the story come from?',
                              style: EchoTheme.sans(
                                13,
                                FontWeight.w600,
                                color: EchoColors.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final kind in contributorSourceKinds)
                                  ChoiceChip(
                                    label: Text(sourceKindLabel(kind)),
                                    selected: _sourceKind == kind,
                                    onSelected: (_) =>
                                        setState(() => _sourceKind = kind),
                                    showCheckmark: false,
                                    selectedColor: EchoColors.charcoal,
                                    backgroundColor: EchoColors.ivoryRaised,
                                    side: BorderSide(
                                      color: _sourceKind == kind
                                          ? EchoColors.charcoal
                                          : EchoColors.line,
                                    ),
                                    labelStyle: EchoTheme.sans(
                                      12.5,
                                      FontWeight.w500,
                                      height: 1.2,
                                      color: _sourceKind == kind
                                          ? EchoColors.ivory
                                          : EchoColors.ink,
                                    ),
                                  ),
                              ],
                            ),
                            if (_sourceKind != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                sourceKindHint(_sourceKind!),
                                style: EchoTheme.sans(
                                  12,
                                  FontWeight.w400,
                                  height: 1.45,
                                  color: EchoColors.stoneDeep,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            _field(
                              controller: _sourceTitle,
                              label:
                                  'Source name (required for a publication or record)',
                              hint:
                                  'Book, article, archive, notice or “Family memory”',
                              maxLength: 200,
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _sourceUrl,
                              label: 'Source link (optional)',
                              hint: 'https://…',
                              keyboardType: TextInputType.url,
                              maxLength: 500,
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _sourceAttribution,
                              label: 'Attribution',
                              hint:
                                  'Who told it, wrote it, or holds the record? e.g. “Told by my grandmother”',
                              maxLength: 200,
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.length < 2) {
                                  return 'Say who the story is attributed to.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _sourceNote,
                              label: 'Source note (optional)',
                              hint:
                                  'Anything an editor should know about the source or its limits',
                              maxLines: 3,
                              maxLength: 1000,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _FormSection(
                        number: '05',
                        title: 'Permission to publish',
                        subtitle:
                            'Source, editorial review and permission are separate. Choose the basis on which you may share this wording and photograph.',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final basis in PermissionBasis.values) ...[
                              _ChoiceCard(
                                icon: switch (basis) {
                                  PermissionBasis.contributorGranted =>
                                    Icons.person_outline_rounded,
                                  PermissionBasis.rightsHolderGranted =>
                                    Icons.handshake_outlined,
                                  PermissionBasis.publicDomain =>
                                    Icons.public_rounded,
                                  PermissionBasis.unclear =>
                                    Icons.help_outline_rounded,
                                },
                                title: permissionLabel(basis),
                                description: permissionMeaning(basis),
                                selected: _permissionBasis == basis,
                                onTap: () =>
                                    setState(() => _permissionBasis = basis),
                              ),
                              const SizedBox(height: 8),
                            ],
                            const SizedBox(height: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => setState(
                                () => _permissionConfirmed =
                                    !_permissionConfirmed,
                              ),
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(
                                  8,
                                  10,
                                  12,
                                  10,
                                ),
                                decoration: BoxDecoration(
                                  color: _permissionConfirmed
                                      ? EchoColors.goldSoft.withValues(
                                          alpha: 0.55,
                                        )
                                      : EchoColors.ivoryRaised,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _permissionConfirmed
                                        ? EchoColors.gold
                                        : EchoColors.line,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Checkbox(
                                      value: _permissionConfirmed,
                                      onChanged: (value) => setState(
                                        () => _permissionConfirmed =
                                            value ?? false,
                                      ),
                                      activeColor: EchoColors.goldDeep,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: Text(
                                          'I confirm I have permission to publish this story and photograph. '
                                          'I understand that editorial approval only means the story may appear on the map — '
                                          'it is not a statement that the account is factually or historically verified.',
                                          style: EchoTheme.sans(
                                            13,
                                            FontWeight.w400,
                                            height: 1.55,
                                            color: EchoColors.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _FormSection(
                        number: '06',
                        title: 'About you',
                        child: _field(
                          controller: _contributor,
                          label: 'Your name',
                          hint: 'Shown on the story as the contributor',
                          maxLength: 100,
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.length < 2) {
                              return 'Enter the name to show on the story.';
                            }
                            return null;
                          },
                        ),
                      ),
                      if (_formError != null) ...[
                        const SizedBox(height: 16),
                        _ErrorBanner(message: _formError!),
                      ],
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _submitting ? null : () => _submit(places),
                        icon: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: EchoColors.ivory,
                                ),
                              )
                            : const Icon(Icons.outbox_outlined, size: 19),
                        label: Text(
                          _submitting
                              ? 'Filing your story…'
                              : 'File story for review',
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your story is saved as Pending. It is not visible on the public map until an editor approves it, '
                        'and it needs an established permission basis to be approved.',
                        textAlign: TextAlign.center,
                        style: EchoTheme.sans(
                          12,
                          FontWeight.w400,
                          height: 1.5,
                          color: EchoColors.stoneDeep,
                        ),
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

  Widget _buildNewPlaceFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickLocation,
                icon: const Icon(Icons.map_outlined, size: 18),
                label: Text(
                  _pickedPoint == null
                      ? 'Pick location on map'
                      : 'Change picked location',
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
          decoration: BoxDecoration(
            color: _pickedPoint == null
                ? EchoColors.ivoryRaised
                : EchoColors.sageSoft.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _pickedPoint == null
                  ? EchoColors.line
                  : EchoColors.sage.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Icon(
                _pickedPoint == null
                    ? Icons.touch_app_outlined
                    : Icons.pin_drop_outlined,
                size: 18,
                color: _pickedPoint == null
                    ? EchoColors.stoneDeep
                    : EchoColors.sage,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  _pickedPoint == null
                      ? 'No location picked yet. Tap the map button to drop a pin on a public place.'
                      : 'Pinned at ${formatCoordinates(_pickedPoint!.latitude, _pickedPoint!.longitude)}',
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
        const SizedBox(height: 14),
        _field(
          controller: _newPlaceTitle,
          label: 'Place name',
          hint: 'e.g. A neighbourhood stepwell',
          maxLength: 120,
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.length < 2) {
              return 'Enter the name of the place.';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _field(
                controller: _newPlaceNeighborhood,
                label: 'Neighbourhood (optional)',
                maxLength: 100,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(
                controller: _newPlaceCity,
                label: 'City',
                hint: 'e.g. Delhi',
                maxLength: 80,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.length < 2) {
                    return 'Enter the city.';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _field(
          controller: _newPlaceDescription,
          label: 'About this place (optional)',
          hint: 'A line or two describing the public place',
          maxLines: 2,
          maxLength: 500,
        ),
        const SizedBox(height: 14),
        Text(
          'Kind of place',
          style: EchoTheme.sans(13, FontWeight.w600, color: EchoColors.ink),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in PlaceCategory.values)
              ChoiceChip(
                label: Text(placeCategoryLabel(category)),
                selected: _newPlaceCategory == category,
                onSelected: (_) => setState(() => _newPlaceCategory = category),
                showCheckmark: false,
                selectedColor: EchoColors.charcoal,
                backgroundColor: EchoColors.ivoryRaised,
                side: BorderSide(
                  color: _newPlaceCategory == category
                      ? EchoColors.charcoal
                      : EchoColors.line,
                ),
                labelStyle: EchoTheme.sans(
                  12.5,
                  FontWeight.w500,
                  height: 1.2,
                  color: _newPlaceCategory == category
                      ? EchoColors.ivory
                      : EchoColors.ink,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPhotoField() {
    if (_photoBytes == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
            decoration: BoxDecoration(
              color: EchoColors.ivory,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _photoError != null ? EchoColors.rust : EchoColors.line,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 30,
                  color: EchoColors.goldDeep,
                ),
                const SizedBox(height: 8),
                Text(
                  'Add one cover photograph',
                  style: EchoTheme.sans(
                    13.5,
                    FontWeight.w600,
                    color: EchoColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'JPEG, PNG or WebP · up to 5 MB. The image is resized before upload.',
                  textAlign: TextAlign.center,
                  style: EchoTheme.sans(
                    12,
                    FontWeight.w400,
                    height: 1.45,
                    color: EchoColors.stoneDeep,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickingPhoto
                          ? null
                          : () => _pickPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 17),
                      label: const Text('Choose photo'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _pickingPhoto
                          ? null
                          : () => _pickPhoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined, size: 17),
                      label: const Text('Take photo'),
                    ),
                  ],
                ),
                if (_pickingPhoto) ...[
                  const SizedBox(height: 12),
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ],
            ),
          ),
          if (_photoError != null) ...[
            const SizedBox(height: 8),
            Text(
              _photoError!,
              style: EchoTheme.sans(
                12.5,
                FontWeight.w500,
                color: EchoColors.rust,
              ),
            ),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.memory(
                _photoBytes!,
                height: 210,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Material(
                  color: EchoColors.ink.withValues(alpha: 0.72),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() {
                      _photoBytes = null;
                      _photoMimeType = null;
                      _photoName = null;
                      _photoError = null;
                    }),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: EchoColors.ivory,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                '${_photoName ?? 'Photo'} · ${(_photoBytes!.lengthInBytes / 1024).round()} KB · ${_photoMimeType ?? ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EchoTheme.sans(
                  12,
                  FontWeight.w500,
                  color: EchoColors.stoneDeep,
                ),
              ),
            ),
            TextButton(
              onPressed: _pickingPhoto
                  ? null
                  : () => _pickPhoto(ImageSource.gallery),
              child: const Text('Replace'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildConfirmation() {
    final story = _confirmation;
    final queued = _confirmationQueued;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
            decoration: BoxDecoration(
              color: EchoColors.ivoryRaised,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: queued
                    ? EchoColors.gold.withValues(alpha: 0.5)
                    : EchoColors.sage.withValues(alpha: 0.35),
              ),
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
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: queued ? EchoColors.goldSoft : EchoColors.sageSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      queued
                          ? Icons.cloud_off_rounded
                          : Icons.hourglass_top_rounded,
                      size: 30,
                      color: queued ? EchoColors.goldDeep : EchoColors.sage,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  queued ? 'Saved on this device' : 'Story filed',
                  textAlign: TextAlign.center,
                  style: EchoTheme.serif(32, FontWeight.w600, height: 1.05),
                ),
                const SizedBox(height: 10),
                if (queued)
                  Text(
                    'You appear to be offline, so the story and its photograph are saved safely on this device. '
                    'They will be sent to the review desk automatically when the connection returns — keep the app signed in.',
                    textAlign: TextAlign.center,
                    style: EchoTheme.sans(
                      14,
                      FontWeight.w400,
                      height: 1.6,
                      color: EchoColors.stoneDeep,
                    ),
                  )
                else if (story != null) ...[
                  Text(
                    story.title,
                    textAlign: TextAlign.center,
                    style: EchoTheme.serif(
                      24,
                      FontWeight.w600,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: ModerationChip(
                      status: story.moderationStatus,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    decoration: BoxDecoration(
                      color: EchoColors.goldSoft.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: EchoColors.gold.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      'Pending review — your story is not on the public map yet. '
                      'An editor will inspect the narrative, photograph, source and permission declaration. '
                      'If approved, it appears on the map straight away.',
                      textAlign: TextAlign.center,
                      style: EchoTheme.sans(
                        13,
                        FontWeight.w500,
                        height: 1.55,
                        color: EchoColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Reference #${story.id ?? '—'} · Submitted ${formatDate(story.submittedAt)}',
                    textAlign: TextAlign.center,
                    style: EchoTheme.sans(
                      12,
                      FontWeight.w400,
                      color: EchoColors.stoneDeep,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Editorial approval is a publishing decision, not a statement that the story is factually or historically verified.',
                  textAlign: TextAlign.center,
                  style: EchoTheme.sans(
                    12,
                    FontWeight.w400,
                    height: 1.5,
                    color: EchoColors.stoneDeep,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() {
                          _confirmation = null;
                          _confirmationQueued = false;
                        }),
                        child: const Text('Share another'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            _confirmation = null;
                            _confirmationQueued = false;
                          });
                          ref.read(homeTabProvider.notifier).state = 3;
                        },
                        icon: const Icon(Icons.list_alt_rounded, size: 18),
                        label: const Text('My stories'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? helper,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textInputAction: maxLines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
      style: EchoTheme.sans(14.5, FontWeight.w400, height: 1.5),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        counterText: '',
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Supporting widgets
// ---------------------------------------------------------------------------

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.number,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String number;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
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
              Text(
                number,
                style: EchoTheme.serif(
                  22,
                  FontWeight.w600,
                  height: 1.05,
                  color: EchoColors.goldDeep,
                ),
              ),
              const SizedBox(width: 10),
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
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? EchoColors.charcoal : EchoColors.ivory,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? EchoColors.charcoal : EchoColors.line,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected
                    ? EchoColors.goldBright
                    : enabled
                    ? EchoColors.stoneDeep
                    : EchoColors.stone,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EchoTheme.sans(
                    12.5,
                    FontWeight.w600,
                    height: 1.2,
                    color: selected
                        ? EchoColors.ivory
                        : enabled
                        ? EchoColors.ink
                        : EchoColors.stone,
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

class _ExistingPlaceField extends StatelessWidget {
  const _ExistingPlaceField({
    required this.place,
    required this.places,
    required this.onSelected,
  });

  final Place place;
  final List<Place> places;
  final ValueChanged<int> onSelected;

  Future<void> _open(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
          ),
          decoration: const BoxDecoration(
            color: EchoColors.ivoryRaised,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 12),
                decoration: BoxDecoration(
                  color: EchoColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Choose a place',
                    style: EchoTheme.serif(24, FontWeight.w600),
                  ),
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: places.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = places[index];
                    final selected = item.id == place.id;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: EchoColors.goldDeep,
                        size: 20,
                      ),
                      title: Text(
                        item.title,
                        style: EchoTheme.sans(
                          14,
                          FontWeight.w600,
                          color: EchoColors.ink,
                        ),
                      ),
                      subtitle: Text(
                        [
                          if (item.neighborhood != null &&
                              item.neighborhood!.trim().isNotEmpty)
                            item.neighborhood!.trim(),
                          item.city,
                        ].join(' · '),
                        style: EchoTheme.sans(
                          12.5,
                          FontWeight.w400,
                          color: EchoColors.stoneDeep,
                        ),
                      ),
                      onTap: () {
                        if (item.id != null) onSelected(item.id!);
                        Navigator.of(sheetContext).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EchoColors.ivory,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _open(context),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: EchoColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: EchoColors.charcoal,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.place_rounded,
                  size: 18,
                  color: EchoColors.goldBright,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.title,
                      style: EchoTheme.sans(
                        14.5,
                        FontWeight.w600,
                        color: EchoColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${place.neighborhood == null || place.neighborhood!.trim().isEmpty ? '' : '${place.neighborhood!.trim()} · '}${place.city} · ${placeCategoryLabel(place.category)}',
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
              const Icon(
                Icons.expand_more_rounded,
                color: EchoColors.stoneDeep,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? EchoColors.goldSoft.withValues(alpha: 0.5)
          : EchoColors.ivory,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? EchoColors.gold : EchoColors.line,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20,
                color: selected ? EchoColors.goldDeep : EchoColors.stoneDeep,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 16, color: EchoColors.goldDeep),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            title,
                            style: EchoTheme.sans(
                              13.5,
                              FontWeight.w600,
                              height: 1.3,
                              color: EchoColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: EchoTheme.sans(
                        12.5,
                        FontWeight.w400,
                        height: 1.5,
                        color: EchoColors.stoneDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutboxHint extends ConsumerWidget {
  const _OutboxHint({required this.count});

  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: EchoColors.goldSoft.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EchoColors.gold.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_upload_outlined,
            size: 18,
            color: EchoColors.goldDeep,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              '$count ${count == 1 ? 'story is' : 'stories are'} saved on this device and will be sent automatically when you are back online.',
              style: EchoTheme.sans(
                12.5,
                FontWeight.w500,
                height: 1.45,
                color: EchoColors.ink,
              ),
            ),
          ),
          TextButton(
            onPressed: () => ref.read(homeTabProvider.notifier).state = 3,
            child: const Text('View'),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: EchoColors.rustSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EchoColors.rust.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: EchoColors.rust,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: EchoTheme.sans(
                13,
                FontWeight.w500,
                height: 1.5,
                color: EchoColors.rust,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen map used to drop a pin on a public place for a new story.
class _LocationPickerScreen extends StatefulWidget {
  const _LocationPickerScreen({required this.initial});

  final LatLng initial;

  @override
  State<_LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<_LocationPickerScreen> {
  LatLng? _picked;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pick the place on the map',
          style: EchoTheme.serif(22, FontWeight.w600),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: widget.initial,
              initialZoom: 15,
              minZoom: 3,
              maxZoom: 18,
              backgroundColor: EchoColors.paper,
              onTap: (_, point) => setState(() => _picked = point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'in.echoesofindia.app',
                maxNativeZoom: 19,
              ),
              if (_picked != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _picked!,
                      width: 46,
                      height: 54,
                      alignment: Alignment.topCenter,
                      child: const _PickerPin(),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: EchoColors.charcoal.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 15,
                    color: EchoColors.goldBright,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Tap the map to drop a pin',
                    style: TextStyle(
                      fontFamily: EchoFonts.sans,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: EchoColors.ivory,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: Material(
              color: EchoColors.ivoryRaised.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                  mode: LaunchMode.externalApplication,
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    '© OpenStreetMap contributors',
                    style: TextStyle(
                      fontFamily: EchoFonts.sans,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: EchoColors.stoneDeep,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                decoration: BoxDecoration(
                  color: EchoColors.ivoryRaised,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: EchoColors.line),
                  boxShadow: [
                    BoxShadow(
                      color: EchoColors.ink.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _picked == null
                          ? 'No point selected yet'
                          : formatCoordinates(
                              _picked!.latitude,
                              _picked!.longitude,
                            ),
                      style: EchoTheme.serif(21, FontWeight.w600, height: 1.1),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose a public place such as a monument, street, market or park. Never pin a private home.',
                      style: EchoTheme.sans(
                        12.5,
                        FontWeight.w400,
                        height: 1.45,
                        color: EchoColors.stoneDeep,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _picked == null
                          ? null
                          : () => Navigator.of(context).pop(_picked),
                      icon: const Icon(Icons.pin_drop_outlined, size: 18),
                      label: const Text('Use this location'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerPin extends StatelessWidget {
  const _PickerPin();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: EchoColors.gold,
            shape: BoxShape.circle,
            border: Border.all(color: EchoColors.ivoryRaised, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: EchoColors.ink.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.place_rounded,
            size: 20,
            color: EchoColors.charcoal,
          ),
        ),
        Container(
          width: 2.4,
          height: 9,
          decoration: const BoxDecoration(
            color: EchoColors.gold,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
          ),
        ),
      ],
    );
  }
}
