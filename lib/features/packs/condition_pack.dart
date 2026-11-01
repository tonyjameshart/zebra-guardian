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
  });

  final String id;
  final String name;
  final List<String> symptomOptions;
  final List<String> factorOptions;

  /// Grouped trigger watchlist categories (MCAS pack). Empty for packs
  /// without a watchlist.
  final List<TriggerCategory> triggerCategories;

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

/// Every pack the app ships, in display order.
const List<ConditionPack> allPacks = [celiacPack, potsPack, mcasPack];

/// The pack with [id], or the celiac flagship when the id is unknown
/// (older profiles, typos in restored data).
ConditionPack packById(String id) {
  for (final pack in allPacks) {
    if (pack.id == id) return pack;
  }
  return celiacPack;
}
