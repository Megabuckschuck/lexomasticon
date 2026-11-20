// Flags American spellings so the library stays British. Report only: the
// author decides; nothing is changed. Pure Dart.

typedef SpellingHit = ({String us, String uk});

/// Common American forms and their British spelling (lowercase).
const Map<String, String> kAmericanToBritish = <String, String>{
  'color': 'colour',
  'colors': 'colours',
  'colored': 'coloured',
  'coloring': 'colouring',
  'colorful': 'colourful',
  'colorless': 'colourless',
  'favor': 'favour',
  'favors': 'favours',
  'favorite': 'favourite',
  'favorites': 'favourites',
  'favorable': 'favourable',
  'honor': 'honour',
  'honors': 'honours',
  'honorable': 'honourable',
  'humor': 'humour',
  'humorless': 'humourless',
  'labor': 'labour',
  'labored': 'laboured',
  'neighbor': 'neighbour',
  'neighbors': 'neighbours',
  'neighborhood': 'neighbourhood',
  'behavior': 'behaviour',
  'behaviors': 'behaviours',
  'behavioral': 'behavioural',
  'flavor': 'flavour',
  'flavors': 'flavours',
  'harbor': 'harbour',
  'rumor': 'rumour',
  'rumors': 'rumours',
  'savor': 'savour',
  'vapor': 'vapour',
  'vigor': 'vigour',
  'valor': 'valour',
  'rigor': 'rigour',
  'armor': 'armour',
  'ardor': 'ardour',
  'candor': 'candour',
  'clamor': 'clamour',
  'odor': 'odour',
  'odors': 'odours',
  'parlor': 'parlour',
  'splendor': 'splendour',
  'tumor': 'tumour',
  'endeavor': 'endeavour',
  'glamor': 'glamour',
  'demeanor': 'demeanour',
  'center': 'centre',
  'centers': 'centres',
  'centered': 'centred',
  'theater': 'theatre',
  'theaters': 'theatres',
  'liter': 'litre',
  'fiber': 'fibre',
  'fibers': 'fibres',
  'caliber': 'calibre',
  'saber': 'sabre',
  'somber': 'sombre',
  'specter': 'spectre',
  'luster': 'lustre',
  'meager': 'meagre',
  'maneuver': 'manoeuvre',
  'maneuvers': 'manoeuvres',
  'sepulcher': 'sepulchre',
  'defense': 'defence',
  'offense': 'offence',
  'pretense': 'pretence',
  'catalog': 'catalogue',
  'dialog': 'dialogue',
  'traveled': 'travelled',
  'traveling': 'travelling',
  'traveler': 'traveller',
  'travelers': 'travellers',
  'canceled': 'cancelled',
  'canceling': 'cancelling',
  'labeled': 'labelled',
  'labeling': 'labelling',
  'modeled': 'modelled',
  'modeling': 'modelling',
  'fueled': 'fuelled',
  'signaling': 'signalling',
  'counselor': 'counsellor',
  'jewelry': 'jewellery',
  'gray': 'grey',
  'plow': 'plough',
  'mold': 'mould',
  'smolder': 'smoulder',
  'aluminum': 'aluminium',
  'skeptic': 'sceptic',
  'skeptical': 'sceptical',
  'skepticism': 'scepticism',
  'pajamas': 'pyjamas',
  'artifact': 'artefact',
  'artifacts': 'artefacts',
  'aging': 'ageing',
  'enroll': 'enrol',
  'fulfill': 'fulfil',
  'fulfillment': 'fulfilment',
  'skillful': 'skilful',
  'willful': 'wilful',
  'installment': 'instalment',
  'distill': 'distil',
  'instill': 'instil',
  'mustache': 'moustache',
  'cozy': 'cosy',
  'donut': 'doughnut',
  'estrogen': 'oestrogen',
  'anemia': 'anaemia',
  'anesthesia': 'anaesthesia',
  'pediatric': 'paediatric',
  'diarrhea': 'diarrhoea',
  'edema': 'oedema',
  'esophagus': 'oesophagus',
  'fetus': 'foetus',
  'hemoglobin': 'haemoglobin',
  'leukemia': 'leukaemia',
  'archeology': 'archaeology',
  'encyclopedic': 'encyclopaedic',
  'percent': 'per cent',
};

/// Q4 (waiting on Gerard): Australian forms that differ from British and
/// should also count as correct (e.g. "program"). Words here are never
/// flagged. Empty until he answers.
const Set<String> kAustralianAccepted = <String>{};

/// `-ize`, `-ization`, `-izer` and `-yze` families.
final RegExp _ize = RegExp(
  r'^([a-z]{3,})(i|y)z(e|es|ed|ing|ation|ations|er|ers)$',
);

/// Words British spelling also writes with z.
const Set<String> _keepZ = <String>{'capsize', 'baize', 'maize'};

final RegExp _word = RegExp(r'[A-Za-z]+');

/// Each American form in [text] once, in order of first appearance.
List<SpellingHit> americanSpellings(String text) {
  final Map<String, String> hits = <String, String>{};
  for (final RegExpMatch m in _word.allMatches(text)) {
    final String w = m[0]!.toLowerCase();
    if (hits.containsKey(w) || kAustralianAccepted.contains(w)) {
      continue;
    }
    final String? uk = kAmericanToBritish[w] ?? _ukIze(w);
    if (uk != null && uk != w) {
      hits[w] = uk;
    }
  }
  return <SpellingHit>[
    for (final MapEntry<String, String> e in hits.entries)
      (us: e.key, uk: e.value),
  ];
}

String? _ukIze(String w) {
  final RegExpMatch? m = _ize.firstMatch(w);
  if (m == null || w.contains('size') || _keepZ.any(w.startsWith)) {
    return null;
  }
  return '${m[1]}${m[2]}s${m[3]}';
}
