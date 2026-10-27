/// A condition pack: the preloaded symptoms, factors, and vocabulary that
/// make the general tracker specific to one condition. Packs add depth;
/// the core tracker works fully with no pack installed.
class ConditionPack {
  const ConditionPack({
    required this.id,
    required this.name,
    required this.symptomOptions,
    required this.factorOptions,
  });

  final String id;
  final String name;
  final List<String> symptomOptions;
  final List<String> factorOptions;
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
