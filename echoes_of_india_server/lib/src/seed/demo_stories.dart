import 'catalog_story.dart';

const _sampleReview =
    'Sample editorial note for this preview. Approval here only means the story is allowed on the public map. It does not certify that the account is historically accurate.';

const _publicSummary =
    'Preview wording prepared for this interface from widely published descriptions of the place. It is not a quotation from an archive and it is not loaded from a server.';

/// Sample stories for the frontend. Places are real. The wording is preview copy.
List<Story> buildMockStories() {
  return [
    Story(
      id: 'humayun',
      title: 'A garden built as a promise',
      placeName: "Humayun's Tomb",
      neighbourhood: 'Nizamuddin East',
      city: 'Delhi',
      latitude: 28.5933,
      longitude: 77.2507,
      eraLabel: '16th century',
      kind: StoryKind.documentedHistory,
      contributorName: 'Echoes of India sample desk',
      isSample: true,
      imageAsset: 'assets/images/humayun.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Humayun’s Tomb, Delhi',
      excerpt:
          'Empress Bega Begum commissioned a charbagh tomb for Humayun, and the city still walks the geometry she set in stone.',
      body:
          'In the 1560s Empress Bega Begum commissioned a tomb for her husband, the Mughal emperor Humayun. The building sits in a charbagh, a four-part garden crossed by water channels, on the bank of the Yamuna corridor that later Delhi grew around.\n\nArchitects and guides often describe the tomb as a forerunner of the Taj Mahal: a high dome, red sandstone, white marble inlay, and a plan that treats the garden as part of the monument. The complex is a UNESCO World Heritage site and is cared for as a public monument.\n\nThis page is a short orientation, not a catalogue entry. Dates, patronage and the later conservation of the garden are matters of record. What a visitor feels in the shade of the platform is not.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName:
              "Public descriptions of Humayun's Tomb (ASI / UNESCO World Heritage listing)",
          form: SourceForm.publication,
          attributedTo:
              'Echoes of India sample desk, summarising public site records',
          note: _publicSummary,
        ),
        reviewStatus: ReviewStatus.approved,
        reviewNote: _sampleReview,
        permission: PublishPermission.publicDomain,
        permissionNote:
            'The underlying site history is drawn from public heritage listings. This preview text was written for Echoes of India and may be shown in the demo.',
      ),
    ),
    Story(
      id: 'safdarjung',
      title: 'The last great garden tomb',
      placeName: "Safdarjung's Tomb",
      neighbourhood: 'Safdarjung',
      city: 'Delhi',
      latitude: 28.5894,
      longitude: 77.2106,
      eraLabel: '18th century',
      kind: StoryKind.documentedHistory,
      contributorName: 'Echoes of India sample desk',
      isSample: true,
      imageAsset: 'assets/images/safdarjung.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Safdarjung’s Tomb',
      excerpt:
          'Built for the nawab Safdarjung, the tomb closes the long Delhi line of garden mausoleums.',
      body:
          'Safdarjung’s Tomb was built in the mid-eighteenth century for Safdarjung, nawab of Awadh. It stands at the western end of what is now Lodhi Road: a domed mausoleum in a walled garden, often called the last of Delhi’s great garden tombs.\n\nThe sandstone is paler and the ornament more crowded than at Humayun’s Tomb, two centuries earlier. Visitors use that contrast as a way to feel how Mughal building changed as the empire’s centre of gravity shifted. The monument is open to the public and maintained as heritage architecture.\n\nTreat the political detail of Safdarjung’s career as a subject for a fuller history. This story only locates the building and the reason people still walk its channels.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName: 'Public monument guides to Safdarjung’s Tomb',
          form: SourceForm.publication,
          attributedTo: 'Echoes of India sample desk',
          note: _publicSummary,
        ),
        reviewStatus: ReviewStatus.approved,
        reviewNote: _sampleReview,
        permission: PublishPermission.publicDomain,
        permissionNote:
            'Preview text about a public monument, written for this demo from published visitor histories.',
      ),
    ),
    Story(
      id: 'lodhi',
      title: 'When the tombs became a park',
      placeName: 'Lodi Gardens',
      neighbourhood: 'Lodhi Estate',
      city: 'Delhi',
      latitude: 28.5931,
      longitude: 77.2197,
      eraLabel: '15th century · still in use',
      kind: StoryKind.communityMemory,
      contributorName: 'Sample narrator · “Meera”',
      isSample: true,
      imageAsset: 'assets/images/lodhi.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Lodi Gardens',
      excerpt:
          'A sample memory of reading under the domes, set beside the older tombs that the lawns now hold.',
      body:
          'Lodi Gardens holds tombs and a mosque from the Sayyid and Lodi decades, before the Mughal city. In the twentieth century the grounds were shaped into a public park. People now jog, picnic and revise for exams between buildings that were once funerary.\n\nThis memory is a sample, written so the app can show a community voice. The narrator is not a real collected speaker. She describes carrying tea to the lawn by the big dome, and learning which tombs were Lodi only after a cousin corrected her. The feeling of a park laid over a necropolis is the point of the memory.\n\nThe dates of the tombs belong to documented history. The evening routine belongs to a neighbourhood, and only to a neighbourhood.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName: 'Composed sample memory, not a recorded interview',
          form: SourceForm.personalMemory,
          attributedTo: 'Sample narrator, labelled Meera for the preview',
          note:
              'Do not cite this as someone’s testimony. It shows how a lived memory would be labelled beside the older architecture.',
        ),
        reviewStatus: ReviewStatus.approved,
        reviewNote:
            '$_sampleReview The memory is clearly marked as a sample narrator, so it was allowed on the preview map.',
        permission: PublishPermission.contributorGranted,
        permissionNote:
            'Preview permission only. No living person has submitted this memory.',
      ),
    ),
    Story(
      id: 'india-gate',
      title: 'Names cut into the arch',
      placeName: 'India Gate',
      neighbourhood: 'Kartavya Path',
      city: 'Delhi',
      latitude: 28.6129,
      longitude: 77.2295,
      eraLabel: '20th century',
      kind: StoryKind.documentedHistory,
      contributorName: 'Echoes of India sample desk',
      isSample: true,
      imageAsset: 'assets/images/india_gate.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · India Gate',
      excerpt:
          'The canopy on Rajpath remembers soldiers who died in the First World War and the Third Anglo-Afghan War. The names are the monument.',
      body:
          'India Gate, designed by Edwin Lutyens, was completed in 1931 as a memorial to soldiers of the British Indian Army who died in the First World War and the Third Anglo-Afghan War. Thousands of names are inscribed on the arch. An eternal flame, Amar Jawan Jyoti, was added after the 1971 war and later moved to the National War Memorial nearby.\n\nThe lawns around the arch have been a place of arrival for families new to the capital: photographs, ice cream, the long view toward Rashtrapati Bhavan. That public habit sits next to a war memorial, and the two uses do not cancel each other.\n\nThis account follows the widely published history of the memorial. It does not try to list campaigns or to speak for the people named in the stone.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName:
              'Public histories of India Gate and the National War Memorial',
          form: SourceForm.publication,
          attributedTo: 'Echoes of India sample desk',
          note: _publicSummary,
        ),
        reviewStatus: ReviewStatus.approved,
        reviewNote: _sampleReview,
        permission: PublishPermission.publicDomain,
        permissionNote:
            'Preview text about a public memorial. The names on the stone remain the primary record.',
      ),
    ),
    Story(
      id: 'nizamuddin',
      title: 'Qawwali at the threshold',
      placeName: 'Nizamuddin Dargah',
      neighbourhood: 'Nizamuddin',
      city: 'Delhi',
      latitude: 28.5913,
      longitude: 77.2419,
      eraLabel: 'Living tradition',
      kind: StoryKind.folklore,
      contributorName: 'Echoes of India sample desk',
      isSample: true,
      imageAsset: 'assets/images/nizamuddin.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Nizamuddin',
      excerpt:
          'A retelling of the devotion people speak of between Hazrat Nizamuddin Auliya and Amir Khusrau — tradition, not a verified chronicle.',
      body:
          'The dargah of Hazrat Nizamuddin Auliya is a Sufi shrine in a dense lane south of the Mathura Road. For centuries visitors have associated it with Amir Khusrau, the poet and disciple buried nearby, and with qawwali sung at the threshold, especially around Thursday evenings.\n\nOne tradition says Khusrau’s language of love and loss shaped how Delhi still sings at this door. Another says the saint’s care for the poor outlasted every court that rose around the river. These are devotional stories. People repeat them because the shrine is alive, not because a panel of historians has certified each episode.\n\nCome to this page as folklore and living religious culture. It is not a ruling on belief, and it is not a claim that every tale told in the lane happened as described.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName:
              'Public retelling of traditions associated with Nizamuddin Auliya and Amir Khusrau',
          form: SourceForm.oralTradition,
          attributedTo:
              'A tradition shared at the dargah, summarised for preview',
          note:
              'This is a respectful summary of a widely told tradition. It is not an interview, a theological opinion, or a historical verification.',
        ),
        reviewStatus: ReviewStatus.approved,
        reviewNote:
            '$_sampleReview Labelled folklore so approval cannot be read as proof.',
        permission: PublishPermission.publicDomain,
        permissionNote:
            'The preview uses a general retelling of a public tradition, not a private recording of a performance.',
      ),
    ),
    Story(
      id: 'qutub',
      title: 'A minar above older stone',
      placeName: 'Qutub Minar',
      neighbourhood: 'Mehrauli',
      city: 'Delhi',
      latitude: 28.5245,
      longitude: 77.1855,
      eraLabel: '12th century onward',
      kind: StoryKind.documentedHistory,
      contributorName: 'Echoes of India sample desk',
      isSample: true,
      imageAsset: 'assets/images/qutub.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Qutb Minar',
      excerpt:
          'The victory tower rises over a courtyard that already held an iron pillar and the remains of earlier temples.',
      body:
          'The Qutub Minar was begun around the close of the twelfth century under Qutb-ud-din Aibak and extended by later sultans of Delhi. It stands in Mehrauli beside the Quwwat-ul-Islam mosque, built in part with carved stone from earlier temple structures. An iron pillar in the courtyard is older than the minar itself.\n\nThe complex is less a single monument than a stack of decisions: conquest, reuse, inscription, and much later conservation. The UNESCO listing treats that layered courtyard as the point, not only the height of the tower.\n\nStories that the pillar “never rusts” because of a miracle, or that a wish made with your back to it will come true, circulate as folklore. They are not part of this historical account.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName: 'Public heritage listings for the Qutb complex',
          form: SourceForm.archive,
          attributedTo:
              'Echoes of India sample desk, from published site histories',
          note: _publicSummary,
        ),
        reviewStatus: ReviewStatus.approved,
        reviewNote: _sampleReview,
        permission: PublishPermission.publicDomain,
        permissionNote:
            'Preview summary of a public archaeological complex. Wish-stories are intentionally left out of this record.',
      ),
    ),
    Story(
      id: 'jama-masjid',
      title: 'A courtyard raised over the market',
      placeName: 'Jama Masjid',
      neighbourhood: 'Shahjahanabad',
      city: 'Delhi',
      latitude: 28.6507,
      longitude: 77.2334,
      eraLabel: '17th century',
      kind: StoryKind.documentedHistory,
      contributorName: 'Echoes of India sample desk',
      isSample: true,
      imageAsset: 'assets/images/jama_masjid.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Jama Masjid, Delhi',
      excerpt:
          'Shah Jahan’s congregational mosque still looks down the lanes of the old city it was built to anchor.',
      body:
          'The Jama Masjid of Shahjahanabad was built in the middle of the seventeenth century for the new Mughal capital of Shah Jahan. Its courtyard, striped minarets and steps face the lanes that became Chandni Chowk and the wholesale markets of the old city.\n\nThe mosque is a working place of prayer as well as a monument visitors climb. That double life matters: the building is not a vacant shell, and a story about it has to leave room for the people who use it every day.\n\nThis orientation follows published histories of the mosque’s founding. It does not describe ritual, and it does not speak for the households in the lanes below the steps.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName:
              'Published histories of Shahjahanabad and the Jama Masjid',
          form: SourceForm.publication,
          attributedTo: 'Echoes of India sample desk',
          note: _publicSummary,
        ),
        reviewStatus: ReviewStatus.approved,
        reviewNote: _sampleReview,
        permission: PublishPermission.publicDomain,
        permissionNote:
            'Preview text about a public monument. Permission to photograph worshippers is a separate question and is not granted here.',
      ),
    ),
    Story(
      id: 'chandni',
      category: PlaceCategory.food,
      title: 'The lane that kept a sweet shop’s hours',
      placeName: 'Chandni Chowk',
      neighbourhood: 'Shahjahanabad',
      city: 'Delhi',
      latitude: 28.6562,
      longitude: 77.2303,
      eraLabel: 'Living city',
      kind: StoryKind.communityMemory,
      contributorName: 'Sample narrator · “Farid”',
      isSample: true,
      imageAsset: 'assets/images/chandni.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Chandni Chowk',
      excerpt:
          'A sample memory of a family mithai counter, set in a market whose Mughal plan is still visible under the wires.',
      body:
          'Chandni Chowk was laid out as the principal market of Shahjahanabad, running from the Red Fort toward Fatehpuri Masjid. The moonlight the name remembers has to compete now with signboards, cycle rickshaws and the smell of frying.\n\nIn this sample memory, a narrator called Farid describes a sweet shop that opened before the cloth market and closed when the nearby mosque’s night prayer ended. He talks about jalebi syrup on school uniforms and about an uncle who could price cardamom by crushing one seed. Farid is not a real interviewee. The shop is a composite, so the screen can show a neighbourhood voice with honest labelling.\n\nThe market’s Mughal plan is documented history. The shop hours are a memory, and a sample one.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName: 'Composed sample memory, not a recorded interview',
          form: SourceForm.personalMemory,
          attributedTo: 'Sample narrator, labelled Farid for the preview',
          note:
              'The market’s origin is a matter of published history. The shopkeeper’s routine was written for the interface.',
        ),
        reviewStatus: ReviewStatus.approved,
        reviewNote: _sampleReview,
        permission: PublishPermission.contributorGranted,
        permissionNote:
            'Preview permission only. No shopkeeper has granted rights, because no shopkeeper was interviewed.',
      ),
    ),
    Story(
      id: 'red-fort',
      title: 'A flag, a monsoon, a story people add',
      placeName: 'Red Fort',
      neighbourhood: 'Shahjahanabad',
      city: 'Delhi',
      latitude: 28.6562,
      longitude: 77.2410,
      eraLabel: 'Told, not dated',
      kind: StoryKind.folklore,
      contributorName: 'Sample contributor · R. Kapoor',
      isSample: true,
      imageAsset: 'assets/images/red_fort.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Red Fort, Delhi',
      excerpt:
          'A sample folk motif about the fort in heavy rain. Pending, because a tale still needs a named tradition before it is published.',
      body:
          'The Red Fort, Lal Qila, was the palace-citadel of Shahjahanabad. Its walls, courts and later barracks carry a documented imperial and colonial history, including the moment in 1947 when the national flag was raised here.\n\nThis particular story is something else, and it should stay labelled as such. A sample contributor offers a family saying: that if the first monsoon rain finds the flag heavy and silent, the lane outside will have a good trading year. No published collection of Delhi folklore was cited for the saying. It may be a household invention. That is allowed in Echoes of India — and it has to look like what it is.\n\nUntil an editor can see a source, or the contributor agrees to mark it strictly as a private saying, it waits in the review queue and does not appear on the public map.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName: 'Uncited family saying, submitted as a sample',
          form: SourceForm.oralTradition,
          attributedTo: 'Sample contributor R. Kapoor',
          note:
              'No collection, recording or neighbourhood elder is named. The fort’s documented history is deliberately not used to prop this saying up.',
        ),
        reviewStatus: ReviewStatus.pending,
        reviewNote:
            'Waiting in the preview queue. Publishing it now would let a private motif borrow the authority of the fort.',
        permission: PublishPermission.contributorGranted,
        permissionNote:
            'The sample contributor says the wording is theirs to share. Permission does not make the saying old.',
      ),
    ),
    Story(
      id: 'agrasen',
      title: 'The stepwell that kept its own weather',
      placeName: 'Agrasen ki Baoli',
      neighbourhood: 'Connaught Place',
      city: 'Delhi',
      latitude: 28.6260,
      longitude: 77.2250,
      eraLabel: 'Told about a medieval well',
      kind: StoryKind.folklore,
      contributorName: 'Sample contributor · L. Das',
      isSample: true,
      imageAsset: 'assets/images/agrasen.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Agrasen ki Baoli',
      excerpt:
          'Visitors say the air changes on the way down. This telling stays pending until the tradition is pinned to a source.',
      body:
          'Agrasen ki Baoli is a stepwell hidden between the newer blocks near Connaught Place. The stone flights drop through several storeys to a dark pool. Most architectural notes place the surviving well in the medieval period, later than any life of Maharaja Agrasen himself. The popular name carries a legend the masonry does not confirm.\n\nIn the sample telling, people claim that a voice climbs the steps ahead of you on hot afternoons, and that the well makes its own weather. Delhi does tell stories about baolis. This draft does not yet say which telling it follows, or who repeated it.\n\nThe stepwell as a place can be described from public architecture guides. The voice on the stairs cannot, not from this submission. The review desk keeps them apart.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName: 'Sample submission, tradition not yet identified',
          form: SourceForm.oralTradition,
          attributedTo: 'Sample contributor L. Das',
          note:
              'The architectural frame is public knowledge. The haunting is an unsourced sample, labelled folklore on purpose.',
        ),
        reviewStatus: ReviewStatus.pending,
        reviewNote:
            'Pending. The place is real. The episode needs a named tradition or a clear “invented for this visit” label before it is published.',
        permission: PublishPermission.contributorGranted,
        permissionNote:
            'Contributor permission is recorded separately, and it is already marked as granted for this sample.',
      ),
    ),
    Story(
      id: 'mehrauli',
      title: 'A photograph I cannot place',
      placeName: 'Mehrauli Archaeological Park',
      neighbourhood: 'Mehrauli',
      city: 'Delhi',
      latitude: 28.5196,
      longitude: 77.1848,
      eraLabel: 'Undated',
      kind: StoryKind.communityMemory,
      contributorName: 'Sample contributor · Anonymous',
      isSample: true,
      imageAsset: 'assets/images/mehrauli.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Mehrauli',
      excerpt:
          'A sample memory with no clear right to publish an old photograph. It stays pending for that reason alone.',
      body:
          'Mehrauli Archaeological Park spreads around the Qutub complex: tombs, a stepwell, mosque walls, and the ordinary undergrowth of a city that kept building on itself. Jamali Kamali, Balban’s tomb and the later colonial additions sit within walking distance.\n\nThis sample submission describes a picnic and attaches, in words, a photograph of a couple the contributor cannot name. They are not sure whether a relative took it or whether it was found in a borrowed album. The memory of sitting on a warm wall is ordinary and fine. The photograph is the problem.\n\nEchoes of India separates those facts. A gentle memory can still be the wrong thing to publish if the people in it have not agreed.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName: 'Sample memory plus an uncleared photograph',
          form: SourceForm.personalMemory,
          attributedTo: 'Sample contributor, name withheld',
          note:
              'Written to show a permission problem. No real photograph of private people is included.',
        ),
        reviewStatus: ReviewStatus.pending,
        reviewNote:
            'Cannot be approved while permission is unclear. This is a rights question, not a judgement of the picnic.',
        permission: PublishPermission.unclear,
        permissionNote:
            'The contributor cannot say who owns the photograph or whether the people in it agreed to be shown.',
      ),
    ),
    Story(
      id: 'purana-qila',
      title: 'Indraprastha, stated too certainly',
      placeName: 'Purana Qila',
      neighbourhood: 'Mathura Road',
      city: 'Delhi',
      latitude: 28.6096,
      longitude: 77.2436,
      eraLabel: 'Claim rejected',
      kind: StoryKind.documentedHistory,
      contributorName: 'Sample contributor · K. Menon',
      isSample: true,
      imageAsset: 'assets/images/purana_qila.jpg',
      imageCredit: 'Photograph via Wikimedia Commons · Purana Qila',
      excerpt:
          'A sample submission that treats a debated identification as settled fact. The preview desk holds it back.',
      body:
          'Purana Qila, the “old fort”, was raised in the sixteenth century under Humayun and Sher Shah Suri. Its gates and mosque are visible history. Excavations in the lawns have produced earlier material, and some readers of the Mahabharata have hoped to find Indraprastha here.\n\nThe sample submission says the fort is Indraprastha, full stop, and that a particular trench “proved” the epic city in a single season. That is more certainty than the public archaeological record supports. The identification is debated. An Echoes of India history page does not get to flatten a debate into a plaque.\n\nThe fort remains on the map through other, more careful stories if an editor writes them. This draft stays in the rejected pile so the reason is visible: over-claiming, not a dislike of the place.',
      provenance: Provenance(
        attribution: Attribution(
          sourceName:
              'Sample submission citing “a news clipping” with no title',
          form: SourceForm.publication,
          attributedTo: 'Sample contributor K. Menon',
          note:
              'A publication was claimed and not identified. The preview uses this gap on purpose.',
        ),
        reviewStatus: ReviewStatus.rejected,
        reviewNote:
            'Held back. The fort’s sixteenth-century history is not in dispute. This draft presents a debated ancient identification as settled, without a citable source.',
        permission: PublishPermission.contributorGranted,
        permissionNote:
            'The contributor allowed the text to be reviewed. Permission was not the reason for rejection.',
      ),
    ),
    _sample(
      's-brass',
      PlaceCategory.markets,
      StoryKind.communityMemory,
      'The scale nobody replaced',
      'A utensil shop',
      'Chawri Bazar',
      28.6493,
      77.23,
      'a shopkeeper keeps the brass weighing scale a grandparent used.',
    ),
    _sample(
      's-repair',
      PlaceCategory.markets,
      StoryKind.communityMemory,
      'Radios waiting on a shelf',
      'A repair stall',
      'Lajpat Nagar',
      28.5677,
      77.2433,
      'a repairer holds on to radios their owners never collected.',
    ),
    _sample(
      's-tea',
      PlaceCategory.food,
      StoryKind.communityMemory,
      'The first kettle of the morning',
      'A tea stall',
      'Kamla Nagar',
      28.6814,
      77.203,
      'regulars know the day has begun when the ginger hits the kettle.',
    ),
    _sample(
      's-pickle',
      PlaceCategory.food,
      StoryKind.communityMemory,
      'Jars on the winter roof',
      'A home kitchen',
      'Karol Bagh',
      28.6519,
      77.1909,
      'three households share one rooftop to sun their pickles.',
    ),
    _sample(
      's-potter',
      PlaceCategory.crafts,
      StoryKind.communityMemory,
      'Clay before the festival',
      'A potter’s yard',
      'Uttam Nagar',
      28.6215,
      77.0553,
      'a family starts shaping lamps while the rains are still ending.',
    ),
    _sample(
      's-sign',
      PlaceCategory.crafts,
      StoryKind.communityMemory,
      'Letters painted by hand',
      'A sign painter’s corner',
      'Paharganj',
      28.6448,
      77.2127,
      'a painter can name the shops that still carry their lettering.',
    ),
    _sample(
      's-blue',
      PlaceCategory.streets,
      StoryKind.communityMemory,
      'Turn left at the blue door',
      'A narrow lane',
      'Hauz Khas Village',
      28.5535,
      77.1943,
      'neighbours give directions by a door that has been repainted many times.',
    ),
    _sample(
      's-tree',
      PlaceCategory.streets,
      StoryKind.folklore,
      'The tree that takes messages',
      'A shaded corner',
      'Civil Lines',
      28.68,
      77.224,
      'children claim a wish whispered to this tree travels down the lane.',
    ),
    _sample(
      's-bench',
      PlaceCategory.community,
      StoryKind.communityMemory,
      'The evening bench',
      'A neighbourhood park',
      'Chittaranjan Park',
      28.5389,
      77.2496,
      'elders trade stories of arriving in the colony.',
    ),
    _sample(
      's-library',
      PlaceCategory.community,
      StoryKind.communityMemory,
      'A shelf anyone can borrow from',
      'A reading corner',
      'Jangpura',
      28.583,
      77.243,
      'neighbours leave books with notes inside for the next reader.',
    ),
  ];
}

/// A short demonstration stroll along Lodhi Road, from Safdarjung toward India Gate.
const List<String> walkStoryIds = ['safdarjung', 'lodhi', 'india-gate'];

/// An everyday-place placeholder. Every word of the account is invented.
Story _sample(
  String id,
  PlaceCategory category,
  StoryKind kind,
  String title,
  String placeName,
  String neighbourhood,
  double latitude,
  double longitude,
  String line,
) {
  return Story(
    id: id,
    category: category,
    kind: kind,
    title: title,
    placeName: placeName,
    neighbourhood: neighbourhood,
    city: 'Delhi',
    latitude: latitude,
    longitude: longitude,
    eraLabel: 'Undated sample',
    contributorName: 'Echoes of India sample desk',
    isSample: true,
    excerpt: 'Invented sample: $line',
    body:
        'This is an invented example, not a real account. No person, shop or group in $neighbourhood told it.\n\nImagine that $line',
    provenance: const Provenance(
      attribution: Attribution(
        sourceName: 'Invented for this demo',
        form: SourceForm.illustrative,
        attributedTo: 'Echoes of India sample desk',
        note: 'Placeholder to show the format. Replace with a collected story.',
      ),
      reviewStatus: ReviewStatus.approved,
      reviewNote: 'Approved for display as a labelled sample only.',
      permission: PublishPermission.contributorGranted,
      permissionNote: 'Demo text written for Echoes of India.',
    ),
  );
}
