import '../services/lesson_finder.dart';
import 'library.dart';

/// News words that point to the lessons explaining them.
class NewsTopic {
  const NewsTopic(
    this.words,
    this.lessonIds, {
    this.notIn = const {},
    this.headlineOnly = false,
  });

  /// Whole words or phrases, lowercase ("g20", "trade deal").
  final List<String> words;

  /// Best lesson first.
  final List<String> lessonIds;

  /// News categories where these words mean something else (e.g. "Sri
  /// Lanka" in a cricket story is not about India's neighbours).
  final Set<String> notIn;

  /// Words so common that they only count in the headline (a summary's
  /// "law enforcement" in a US story isn't about Indian laws).
  final bool headlineOnly;
}

/// 📚 Hand-picked: what to read to understand a news story. Earlier topics
/// win, so the specific ones come before the general ones.
const List<NewsTopic> newsTopics = [
  // Space and science
  NewsTopic(
    [
      'gaganyaan',
      'chandrayaan',
      'aditya-l1',
      'aditya l1',
      'mangalyaan',
      'moon mission',
      'mars mission',
    ],
    ['bkj-science-6', 'bkj-science-5'],
  ),
  NewsTopic(
    [
      'isro',
      'satellite',
      'satellites',
      'rocket',
      'space agency',
      'sriharikota',
      'pslv',
      'gslv',
      'lvm3',
      'space station',
      'astronaut',
      'astronauts',
      'spacecraft',
    ],
    ['bkj-science-5', 'bkj-science-6'],
  ),
  NewsTopic(
    [
      'meteor',
      'asteroid',
      'comet',
      'eclipse',
      'planet',
      'planets',
      'solar system',
      'nasa',
      'galaxy',
    ],
    ['gk-world-geo-1', 'gk-world-geo-2'],
  ),
  NewsTopic(
    ['fossil', 'fossils', 'dinosaur'],
    ['gk-world-geo-3', 'gk-world-geo-4'],
  ),
  NewsTopic(
    ['earthquake', 'volcano', 'tsunami', 'tectonic'],
    ['gk-world-geo-4'],
  ),
  NewsTopic(
    ['drdo', 'missile', 'missiles', 'brahmos', 'agni'],
    ['bkj-science-7', 'bkj-def-1'],
  ),
  NewsTopic(['nuclear', 'atomic', 'reactor'], ['bkj-science-8']),
  NewsTopic(
    [
      'aadhaar',
      'digital india',
      'upi',
      'cyber',
      'ai',
      'artificial intelligence',
      'semiconductor',
      'semiconductors',
    ],
    ['bkj-science-9'],
  ),
  NewsTopic(['ayurveda', 'ayush', 'yoga'], ['bkj-science-3']),

  // Sports
  NewsTopic(['paralympic', 'paralympics', 'para athlete'], ['bkj-sports-9']),
  NewsTopic(['olympic', 'olympics', 'ioc'], ['gk-wsports-1', 'bkj-sports-7']),
  NewsTopic(['chess', 'grandmaster', 'fide'], ['bkj-sports-2', 'gk-wsports-6']),
  NewsTopic(
    [
      'cricket',
      'odi',
      'odis',
      'ipl',
      't20',
      't20i',
      'test match',
      'bcci',
      'icc',
      'wicket',
      'wickets',
      'kohli',
      'rohit',
      'bumrah',
    ],
    ['bkj-sports-3', 'gk-wsports-4'],
  ),
  NewsTopic(['hockey'], ['bkj-sports-5']),
  NewsTopic(
    ['football', 'fifa', 'isl', 'super league'],
    ['bkj-sports-6', 'gk-wsports-3'],
  ),
  NewsTopic(['tennis', 'wimbledon', 'grand slam'], ['gk-wsports-5']),
  NewsTopic(
    [
      'badminton',
      'boxing',
      'athletics',
      'javelin',
      'shooting',
      'archery',
      'weightlifting',
    ],
    ['bkj-sports-8'],
  ),
  NewsTopic(['wrestling', 'kabaddi'], ['bkj-sports-2', 'bkj-sports-1']),
  NewsTopic(['khel ratna', 'arjuna award', 'dronacharya'], ['bkj-sports-10']),

  // India and the world
  NewsTopic(
    [
      'g20',
      'g7',
      'brics',
      'sco',
      'quad',
      'asean',
      'saarc',
      'commonwealth',
      'bimstec',
    ],
    ['bkj-world-6', 'bkj-world-4'],
  ),
  NewsTopic(
    [
      'united nations',
      'un security council',
      'unsc',
      'unga',
      'un general assembly',
    ],
    ['bkj-world-5'],
  ),
  NewsTopic(
    [
      'fta',
      'free trade',
      'trade deal',
      'trade pact',
      'trade agreement',
      'cepa',
      'tariff',
      'tariffs',
      'exports',
      'imports',
      'trade',
    ],
    ['bkj-econ-8', 'gk-economy-10'],
  ),
  NewsTopic(['wto', 'imf', 'world bank'], ['gk-economy-10']),
  NewsTopic(
    [
      'bangladesh',
      'nepal',
      'bhutan',
      'sri lanka',
      'myanmar',
      'pakistan',
      'maldives',
      'afghanistan',
      'china',
    ],
    ['bkj-world-1', 'bkj-world-2'],
    notIn: {'Sports'},
  ),
  NewsTopic(
    [
      'strategic partnership',
      'bilateral',
      'foreign minister',
      'external affairs',
      'diplomatic',
      'diplomacy',
      'ties',
    ],
    ['bkj-world-4', 'bkj-world-10'],
    notIn: {'Sports'},
  ),
  NewsTopic(
    ['diaspora', 'nri', 'nris', 'indian-origin', 'indian origin'],
    ['bkj-world-8'],
  ),
  NewsTopic(
    [
      'climate',
      'ipcc',
      'cop28',
      'cop29',
      'cop30',
      'cop31',
      'global warming',
      'net zero',
      'emissions',
      'carbon',
    ],
    ['bkj-world-9', 'gk-world-geo-6'],
  ),

  // Nature
  NewsTopic(
    [
      'solar power',
      'solar energy',
      'renewable',
      'renewables',
      'green hydrogen',
      'wind energy',
      'electric vehicle',
      'electric vehicles',
    ],
    ['bkj-env-9'],
  ),
  NewsTopic(
    [
      'tiger',
      'tigers',
      'leopard',
      'leopards',
      'elephant',
      'elephants',
      'cheetah',
      'cheetahs',
      'lion',
      'lions',
      'rhino',
      'wildlife',
    ],
    ['bkj-env-4', 'bkj-env-2'],
  ),
  NewsTopic(
    [
      'national park',
      'sanctuary',
      'ramsar',
      'wetland',
      'wetlands',
      'biosphere',
    ],
    ['bkj-env-3', 'bkj-env-5'],
  ),
  NewsTopic(
    ['pollution', 'air quality', 'aqi', 'smog', 'plastic', 'stubble'],
    ['bkj-env-8'],
  ),
  NewsTopic(['forest', 'forests', 'deforestation'], ['bkj-env-1']),
  NewsTopic(
    ['monsoon', 'rainfall', 'imd', 'heatwave', 'heat wave'],
    ['gk-geography-6'],
  ),
  NewsTopic(['cyclone', 'cyclones'], ['gk-world-geo-6', 'bkj-def-9']),
  NewsTopic(
    ['flood', 'floods', 'landslide', 'landslides', 'ndrf'],
    ['bkj-def-9'],
  ),
  NewsTopic(
    ['himalaya', 'himalayas', 'himalayan', 'glacier', 'glaciers'],
    ['gk-geography-2'],
  ),
  NewsTopic(
    ['ganga', 'yamuna', 'brahmaputra', 'river', 'rivers', 'water treaty'],
    ['gk-geography-4', 'gk-geography-5'],
  ),

  // Economy
  NewsTopic(['gst', 'income tax', 'tax', 'taxes'], ['gk-economy-7']),
  NewsTopic(['budget', 'fiscal deficit', 'finance minister'], ['gk-economy-6']),
  NewsTopic(
    ['rbi', 'reserve bank', 'repo rate', 'monetary policy'],
    ['gk-economy-3'],
  ),
  NewsTopic(['inflation', 'price rise', 'cpi'], ['gk-economy-5']),
  NewsTopic(['gdp', 'economic growth'], ['gk-economy-1', 'bkj-econ-10']),
  NewsTopic(
    [
      'farmer',
      'farmers',
      'agriculture',
      'crop',
      'crops',
      'msp',
      'kharif',
      'rabi',
      'irrigation',
    ],
    ['bkj-econ-1', 'bkj-econ-2'],
  ),
  NewsTopic(
    ['startup', 'startups', 'start-up', 'start-ups', 'msme', 'msmes'],
    ['bkj-econ-6'],
  ),
  NewsTopic(
    [
      'railway',
      'railways',
      'vande bharat',
      'highway',
      'expressway',
      'airport',
      'metro',
    ],
    ['bkj-econ-7'],
  ),
  NewsTopic(
    ['bank', 'banks', 'banking', 'digital payment', 'digital payments'],
    ['gk-economy-4', 'bkj-econ-9'],
  ),
  NewsTopic(
    ['unemployment', 'jobs', 'employment'],
    ['bkj-econ-10', 'gk-economy-9'],
  ),
  NewsTopic(['poverty', 'welfare scheme'], ['gk-economy-9']),

  // Democracy
  NewsTopic(
    [
      'election',
      'elections',
      'election commission',
      'poll',
      'polls',
      'voter',
      'voters',
      'voting',
      'bypoll',
      'bypolls',
    ],
    ['bkj-demo-1'],
  ),
  NewsTopic(
    [
      'lok sabha',
      'rajya sabha',
      'parliament',
      'mps',
      'winter session',
      'monsoon session',
      'budget session',
    ],
    ['bkj-demo-2', 'gk-polity-8'],
  ),
  NewsTopic(
    ['supreme court', 'high court', 'cji', 'verdict'],
    ['bkj-demo-5', 'bkj-demo-6'],
  ),
  NewsTopic(
    ['constitutional', 'amendment', 'constitution'],
    ['gk-polity-1', 'bkj-demo-4'],
  ),
  NewsTopic(['fundamental rights', 'fundamental right'], ['gk-polity-4']),
  NewsTopic(['panchayat', 'panchayats', 'municipal'], ['gk-polity-10']),
  NewsTopic(
    ['assembly', 'chief minister', 'governor', 'state government'],
    ['bkj-demo-9'],
    headlineOnly: true,
  ),
  NewsTopic(
    ['law', 'laws', 'act', 'acts', 'legislation'],
    ['bkj-demo-8'],
    headlineOnly: true,
  ),

  // Defence
  NewsTopic(
    ['navy', 'naval', 'warship', 'coast guard', 'submarine'],
    ['bkj-def-2'],
  ),
  NewsTopic(
    ['air force', 'iaf', 'fighter jet', 'rafale', 'tejas'],
    ['bkj-def-3'],
  ),
  NewsTopic(['army', 'soldiers', 'jawans'], ['bkj-def-1']),
  NewsTopic(
    ['gallantry', 'param vir', 'shaurya chakra', 'kirti chakra'],
    ['bkj-def-5'],
  ),
  NewsTopic(['bsf', 'crpf', 'itbp', 'cisf'], ['bkj-def-7']),

  // Culture and honours
  NewsTopic(['heritage site', 'world heritage', 'unesco'], ['bkj-culture-7']),
  NewsTopic(
    [
      'festival',
      'diwali',
      'holi',
      'kumbh',
      'pongal',
      'durga puja',
      'eid',
      'onam',
    ],
    ['bkj-culture-9'],
  ),
  NewsTopic(['padma', 'bharat ratna'], ['bkj-states-2']),
  NewsTopic(['sahitya akademi', 'jnanpith', 'booker'], ['bkj-lit-8']),
  NewsTopic(['film', 'films', 'cinema', 'oscar', 'oscars'], ['bkj-lit-10']),
];

/// When no news word matches, Boojho's lesson finder may still find a
/// lesson; it must be at least this sure (lower gave silly matches).
const int newsFinderMinScore = 150;

final Map<String, RegExp> _patterns = {};

bool _has(String text, String word) {
  final pattern = _patterns.putIfAbsent(
    word,
    () => RegExp('(?<![a-z0-9])${RegExp.escape(word)}(?![a-z0-9])'),
  );
  return pattern.hasMatch(text);
}

String _clean(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[’‘`]'), "'")
    .replaceAll(RegExp("'s\\b"), '');

/// 📚 The lessons that explain a news story, best first (at most [limit]).
/// Words in the headline count before words in the summary.
List<LessonMatch> lessonsForNews({
  required String headline,
  String summary = '',
  String category = '',
  required List<Course> courses,
  int limit = 2,
}) {
  final byId = <String, LessonMatch>{};
  for (final course in courses) {
    for (var i = 0; i < course.lessons.length; i++) {
      byId.putIfAbsent(course.lessons[i].id, () => LessonMatch(course, i, 0));
    }
  }

  final picked = <LessonMatch>[];
  void add(LessonMatch? m) {
    if (m == null || picked.length >= limit) return;
    if (picked.any((p) => p.lesson.id == m.lesson.id)) return;
    picked.add(m);
  }

  // The headline's topics first, then the summary's.
  final texts = [_clean(headline), _clean(summary)];
  for (var t = 0; t < texts.length; t++) {
    final text = texts[t];
    if (text.isEmpty) continue;
    final hits = [
      for (final topic in newsTopics)
        if (!topic.notIn.contains(category) &&
            (t == 0 || !topic.headlineOnly) &&
            topic.words.any((w) => _has(text, w)))
          topic,
    ];
    // The best lesson of each topic, then the second ones.
    for (var rank = 0; rank < 2; rank++) {
      for (final topic in hits) {
        if (rank < topic.lessonIds.length) add(byId[topic.lessonIds[rank]]);
      }
    }
  }

  if (picked.length < limit) {
    final found = LessonFinder.find(headline, courses, limit: 3);
    for (final m in found) {
      if (m.score >= newsFinderMinScore) add(m);
    }
  }
  return picked;
}
