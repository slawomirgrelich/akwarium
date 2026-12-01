import '../data/species_catalog.dart';
import '../data/species_catalog_en.dart';
import '../models/species_models.dart';

enum SpeciesSearchGroup {
  all,
  catfish,
  schooling,
  cichlids,
  labyrinthLivebearers,
  invertebrates,
  plants,
}

const Map<String, List<String>> speciesSearchAliases = {
  'black-venezuela-cory': [
    'wezel',
    'wenezuela',
    'wenezuelski',
    'black venezuela',
    'corydoras aeneus black',
    'osteogaster aenea',
  ],
  'bronze-cory': ['corydoras aeneus', 'osteogaster aenea', 'kirys spizowy'],
  'corydoras': ['kirys', 'kirysek pstry', 'peppered cory'],
  'sterbai-cory': ['kirys', 'kirysek sterby', 'sterba cory'],
  'panda-cory': ['kirys panda', 'kirysek panda'],
  'bristlenose-pleco': [
    'zbrojnik niebieski',
    'glonojad',
    'glonojad niebieski',
    'ancistrus',
    'bushynose pleco',
  ],
  'otocinclus': ['oto', 'otosek', 'otocinclus affinis', 'otocinclus'],
  'red-neon': ['neon czerwony', 'cardinal tetra', 'kardynałek'],
  'neon-tetra': ['neon', 'neon innesa', 'neon niebieski'],
  'black-neon': ['neon czarny'],
  'harlequin-rasbora': ['razbora', 'rasbora klinowa'],
  'cherry-shrimp': [
    'red cherry',
    'neocaridina',
    'krewetka czerwona',
  ],
  'betta': ['bojownik', 'bojownik syjamski', 'betta splendens'],
  'zebra-danio': ['danio', 'danio pręgowane', 'zebra fish'],
};

String normalizeSpeciesSearch(String input) {
  var text = input.toLowerCase();
  const replacements = {
    'ą': 'a',
    'ć': 'c',
    'ę': 'e',
    'ł': 'l',
    'ń': 'n',
    'ó': 'o',
    'ś': 's',
    'ź': 'z',
    'ż': 'z',
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'ã': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ô': 'o',
    'ö': 'o',
    'ú': 'u',
    'ü': 'u',
    'û': 'u',
    'ñ': 'n',
    'ý': 'y',
    'ÿ': 'y',
  };
  for (final entry in replacements.entries) {
    text = text.replaceAll(entry.key, entry.value);
  }
  return text
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');
}

List<Species> searchSpeciesCatalog(
  String query, {
  SpeciesSearchGroup group = SpeciesSearchGroup.all,
  int? limit,
}) {
  final matches = <({Species species, int score})>[];
  for (final species in speciesCatalog) {
    if (!speciesMatchesGroup(species, group)) continue;
    final score = speciesSearchScore(species, query);
    if (score == null) continue;
    matches.add((species: species, score: score));
  }
  matches.sort((first, second) {
    final byScore = second.score.compareTo(first.score);
    if (byScore != 0) return byScore;
    return first.species.namePl.compareTo(second.species.namePl);
  });
  final result = matches.map((match) => match.species);
  return (limit == null ? result : result.take(limit)).toList(growable: false);
}

int? speciesSearchScore(Species species, String query) {
  final normalizedQuery = normalizeSpeciesSearch(query);
  if (normalizedQuery.isEmpty) return 0;
  final englishName = speciesNamesEn[species.id] ?? '';
  final categoryTerms = switch (species.category) {
    SpeciesCategory.fish => 'ryba fish',
    SpeciesCategory.plant => 'roslina plant roslina wodna aquatic plant',
    SpeciesCategory.invertebrate =>
      'bezkregowiec invertebrate krewetka shrimp slimak snail rak crayfish krab crab',
  };
  final values = [
    species.namePl,
    species.nameLatin,
    englishName,
    ...species.varieties,
    ...?speciesSearchAliases[species.id],
    species.description,
    categoryTerms,
    species.swimmingZone.name,
  ];
  return textSearchScore(values.join(' '), normalizedQuery);
}

bool speciesMatchesGroup(Species species, SpeciesSearchGroup group) {
  if (group == SpeciesSearchGroup.all) return true;
  if (group == SpeciesSearchGroup.plants) {
    return species.category == SpeciesCategory.plant;
  }
  if (group == SpeciesSearchGroup.invertebrates) {
    return species.category == SpeciesCategory.invertebrate;
  }
  if (species.category != SpeciesCategory.fish) return false;
  final text = normalizeSpeciesSearch(
    '${species.namePl} ${species.nameLatin} ${speciesSearchAliases[species.id]?.join(' ')}',
  );
  return switch (group) {
    SpeciesSearchGroup.catfish =>
      _containsAny(text, const [
        'kirysek',
        'kirys',
        'corydoras',
        'osteogaster',
        'zbrojnik',
        'pleco',
        'ancistrus',
        'otocinclus',
        'otosek',
        'sumnik',
        'sum',
        'piskorek',
        'loach',
        'synodontis',
      ]),
    SpeciesSearchGroup.schooling =>
      _containsAny(text, const [
        'neon',
        'razbora',
        'rasbora',
        'tetra',
        'bystrzyk',
        'zwinnik',
        'danio',
        'kardynalek',
        'brzanka',
        'barb',
        'tecza',
        'rainbow',
      ]),
    SpeciesSearchGroup.cichlids =>
      _containsAny(text, const [
        'pielegnic',
        'cichlid',
        'skalar',
        'paletka',
        'ramirezi',
        'apistogramma',
        'discus',
        'symphysodon',
        'muszlowiec',
      ]),
    SpeciesSearchGroup.labyrinthLivebearers =>
      _containsAny(text, const [
        'bojownik',
        'betta',
        'gurami',
        'pretnik',
        'gourami',
        'gupik',
        'molinez',
        'molly',
        'mieczyk',
        'platy',
        'platka',
        'zyworod',
        'poecilia',
        'xiphophorus',
      ]),
    SpeciesSearchGroup.all ||
    SpeciesSearchGroup.invertebrates ||
    SpeciesSearchGroup.plants => false,
  };
}

bool matchesSpeciesText(Iterable<String> values, String query) =>
    textSearchScore(values.where((value) => value.trim().isNotEmpty).join(' '),
        normalizeSpeciesSearch(query)) !=
    null;

int? textSearchScore(String source, String normalizedQuery) {
  final query = normalizeSpeciesSearch(normalizedQuery);
  if (query.isEmpty) return 0;
  final normalizedSource = normalizeSpeciesSearch(source);
  if (normalizedSource.isEmpty) return null;
  final sourceTokens = normalizedSource.split(' ');
  final queryTokens = query.split(' ');
  var score = 0;
  for (final queryToken in queryTokens) {
    var best = 0;
    for (final sourceToken in sourceTokens) {
      final tokenScore = _tokenScore(sourceToken, queryToken);
      if (tokenScore > best) best = tokenScore;
      if (best == 120) break;
    }
    if (best == 0) return null;
    score += best;
  }
  if (normalizedSource == query) score += 200;
  if (normalizedSource.startsWith(query)) score += 80;
  if (normalizedSource.contains(query)) score += 40;
  return score;
}

int _tokenScore(String candidate, String query) {
  if (candidate == query) return 120;
  if (candidate.startsWith(query)) return 100;
  if (candidate.contains(query)) return 80;
  if (query.startsWith(candidate) && candidate.length >= 4) return 60;
  if (query.length < 4) return 0;
  final tolerance = query.length <= 5
      ? 2
      : query.length <= 8
      ? 2
      : 3;
  for (final length in [query.length - 1, query.length, query.length + 1]) {
    if (length <= 0 || length > candidate.length) continue;
    for (var index = 0; index <= candidate.length - length; index++) {
      if (_distanceWithin(
            candidate.substring(index, index + length),
            query,
            tolerance,
          ) <=
          tolerance) {
        return 35;
      }
    }
  }
  return 0;
}

int _distanceWithin(String left, String right, int maximum) {
  if ((left.length - right.length).abs() > maximum) return maximum + 1;
  var previous = List<int>.generate(right.length + 1, (index) => index);
  for (var leftIndex = 1; leftIndex <= left.length; leftIndex++) {
    final current = List<int>.filled(right.length + 1, 0);
    current[0] = leftIndex;
    var rowMinimum = current[0];
    for (var rightIndex = 1; rightIndex <= right.length; rightIndex++) {
      final substitutionCost =
          left[leftIndex - 1] == right[rightIndex - 1] ? 0 : 1;
      current[rightIndex] = [
        current[rightIndex - 1] + 1,
        previous[rightIndex] + 1,
        previous[rightIndex - 1] + substitutionCost,
      ].reduce((first, second) => first < second ? first : second);
      if (current[rightIndex] < rowMinimum) {
        rowMinimum = current[rightIndex];
      }
    }
    if (rowMinimum > maximum) return maximum + 1;
    previous = current;
  }
  return previous.last;
}

bool _containsAny(String value, List<String> needles) =>
    needles.any(value.contains);
