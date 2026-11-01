/// A condition pack: the preloaded symptoms, factors, and vocabulary that
/// make the general tracker specific to one condition. Packs add depth;
/// the core tracker works fully with no pack installed.
class ConditionPack {
  const ConditionPack({
    required this.id,
    required this.name,
    required this.symptomOptions,
    required this.factorOptions,
    this.triggerCategories = const [],
    this.symptomOptionsEs = const [],
  });

  final String id;
  final String name;
  final List<String> symptomOptions;
  final List<String> factorOptions;

  /// Grouped trigger watchlist categories (MCAS pack). Empty for packs
  /// without a watchlist.
  final List<TriggerCategory> triggerCategories;

  /// Spanish symptom labels, parallel to [symptomOptions], from the
  /// GG_PRO zebra symptom catalog (EN and ES). Ships as pack data so a
  /// Spanish UI can use it without another content pass.
  final List<String> symptomOptionsEs;

  /// The Spanish label for the symptom at [index], or the English one
  /// when no translation is loaded.
  String symptomLabelEs(int index) =>
      index < symptomOptionsEs.length ? symptomOptionsEs[index] : symptomOptions[index];

  /// Every trigger name across all categories, in display order.
  List<String> get allTriggers => [
        for (final category in triggerCategories) ...category.triggers,
      ];
}

/// A named group of triggers on a pack watchlist, e.g. foods or
/// environmental triggers. Watchlist entries are things the user wants
/// to keep an eye on and log quickly. They are informational only: a
/// watched trigger is a note to watch, not a finding about the user.
class TriggerCategory {
  const TriggerCategory({required this.name, required this.triggers});

  final String name;
  final List<String> triggers;
}

/// The flagship pack. Celiac is where Zebra Guardians starts; POTS, MCAS,
/// and further packs reuse the same engine with their own preloads.
const ConditionPack celiacPack = ConditionPack(
  id: 'celiac',
  name: 'Celiac and Gluten',
  symptomOptions: [
    'Bloating',
    'Abdominal pain',
    'Diarrhea',
    'Constipation',
    'Fatigue',
    'Brain fog',
    'Headache',
    'Skin rash',
    'Nausea',
    'Joint pain',
    'Vomiting',
    'Mouth sores',
    'Tingling in hands or feet',
  ],
  symptomOptionsEs: [
    'Hinchazón',
    'Dolor abdominal',
    'Diarrea',
    'Estreñimiento',
    'Fatiga',
    'Niebla mental',
    'Dolor de cabeza',
    'Erupción cutánea',
    'Náuseas',
    'Dolor en las articulaciones',
    'Vómitos',
    'Llagas en la boca',
    'Hormigueo en manos o pies',
  ],
  factorOptions: [
    'Ate out',
    'New food',
    'Shared kitchen',
    'Travel day',
    'Poor sleep',
    'High stress',
  ],
);

/// POTS (postural orthostatic tachycardia syndrome): positional symptoms
/// and the everyday factors people commonly track alongside them. The
/// vitals log (heart rate, blood pressure, body position) pairs with
/// this pack so position changes can be captured next to symptoms.
const ConditionPack potsPack = ConditionPack(
  id: 'pots',
  name: 'POTS',
  symptomOptions: [
    'Dizziness',
    'Lightheadedness',
    'Rapid heartbeat',
    'Palpitations',
    'Near-fainting',
    'Fainting',
    'Fatigue',
    'Brain fog',
    'Nausea',
    'Headache',
    'Exercise intolerance',
    'Trembling',
    'Chest discomfort',
    'Shortness of breath',
    'Heat intolerance',
  ],
  symptomOptionsEs: [
    'Mareos',
    'Aturdimiento',
    'Latido rápido',
    'Palpitaciones',
    'Casi desmayo',
    'Desmayo',
    'Fatiga',
    'Niebla mental',
    'Náuseas',
    'Dolor de cabeza',
    'Intolerancia al ejercicio',
    'Temblores',
    'Molestia en el pecho',
    'Falta de aire',
    'Intolerancia al calor',
  ],
  factorOptions: [
    'Stood up quickly',
    'Long standing',
    'Hot shower or bath',
    'Large meal',
    'Low fluids',
    'Poor sleep',
    'High stress',
    'Warm room',
    'Skipped salt',
    'Alcohol',
  ],
);

/// MCAS (mast cell activation syndrome): reaction-style symptoms, common
/// everyday factors, and a histamine trigger watchlist the user can
/// toggle. The watchlist is general information about triggers people
/// commonly track; it is not a statement about what affects any one
/// person, and it is never medical advice.
const ConditionPack mcasPack = ConditionPack(
  id: 'mcas',
  name: 'MCAS',
  symptomOptions: [
    'Flushing',
    'Hives',
    'Itching',
    'Swelling',
    'Nasal congestion',
    'Wheezing',
    'Abdominal cramps',
    'Diarrhea',
    'Nausea',
    'Headache',
    'Rapid heartbeat',
    'Brain fog',
    'Fatigue',
    'Dizziness',
  ],
  symptomOptionsEs: [
    'Enrojecimiento',
    'Ronchas',
    'Picazón',
    'Hinchazón',
    'Congestión nasal',
    'Sibilancias',
    'Calambres abdominales',
    'Diarrea',
    'Náuseas',
    'Dolor de cabeza',
    'Latido rápido',
    'Niebla mental',
    'Fatiga',
    'Mareos',
  ],
  factorOptions: [
    'New food',
    'Leftovers',
    'Heat',
    'Cold',
    'Exercise',
    'Strong scents',
    'High stress',
    'Insect sting',
    'New medication',
    'Alcohol',
  ],
  triggerCategories: [
    TriggerCategory(
      name: 'Foods',
      triggers: [
        'Aged cheese',
        'Fermented foods',
        'Cured or smoked meats',
        'Leftovers',
        'Alcohol',
        'Vinegar and pickled foods',
        'Tomatoes',
        'Spinach',
        'Citrus fruits',
        'Shellfish',
        'Chocolate',
        'Food dyes and additives',
      ],
    ),
    TriggerCategory(
      name: 'Environmental',
      triggers: [
        'Heat',
        'Cold',
        'Sunlight',
        'Pollen',
        'Dust',
        'Mold',
        'Strong scents and perfumes',
        'Cleaning products',
        'Insect stings',
        'Latex',
      ],
    ),
    TriggerCategory(
      name: 'Body and daily life',
      triggers: [
        'Exercise',
        'Stress',
        'Lack of sleep',
        'Friction or pressure on skin',
        'Hot showers',
        'Hormonal changes',
        'Infections',
        'New medications',
      ],
    ),
  ],
);

/// CVID (common variable immunodeficiency): the infection-pattern
/// vocabulary from the GG_PRO zebra symptom catalog, plus everyday GI
/// and fatigue tracking. Tracking support only; nothing here screens
/// for or diagnoses anything.
const ConditionPack cvidPack = ConditionPack(
  id: 'cvid',
  name: 'CVID',
  symptomOptions: [
    'Recurrent sinus infections',
    'Recurrent ear infections',
    'Chronic cough',
    'Recurrent bronchitis',
    'Diarrhea',
    'Abdominal pain',
    'Fatigue',
    'Swollen lymph nodes',
    'Unexplained fever',
  ],
  symptomOptionsEs: [
    'Infecciones recurrentes de los senos nasales',
    'Infecciones recurrentes de oído',
    'Tos crónica',
    'Bronquitis recurrente',
    'Diarrea',
    'Dolor abdominal',
    'Fatiga',
    'Ganglios inflamados',
    'Fiebre sin explicación',
  ],
  factorOptions: [
    'Treatment day',
    'Around sick contacts',
    'Travel day',
    'Poor sleep',
    'High stress',
    'Season change',
  ],
);

/// EDS (hypermobile Ehlers-Danlos): joint, skin, and GI vocabulary from
/// the GG_PRO catalog.
const ConditionPack edsPack = ConditionPack(
  id: 'eds',
  name: 'EDS (hypermobile)',
  symptomOptions: [
    'Joint pain',
    'Joint instability',
    'Muscle pain',
    'Fatigue',
    'Easy bruising',
    'Fragile skin',
    'Abdominal bloating',
    'Headaches',
    'Dizziness',
  ],
  symptomOptionsEs: [
    'Dolor en las articulaciones',
    'Inestabilidad articular',
    'Dolor muscular',
    'Fatiga',
    'Moretones con facilidad',
    'Piel frágil',
    'Hinchazón abdominal',
    'Dolores de cabeza',
    'Mareos',
  ],
  factorOptions: [
    'Overstretching',
    'Heavy lifting',
    'Long standing',
    'Long sitting',
    'Weather change',
    'Poor sleep',
    'High stress',
  ],
);

/// Mastocytosis: systemic mast cell vocabulary, in the same pattern as
/// the MCAS pack with its own watchlist of commonly tracked triggers.
/// The watchlist is general information, not a statement about any one
/// person.
const ConditionPack mastocytosisPack = ConditionPack(
  id: 'mastocytosis',
  name: 'Mastocytosis',
  symptomOptions: [
    'Flushing',
    'Itching',
    'Hives',
    'Abdominal cramps',
    'Diarrhea',
    'Nausea',
    'Bone pain',
    'Fatigue',
    'Brain fog',
    'Lightheadedness',
  ],
  symptomOptionsEs: [
    'Enrojecimiento',
    'Picazón',
    'Ronchas',
    'Calambres abdominales',
    'Diarrea',
    'Náuseas',
    'Dolor óseo',
    'Fatiga',
    'Niebla mental',
    'Aturdimiento',
  ],
  factorOptions: [
    'Heat',
    'Alcohol',
    'Insect sting',
    'High stress',
    'Exercise',
    'New medication',
    'Friction or pressure on skin',
  ],
  triggerCategories: [
    TriggerCategory(
      name: 'Foods',
      triggers: [
        'Aged cheese',
        'Fermented foods',
        'Cured or smoked meats',
        'Alcohol',
        'Spicy foods',
        'Shellfish',
      ],
    ),
    TriggerCategory(
      name: 'Environmental',
      triggers: [
        'Heat',
        'Cold',
        'Sunlight',
        'Insect stings',
        'Strong scents and perfumes',
      ],
    ),
    TriggerCategory(
      name: 'Body and daily life',
      triggers: [
        'Exercise',
        'Stress',
        'Friction or pressure on skin',
        'Hot showers',
        'New medications',
      ],
    ),
  ],
);

/// Marfan syndrome: tracking vocabulary for the symptoms people
/// commonly log day to day. Tracking support only.
const ConditionPack marfanPack = ConditionPack(
  id: 'marfan',
  name: 'Marfan syndrome',
  symptomOptions: [
    'Chest discomfort',
    'Back pain',
    'Joint pain',
    'Fatigue',
    'Shortness of breath',
    'Palpitations',
    'Vision changes',
    'Headaches',
  ],
  symptomOptionsEs: [
    'Molestia en el pecho',
    'Dolor de espalda',
    'Dolor en las articulaciones',
    'Fatiga',
    'Falta de aire',
    'Palpitaciones',
    'Cambios en la visión',
    'Dolores de cabeza',
  ],
  factorOptions: [
    'Heavy lifting',
    'Strenuous exercise',
    'Contact sports',
    'Poor sleep',
    'High stress',
    'Long standing',
  ],
);

/// Loeys-Dietz syndrome: tracking vocabulary in the same pattern as
/// the other connective-tissue packs.
const ConditionPack loeysDietzPack = ConditionPack(
  id: 'loeys_dietz',
  name: 'Loeys-Dietz syndrome',
  symptomOptions: [
    'Joint pain',
    'Easy bruising',
    'Fatigue',
    'Headaches',
    'Neck or back pain',
    'Abdominal pain',
    'Skin changes',
    'Palpitations',
  ],
  symptomOptionsEs: [
    'Dolor en las articulaciones',
    'Moretones con facilidad',
    'Fatiga',
    'Dolores de cabeza',
    'Dolor de cuello o espalda',
    'Dolor abdominal',
    'Cambios en la piel',
    'Palpitaciones',
  ],
  factorOptions: [
    'Heavy lifting',
    'Strenuous exercise',
    'Poor sleep',
    'High stress',
    'Weather change',
    'Long standing',
  ],
);

/// Every pack the app ships, in display order.
const List<ConditionPack> allPacks = [
  celiacPack,
  potsPack,
  mcasPack,
  cvidPack,
  edsPack,
  mastocytosisPack,
  marfanPack,
  loeysDietzPack,
];

/// The pack with [id], or the celiac flagship when the id is unknown
/// (older profiles, typos in restored data).
ConditionPack packById(String id) {
  for (final pack in allPacks) {
    if (pack.id == id) return pack;
  }
  return celiacPack;
}
