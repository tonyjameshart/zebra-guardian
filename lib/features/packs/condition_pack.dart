/// Picks the Spanish label at [index] when one is loaded, else the
/// English one. Returns '' when [index] is out of range of both
/// lists (a data bug) instead of throwing: these labels are display
/// only, so a blank renders as nothing rather than crashing the UI,
/// matching the empty-when-untranslated convention of
/// [TriggerCategory.nameEs].
String _labelEs(List<String> es, List<String> en, int index) =>
    index >= 0 && index < es.length
        ? es[index]
        : index >= 0 && index < en.length
            ? en[index]
            : '';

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
    this.factorOptionsEs = const [],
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
  /// when no translation is loaded. Returns '' when [index] is out of
  /// range of both lists instead of throwing.
  String symptomLabelEs(int index) =>
      _labelEs(symptomOptionsEs, symptomOptions, index);

  /// Spanish factor labels, parallel to [factorOptions] (v16).
  /// Display only: stored factor values stay canonical English,
  /// exactly like symptom labels.
  final List<String> factorOptionsEs;

  /// The Spanish label for the factor at [index], or the English one
  /// when no translation is loaded. Returns '' when [index] is out of
  /// range of both lists instead of throwing.
  String factorLabelEs(int index) =>
      _labelEs(factorOptionsEs, factorOptions, index);

  /// The Spanish label for a canonical factor or trigger name from
  /// this pack, or the name itself when the pack carries no
  /// translation for it. Used wherever pack vocabulary is displayed
  /// (Log factor chips, the watchlist) while storage stays canonical.
  String labelEsFor(String canonical) {
    final fi = factorOptions.indexOf(canonical);
    if (fi >= 0) return factorLabelEs(fi);
    for (final category in triggerCategories) {
      final ti = category.triggers.indexOf(canonical);
      if (ti >= 0) return category.triggerLabelEs(ti);
    }
    return canonical;
  }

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
  const TriggerCategory({
    required this.name,
    required this.triggers,
    this.nameEs = '',
    this.triggersEs = const [],
  });

  final String name;
  final List<String> triggers;

  /// Spanish category name (v16); empty when untranslated.
  final String nameEs;

  /// Spanish trigger labels, parallel to [triggers] (v16).
  final List<String> triggersEs;

  /// The Spanish category name, or the English one when no
  /// translation is loaded.
  String get nameLabelEs => nameEs.isNotEmpty ? nameEs : name;

  /// The Spanish label for the trigger at [index], or the English
  /// one when no translation is loaded. Returns '' when [index] is
  /// out of range of both lists instead of throwing.
  String triggerLabelEs(int index) => _labelEs(triggersEs, triggers, index);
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
  factorOptionsEs: [
    'Comí fuera',
    'Comida nueva',
    'Cocina compartida',
    'Día de viaje',
    'Dormí mal',
    'Estrés alto',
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
  factorOptionsEs: [
    'Me levanté rápido',
    'Mucho tiempo de pie',
    'Ducha o baño caliente',
    'Comida abundante',
    'Pocos líquidos',
    'Dormí mal',
    'Estrés alto',
    'Cuarto cálido',
    'No tomé sal',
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
  factorOptionsEs: [
    'Comida nueva',
    'Sobras',
    'Calor',
    'Frío',
    'Ejercicio',
    'Olores fuertes',
    'Estrés alto',
    'Picadura de insecto',
    'Medicamento nuevo',
    'Alcohol',
  ],
  triggerCategories: [
    TriggerCategory(
      name: 'Foods',
      nameEs: 'Alimentos',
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
      triggersEs: [
        'Queso curado',
        'Alimentos fermentados',
        'Carnes curadas o ahumadas',
        'Sobras',
        'Alcohol',
        'Vinagre y encurtidos',
        'Tomates',
        'Espinaca',
        'Cítricos',
        'Mariscos',
        'Chocolate',
        'Colorantes y aditivos alimentarios',
      ],
    ),
    TriggerCategory(
      name: 'Environmental',
      nameEs: 'Ambiente',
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
      triggersEs: [
        'Calor',
        'Frío',
        'Luz solar',
        'Polen',
        'Polvo',
        'Moho',
        'Olores fuertes y perfumes',
        'Productos de limpieza',
        'Picaduras de insectos',
        'Látex',
      ],
    ),
    TriggerCategory(
      name: 'Body and daily life',
      nameEs: 'Cuerpo y vida diaria',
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
      triggersEs: [
        'Ejercicio',
        'Estrés',
        'Falta de sueño',
        'Fricción o presión en la piel',
        'Duchas calientes',
        'Cambios hormonales',
        'Infecciones',
        'Medicamentos nuevos',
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
  factorOptionsEs: [
    'Día de tratamiento',
    'Cerca de personas enfermas',
    'Día de viaje',
    'Dormí mal',
    'Estrés alto',
    'Cambio de estación',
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
  factorOptionsEs: [
    'Estiramiento excesivo',
    'Levantar peso',
    'Mucho tiempo de pie',
    'Mucho tiempo sentado',
    'Cambio de clima',
    'Dormí mal',
    'Estrés alto',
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
  factorOptionsEs: [
    'Calor',
    'Alcohol',
    'Picadura de insecto',
    'Estrés alto',
    'Ejercicio',
    'Medicamento nuevo',
    'Fricción o presión en la piel',
  ],
  triggerCategories: [
    TriggerCategory(
      name: 'Foods',
      nameEs: 'Alimentos',
      triggers: [
        'Aged cheese',
        'Fermented foods',
        'Cured or smoked meats',
        'Alcohol',
        'Spicy foods',
        'Shellfish',
      ],
      triggersEs: [
        'Queso curado',
        'Alimentos fermentados',
        'Carnes curadas o ahumadas',
        'Alcohol',
        'Comidas picantes',
        'Mariscos',
      ],
    ),
    TriggerCategory(
      name: 'Environmental',
      nameEs: 'Ambiente',
      triggers: [
        'Heat',
        'Cold',
        'Sunlight',
        'Insect stings',
        'Strong scents and perfumes',
      ],
      triggersEs: [
        'Calor',
        'Frío',
        'Luz solar',
        'Picaduras de insectos',
        'Olores fuertes y perfumes',
      ],
    ),
    TriggerCategory(
      name: 'Body and daily life',
      nameEs: 'Cuerpo y vida diaria',
      triggers: [
        'Exercise',
        'Stress',
        'Friction or pressure on skin',
        'Hot showers',
        'New medications',
      ],
      triggersEs: [
        'Ejercicio',
        'Estrés',
        'Fricción o presión en la piel',
        'Duchas calientes',
        'Medicamentos nuevos',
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
  factorOptionsEs: [
    'Levantar peso',
    'Ejercicio intenso',
    'Deportes de contacto',
    'Dormí mal',
    'Estrés alto',
    'Mucho tiempo de pie',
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
  factorOptionsEs: [
    'Levantar peso',
    'Ejercicio intenso',
    'Dormí mal',
    'Estrés alto',
    'Cambio de clima',
    'Mucho tiempo de pie',
  ],
);

/// Yao syndrome: episodic inflammation vocabulary from the Yao
/// Stripe spec (periodic fever, dermatitis, arthritis, GI and
/// sicca-like symptoms, distal swelling). Tracking support only;
/// nothing here screens for or diagnoses anything.
const ConditionPack yaoPack = ConditionPack(
  id: 'yao',
  name: 'Yao syndrome',
  symptomOptions: [
    'Fever',
    'Chills',
    'Night sweats',
    'Fatigue',
    'Erythematous rash',
    'Rash itching or burning',
    'Facial redness or flushing',
    'Eyelid swelling',
    'Mouth ulcers',
    'Joint pain',
    'Joint swelling',
    'Muscle aches',
    'Ankle or foot swelling',
    'Hand swelling',
    'Abdominal pain',
    'Bloating',
    'Diarrhea',
    'Nausea or vomiting',
    'Chest pain when breathing',
    'Shortness of breath',
    'Dry eyes',
    'Dry mouth',
    'Headache',
    'Dizziness',
    'Swollen lymph nodes',
    'Unexplained weight loss',
  ],
  symptomOptionsEs: [
    'Fiebre',
    'Escalofríos',
    'Sudores nocturnos',
    'Fatiga',
    'Erupción eritematosa',
    'Erupción con picazón o ardor',
    'Enrojecimiento facial o rubor',
    'Hinchazón de párpados',
    'Úlceras en la boca',
    'Dolor en las articulaciones',
    'Hinchazón en las articulaciones',
    'Dolores musculares',
    'Hinchazón de tobillo o pie',
    'Hinchazón de manos',
    'Dolor abdominal',
    'Hinchazón',
    'Diarrea',
    'Náuseas o vómitos',
    'Dolor en el pecho al respirar',
    'Falta de aire',
    'Ojos secos',
    'Boca seca',
    'Dolor de cabeza',
    'Mareos',
    'Ganglios inflamados',
    'Pérdida de peso sin explicación',
  ],
  factorOptions: [
    'Infection or illness',
    'Vaccination',
    'High stress',
    'Poor sleep',
    'Travel day',
    'Season change',
    'Medication change',
    'Missed medication',
    'Steroid course',
  ],
  factorOptionsEs: [
    'Infección o enfermedad',
    'Vacunación',
    'Estrés alto',
    'Dormí mal',
    'Día de viaje',
    'Cambio de estación',
    'Cambio de medicamento',
    'Medicamento omitido',
    'Ciclo de esteroides',
  ],
);

/// The Long COVID pack (v25): a tenth pack, and FREE by owner ruling
/// (Tony Hart, 2026-11-23) — it never requires Plus and never locks;
/// see the free-pack set in entitlement.dart. Barbara Hart, who
/// lives with long COVID, is the design voice for it. Vocabulary
/// follows the CDC/WHO post-COVID symptom lists; tracking only, no
/// treatment claims.
const ConditionPack longCovidPack = ConditionPack(
  id: 'long_covid',
  name: 'Long COVID',
  symptomOptions: [
    'Fatigue',
    'Post-exertional malaise',
    'Brain fog',
    'Shortness of breath',
    'Cough',
    'Palpitations',
    'Chest pain or tightness',
    'Dizziness on standing',
    'Sleep problems',
    'Headache',
    'Muscle pain',
    'Joint pain',
    'Loss of smell',
    'Loss of taste',
    'Sore throat',
    'Stomach upset',
    'Bloating',
    'Diarrhea',
    'Pins and needles',
    'Tinnitus',
    'Low mood',
    'Anxiety',
    'Feverish feeling',
  ],
  symptomOptionsEs: [
    'Fatiga',
    'Malestar posesfuerzo',
    'Niebla mental',
    'Falta de aire',
    'Tos',
    'Palpitaciones',
    'Dolor u opresión en el pecho',
    'Mareo al ponerse de pie',
    'Problemas de sueño',
    'Dolor de cabeza',
    'Dolor muscular',
    'Dolor articular',
    'Pérdida del olfato',
    'Pérdida del gusto',
    'Dolor de garganta',
    'Malestar estomacal',
    'Hinchazón',
    'Diarrea',
    'Hormigueo',
    'Zumbido en los oídos',
    'Ánimo bajo',
    'Ansiedad',
    'Sensación de fiebre',
  ],
  factorOptions: [
    'Physical exertion',
    'Mental exertion',
    'Poor sleep',
    'Stress',
    'Stood for a long time',
    'Big meal',
    'Heat',
    'Missed medication',
    'New infection or illness',
  ],
  factorOptionsEs: [
    'Esfuerzo físico',
    'Esfuerzo mental',
    'Mal sueño',
    'Estrés',
    'Estuvo de pie mucho tiempo',
    'Comida abundante',
    'Calor',
    'Olvidó la medicación',
    'Nueva infección o enfermedad',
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
  yaoPack,
  longCovidPack,
];

/// The pack with [id], or the celiac flagship when the id is unknown
/// (older profiles, typos in restored data).
ConditionPack packById(String id) {
  for (final pack in allPacks) {
    if (pack.id == id) return pack;
  }
  return celiacPack;
}

/// The packs in [allPacks] display order whose ids are in
/// [activePackIds]. Unknown ids resolve to nothing: a pack id with
/// no pack behind it contributes no vocabulary. This is the
/// multi-pack toggle merge (T2, scope §4.3): chips are built from
/// this ordered list, never from a single pack.
List<ConditionPack> packsForIds(Set<String> activePackIds) => [
  for (final pack in allPacks)
    if (activePackIds.contains(pack.id)) pack,
];

/// The packs whose symptom vocabulary contains [canonical]
/// (case-insensitive, in [allPacks] display order): the report
/// scope picker (Flair borrow, 2026-12-07) offers exactly the
/// packs a symptom belongs to. A custom symptom in no pack's
/// vocabulary belongs to no pack.
List<ConditionPack> packsForSymptom(String canonical) {
  final needle = canonical.toLowerCase();
  return [
    for (final pack in allPacks)
      if (pack.symptomOptions.any((s) => s.toLowerCase() == needle))
        pack,
  ];
}

/// The union of symptom options across [activePackIds],
/// de-duplicated case-insensitively, in [allPacks] display order:
/// celiac first, then POTS, MCAS, CVID, EDS, mastocytosis,
/// Marfan, Loeys-Dietz, Yao. Overlap is heavy and harmless
/// ("Fatigue" is in 8 of 9 packs); one chip per symptom, not one
/// per pack. Canonical English, as stored.
List<String> mergedSymptomOptions(Set<String> activePackIds) {
  final seen = <String>{};
  final result = <String>[];
  for (final pack in packsForIds(activePackIds)) {
    for (final symptom in pack.symptomOptions) {
      if (seen.add(symptom.toLowerCase())) result.add(symptom);
    }
  }
  return result;
}

/// The union of factor options across [activePackIds], same rules
/// as [mergedSymptomOptions]. Watchlist triggers are not factors
/// and are not merged here; the Log tab appends watched triggers
/// separately (T4 owns hiding off-pack ones).
List<String> mergedFactorOptions(Set<String> activePackIds) {
  final seen = <String>{};
  final result = <String>[];
  for (final pack in packsForIds(activePackIds)) {
    for (final factor in pack.factorOptions) {
      if (seen.add(factor.toLowerCase())) result.add(factor);
    }
  }
  return result;
}

/// The Spanish display label for a canonical symptom, resolved
/// from the first pack in display order among [activePackIds]
/// that defines it (scope §4.3: Spanish first-match). The
/// canonical name itself when no active pack defines it.
String mergedSymptomLabelEs(Set<String> activePackIds, String canonical) {
  for (final pack in packsForIds(activePackIds)) {
    final index = pack.symptomOptions.indexOf(canonical);
    if (index >= 0) return pack.symptomLabelEs(index);
  }
  return canonical;
}

/// The Spanish display label for a canonical factor or watched
/// trigger name, first-match across [activePackIds] the same way:
/// the first active pack that defines it (as a factor or as a
/// watchlist trigger) supplies the label. The canonical name
/// itself when no active pack defines it (custom factors,
/// off-pack triggers).
String mergedFactorLabelEs(Set<String> activePackIds, String canonical) {
  for (final pack in packsForIds(activePackIds)) {
    if (pack.factorOptions.contains(canonical) ||
        pack.triggerCategories.any(
          (category) => category.triggers.contains(canonical),
        )) {
      return pack.labelEsFor(canonical);
    }
  }
  return canonical;
}

/// The trigger names a watched trigger may show for (T4, scope
/// §4.3/§4.5): the union of trigger names across [activePackIds]'
/// packs, lowercased for case-insensitive matching. A watched
/// trigger shows as a Log factor chip only while at least one
/// active pack defines it. Off-pack rows are never deleted — they
/// stay stored and show again as soon as their pack is active.
Set<String> activeWatchlistTriggerNames(Set<String> activePackIds) => {
  for (final pack in packsForIds(activePackIds))
    for (final category in pack.triggerCategories)
      for (final trigger in category.triggers) trigger.toLowerCase(),
};

/// The active packs that have a watchlist, in [allPacks] display
/// order (T4, scope §4.3): Profile renders one watchlist section
/// per pack, preserving each pack's category grouping and
/// provenance, rather than a single merged list.
List<ConditionPack> packsWithWatchlist(Set<String> activePackIds) => [
  for (final pack in packsForIds(activePackIds))
    if (pack.triggerCategories.isNotEmpty) pack,
];
