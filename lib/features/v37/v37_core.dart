/// v37 Tony UI picks (2026-12-17): assessments, Insights widgets,
/// symptom groups, medication hub, community rules, lesson path,
/// add-task. Inspiration only from competitor screenshots: original
/// Zebra Guardian identity, copy and Material icons; no copied
/// artwork, no pricing/paywall, no fake community backend.
///
/// Assessment licensing (verified 2026-12-17):
/// - WHO-5: World Health Organization 2024, CC BY-NC-SA 3.0 IGO.
///   Attribution in UI; commercial use needs a WHO check before any
///   paid release. Translation disclaimer shown for Spanish.
/// - PHQ-9 / GAD-7: developed by Spitzer, Williams, Kroenke et al.
///   with an educational grant from Pfizer Inc.; no permission
///   required to reproduce, translate, display or distribute.
/// - CDC HRQOL-4 Healthy Days: U.S. federal (CDC) questions.
/// - POMS, ASRS, AVPD, BDI, ESAS, KOOS, PCS, GSRS, EFPT: catalog
///   information only. Questions/scoring are NOT reproduced because
///   license terms were not verified as free; marked clinician
///   version / coming. Nothing here diagnoses.
library;

import 'dart:convert';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../medications/medication_schedule.dart';

/// Settings-JSON persistence (encrypted store via repository).
class V37Store {
  V37Store(this.repo);
  final LogRepository repo;

  Future<Map<String, dynamic>> readMap(String key) async {
    final raw = await repo.getSetting(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final v = jsonDecode(raw);
      return v is Map ? Map<String, dynamic>.from(v) : {};
    } catch (_) {
      return {};
    }
  }

  Future<List<dynamic>> readList(String key) async {
    final raw = await repo.getSetting(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final v = jsonDecode(raw);
      return v is List ? v : [];
    } catch (_) {
      return [];
    }
  }

  Future<void> write(String key, Object value) =>
      repo.setSetting(key, jsonEncode(value));
}

// ---------------------------------------------------------------------
// Assessments
// ---------------------------------------------------------------------

class AssessmentDef {
  const AssessmentDef({
    required this.id,
    required this.titleEn,
    required this.titleEs,
    required this.descEn,
    required this.descEs,
    required this.category,
    required this.minutes,
    required this.questions,
    required this.tagEn,
    required this.tagEs,
    required this.completable,
    required this.licenseEn,
    required this.licenseEs,
  });
  final String id;
  final String titleEn, titleEs, descEn, descEs, category, tagEn, tagEs;
  final String licenseEn, licenseEs;
  final int minutes, questions;
  final bool completable;
  String title(bool es) => es ? titleEs : titleEn;
  String desc(bool es) => es ? descEs : descEn;
  String tag(bool es) => es ? tagEs : tagEn;
  String license(bool es) => es ? licenseEs : licenseEn;
}

const _clinicianEn =
    'Clinician version / coming. Questions are not included until '
    'license terms are verified.';
const _clinicianEs =
    'Versión clínica / próximamente. Las preguntas no se incluyen '
    'hasta verificar la licencia.';

const List<AssessmentDef> kAssessments = [
  AssessmentDef(
    id: 'who5',
    titleEn: 'Well-Being Index (WHO-5)',
    titleEs: 'Índice de bienestar (WHO-5)',
    descEn: 'How you have felt over the last two weeks.',
    descEs: 'Cómo te has sentido en las últimas dos semanas.',
    category: 'foryou',
    minutes: 1,
    questions: 5,
    tagEn: 'Well-being',
    tagEs: 'Bienestar',
    completable: true,
    licenseEn:
        'World Health Organization (2024), CC BY-NC-SA 3.0 IGO. '
        'No WHO endorsement is suggested.',
    licenseEs:
        'Organización Mundial de la Salud (2024), CC BY-NC-SA 3.0 IGO. '
        'Esta traducción no fue creada por la OMS; la OMS no es '
        'responsable de su contenido ni exactitud.',
  ),
  AssessmentDef(
    id: 'phq9',
    titleEn: 'Depression screen (PHQ-9)',
    titleEs: 'Cribado de depresión (PHQ-9)',
    descEn: 'Mood symptoms over the last two weeks. A screen, not a diagnosis.',
    descEs: 'Síntomas del ánimo en dos semanas. Cribado, no diagnóstico.',
    category: 'mental',
    minutes: 3,
    questions: 9,
    tagEn: 'Mood',
    tagEs: 'Ánimo',
    completable: true,
    licenseEn:
        'Spitzer, Williams, Kroenke et al., educational grant from '
        'Pfizer Inc. No permission required to reproduce.',
    licenseEs:
        'Spitzer, Williams, Kroenke y cols., beca educativa de '
        'Pfizer Inc. No se requiere permiso para reproducirlo.',
  ),
  AssessmentDef(
    id: 'gad7',
    titleEn: 'Anxiety screen (GAD-7)',
    titleEs: 'Cribado de ansiedad (GAD-7)',
    descEn:
        'Anxiety symptoms over the last two weeks. A screen, not a diagnosis.',
    descEs: 'Síntomas de ansiedad en dos semanas. Cribado, no diagnóstico.',
    category: 'mental',
    minutes: 2,
    questions: 7,
    tagEn: 'Anxiety',
    tagEs: 'Ansiedad',
    completable: true,
    licenseEn:
        'Spitzer, Kroenke, Williams, Löwe et al., educational grant '
        'from Pfizer Inc. No permission required to reproduce.',
    licenseEs:
        'Spitzer, Kroenke, Williams, Löwe y cols., beca educativa '
        'de Pfizer Inc. No se requiere permiso para reproducirlo.',
  ),
  AssessmentDef(
    id: 'hrqol4',
    titleEn: 'Healthy Days (CDC HRQOL-4)',
    titleEs: 'Días saludables (CDC HRQOL-4)',
    descEn: 'General health and unhealthy days in the past 30 days.',
    descEs: 'Salud general y días no saludables en 30 días.',
    category: 'foryou',
    minutes: 1,
    questions: 4,
    tagEn: 'General health',
    tagEs: 'Salud general',
    completable: true,
    licenseEn: 'CDC Healthy Days core questions (U.S. federal).',
    licenseEs: 'Preguntas centrales Healthy Days de los CDC (EE. UU.).',
  ),
  AssessmentDef(
    id: 'gsrs',
    titleEn: 'Gastrointestinal Symptom Rating Scale (GSRS)',
    titleEs: 'Escala de síntomas gastrointestinales (GSRS)',
    descEn: 'Rates gastrointestinal symptoms.',
    descEs: 'Califica síntomas gastrointestinales.',
    category: 'gi',
    minutes: 5,
    questions: 15,
    tagEn: 'GI',
    tagEs: 'Digestivo',
    completable: false,
    licenseEn: _clinicianEn,
    licenseEs: _clinicianEs,
  ),
  AssessmentDef(
    id: 'efpt',
    titleEn: 'Executive Function Performance Test (EFPT)',
    titleEs: 'Prueba de función ejecutiva (EFPT)',
    descEn: 'Everyday tasks needing planning and multitasking.',
    descEs: 'Tareas diarias que requieren planificación.',
    category: 'neuro',
    minutes: 13,
    questions: 40,
    tagEn: 'Executive function',
    tagEs: 'Función ejecutiva',
    completable: false,
    licenseEn: _clinicianEn,
    licenseEs: _clinicianEs,
  ),
  AssessmentDef(
    id: 'esas',
    titleEn: 'Edmonton Symptom Assessment Scale (ESAS)',
    titleEs: 'Escala de síntomas de Edmonton (ESAS)',
    descEn: 'Nine common symptoms, often used in cancer care.',
    descEs: 'Nueve síntomas comunes, usada en oncología.',
    category: 'pain',
    minutes: 3,
    questions: 9,
    tagEn: 'Symptoms',
    tagEs: 'Síntomas',
    completable: false,
    licenseEn: _clinicianEn,
    licenseEs: _clinicianEs,
  ),
  AssessmentDef(
    id: 'koos',
    titleEn: 'Knee injury and Osteoarthritis Outcome Score (KOOS)',
    titleEs: 'Puntuación de rodilla y artrosis (KOOS)',
    descEn: 'Knee pain, symptoms, function and quality of life.',
    descEs: 'Dolor de rodilla, función y calidad de vida.',
    category: 'pain',
    minutes: 15,
    questions: 42,
    tagEn: 'Knee',
    tagEs: 'Rodilla',
    completable: false,
    licenseEn: _clinicianEn,
    licenseEs: _clinicianEs,
  ),
  AssessmentDef(
    id: 'pcs',
    titleEn: 'Pain Catastrophizing Scale (PCS)',
    titleEs: 'Escala de catastrofización del dolor (PCS)',
    descEn: 'Thoughts and feelings when in pain.',
    descEs: 'Pensamientos y sentimientos con dolor.',
    category: 'pain',
    minutes: 5,
    questions: 13,
    tagEn: 'Pain',
    tagEs: 'Dolor',
    completable: false,
    licenseEn: _clinicianEn,
    licenseEs: _clinicianEs,
  ),
  AssessmentDef(
    id: 'poms',
    titleEn: 'Abbreviated POMS Questionnaire (POMS)',
    titleEs: 'Cuestionario abreviado POMS',
    descEn: 'Mood and feelings over a short period.',
    descEs: 'Ánimo y sentimientos en un período corto.',
    category: 'mental',
    minutes: 13,
    questions: 40,
    tagEn: 'Mood',
    tagEs: 'Ánimo',
    completable: false,
    licenseEn: _clinicianEn,
    licenseEs: _clinicianEs,
  ),
  AssessmentDef(
    id: 'asrs',
    titleEn: 'Adult ADHD Self-Report Scale (ASRS)',
    titleEs: 'Escala de TDAH en adultos (ASRS)',
    descEn: 'Self-check for ADHD symptoms.',
    descEs: 'Autoevaluación de síntomas de TDAH.',
    category: 'neuro',
    minutes: 6,
    questions: 18,
    tagEn: 'ADHD',
    tagEs: 'TDAH',
    completable: false,
    licenseEn: _clinicianEn,
    licenseEs: _clinicianEs,
  ),
  AssessmentDef(
    id: 'avpd',
    titleEn: 'Avoidant Personality Disorder (AVPD)',
    titleEs: 'Trastorno de personalidad evitativa (AVPD)',
    descEn: 'Clinician-led assessment information.',
    descEs: 'Información de evaluación clínica.',
    category: 'mental',
    minutes: 10,
    questions: 0,
    tagEn: 'Clinician',
    tagEs: 'Clínico',
    completable: false,
    licenseEn: _clinicianEn,
    licenseEs: _clinicianEs,
  ),
  AssessmentDef(
    id: 'bdi',
    titleEn: 'Beck Depression Inventory (BDI)',
    titleEs: 'Inventario de depresión de Beck (BDI)',
    descEn: 'Clinician-led depression inventory information.',
    descEs: 'Información del inventario clínico de depresión.',
    category: 'mental',
    minutes: 10,
    questions: 21,
    tagEn: 'Clinician',
    tagEs: 'Clínico',
    completable: false,
    licenseEn: _clinicianEn,
    licenseEs: _clinicianEs,
  ),
];

/// Items + option values for completable instruments.
class AssessmentForm {
  const AssessmentForm({
    required this.introEn,
    required this.introEs,
    required this.itemsEn,
    required this.itemsEs,
    required this.optionsEn,
    required this.optionsEs,
    required this.values,
    required this.maxScore,
  });
  final String introEn, introEs;
  final List<String> itemsEn, itemsEs, optionsEn, optionsEs;
  final List<int> values;
  final int maxScore;
}

const Map<String, AssessmentForm> kAssessmentForms = {
  'who5': AssessmentForm(
    introEn: 'Over the last two weeks, how often have you felt…',
    introEs: 'En las últimas dos semanas, ¿con qué frecuencia te sentiste…',
    itemsEn: [
      'Cheerful and in good spirits',
      'Calm and relaxed',
      'Active and vigorous',
      'Fresh and rested when you woke up',
      'Your daily life filled with things that interest you',
    ],
    itemsEs: [
      'Alegre y de buen ánimo',
      'Tranquilo/a y relajado/a',
      'Activo/a y con energía',
      'Fresco/a y descansado/a al despertar',
      'Tu vida diaria llena de cosas que te interesan',
    ],
    optionsEn: [
      'All of the time',
      'Most of the time',
      'More than half the time',
      'Less than half the time',
      'Some of the time',
      'At no time',
    ],
    optionsEs: [
      'Todo el tiempo',
      'La mayor parte del tiempo',
      'Más de la mitad del tiempo',
      'Menos de la mitad del tiempo',
      'Parte del tiempo',
      'En ningún momento',
    ],
    values: [5, 4, 3, 2, 1, 0],
    maxScore: 100,
  ),
  'phq9': AssessmentForm(
    introEn: 'Over the last 2 weeks, how often have you been bothered by…',
    introEs: 'En las últimas 2 semanas, ¿con qué frecuencia te molestó…',
    itemsEn: [
      'Little interest or pleasure in doing things',
      'Feeling down, depressed, or hopeless',
      'Trouble falling or staying asleep, or sleeping too much',
      'Feeling tired or having little energy',
      'Poor appetite or overeating',
      'Feeling bad about yourself, or that you are a failure or have let yourself or your family down',
      'Trouble concentrating on things, such as reading or watching television',
      'Moving or speaking so slowly that other people could have noticed, or being fidgety/restless',
      'Thoughts that you would be better off dead, or of hurting yourself',
    ],
    itemsEs: [
      'Poco interés o placer en hacer cosas',
      'Sentirte decaído/a, deprimido/a o sin esperanza',
      'Problemas para dormir o dormir demasiado',
      'Sentirte cansado/a o con poca energía',
      'Poco apetito o comer en exceso',
      'Sentirte mal contigo mismo/a, o sentir que has fallado',
      'Problemas para concentrarte, por ejemplo al leer o ver televisión',
      'Moverte o hablar muy lento, o estar inquieto/a',
      'Pensamientos de que estarías mejor muerto/a, o de hacerte daño',
    ],
    optionsEn: [
      'Not at all',
      'Several days',
      'More than half the days',
      'Nearly every day',
    ],
    optionsEs: [
      'Nunca',
      'Varios días',
      'Más de la mitad de los días',
      'Casi todos los días',
    ],
    values: [0, 1, 2, 3],
    maxScore: 27,
  ),
  'gad7': AssessmentForm(
    introEn: 'Over the last 2 weeks, how often have you been bothered by…',
    introEs: 'En las últimas 2 semanas, ¿con qué frecuencia te molestó…',
    itemsEn: [
      'Feeling nervous, anxious or on edge',
      'Not being able to stop or control worrying',
      'Worrying too much about different things',
      'Trouble relaxing',
      'Being so restless that it is hard to sit still',
      'Becoming easily annoyed or irritable',
      'Feeling afraid as if something awful might happen',
    ],
    itemsEs: [
      'Sentirte nervioso/a, ansioso/a o al límite',
      'No poder parar o controlar la preocupación',
      'Preocuparte demasiado por distintas cosas',
      'Problemas para relajarte',
      'Estar tan inquieto/a que cuesta quedarse sentado/a',
      'Molestarte o irritarte con facilidad',
      'Sentir miedo de que algo terrible pueda pasar',
    ],
    optionsEn: [
      'Not at all',
      'Several days',
      'More than half the days',
      'Nearly every day',
    ],
    optionsEs: [
      'Nunca',
      'Varios días',
      'Más de la mitad de los días',
      'Casi todos los días',
    ],
    values: [0, 1, 2, 3],
    maxScore: 21,
  ),
};

int scoreAssessment(String id, List<int> answers) {
  final sum = answers.fold<int>(0, (a, b) => a + b);
  return id == 'who5' ? sum * 4 : sum;
}

String assessmentBand(String id, int score, bool es) {
  if (id == 'who5') {
    return score < 50
        ? (es
              ? 'Por debajo de 50: vale la pena hablarlo con tu equipo de cuidado.'
              : 'Below 50: worth discussing with your care team.')
        : (es ? '50 o más.' : '50 or above.');
  }
  if (id == 'phq9' || id == 'gad7') {
    final band = score < 5
        ? (es ? 'mínimo' : 'minimal')
        : score < 10
        ? (es ? 'leve' : 'mild')
        : score < 15
        ? (es ? 'moderado' : 'moderate')
        : (es ? 'más alto' : 'higher');
    return es
        ? 'Rango $band. Es un cribado, no un diagnóstico.'
        : '$band range. This is a screen, not a diagnosis.';
  }
  return '';
}

// ---------------------------------------------------------------------
// Symptom groups
// ---------------------------------------------------------------------

class SymptomGroupDef {
  const SymptomGroupDef(
    this.id,
    this.nameEn,
    this.nameEs,
    this.kind,
    this.symptoms,
  );
  final String id, nameEn, nameEs, kind; // everyday | condition
  final List<String> symptoms; // canonical English
  String name(bool es) => es ? nameEs : nameEn;
}

const List<SymptomGroupDef> kSymptomGroups = [
  SymptomGroupDef('long_covid', 'Long COVID', 'COVID prolongado', 'condition', [
    'Fatigue',
    'Brain fog',
    'Breathlessness',
    'Post-exertional malaise',
    'Palpitations',
    'Sleep problems',
  ]),
  SymptomGroupDef('flare', 'Flare-up', 'Brote', 'everyday', [
    'Fatigue',
    'Joint pain',
    'Headache',
    'Muscle pain',
    'Fever',
    'Rash',
  ]),
  SymptomGroupDef('fibro', 'Fibromyalgia', 'Fibromialgia', 'condition', [
    'Back pain',
    'Joint pain',
    'Fatigue',
    'Sleep problems',
    'Brain fog',
    'Muscle pain',
  ]),
  SymptomGroupDef('mecfs', 'ME/CFS', 'EM/SFC', 'condition', [
    'Fatigue',
    'Post-exertional malaise',
    'Brain fog',
    'Sleep problems',
    'Dizziness',
    'Pain',
  ]),
  SymptomGroupDef(
    'everyday',
    'Everyday check-in',
    'Registro diario',
    'everyday',
    ['Fatigue', 'Headache', 'Back pain', 'Mood', 'Sleep problems', 'Nausea'],
  ),
  SymptomGroupDef(
    'energy_sleep',
    'Energy & sleep',
    'Energía y sueño',
    'everyday',
    [
      'Fatigue',
      'Brain fog',
      'Insomnia',
      'Sleep problems',
      'Daytime sleepiness',
    ],
  ),
  SymptomGroupDef(
    'pots',
    'POTS / dysautonomia',
    'POTS / disautonomía',
    'condition',
    [
      'Dizziness',
      'Palpitations',
      'Fatigue',
      'Brain fog',
      'Nausea',
      'Lightheadedness',
    ],
  ),
  SymptomGroupDef('lupus', 'Lupus', 'Lupus', 'condition', [
    'Fatigue',
    'Joint pain',
    'Muscle pain',
    'Rash',
    'Fever',
    'Mouth sores',
  ]),
  SymptomGroupDef('pain', 'Pain', 'Dolor', 'everyday', [
    'Back pain',
    'Joint pain',
    'Muscle pain',
    'Headache',
    'Neck pain',
    'Wrist pain',
    'Leg pain',
    'Arm pain',
    'Skin pain',
    'Bladder pain',
    'Painful urination',
    'Pain from touch',
    'Painful bowel movement',
  ]),
  SymptomGroupDef(
    'heds',
    'Hypermobility (hEDS / HSD)',
    'Hipermovilidad (hEDS / HSD)',
    'condition',
    [
      'Joint pain',
      'Back pain',
      'Muscle pain',
      'Fatigue',
      'Dizziness',
      'Subluxation',
    ],
  ),
  SymptomGroupDef('period', 'Period', 'Período', 'everyday', [
    'Menstrual cramps',
    'Fatigue',
    'Headache',
    'Bloating',
    'Mood',
    'Back pain',
  ]),
  SymptomGroupDef(
    'ra',
    'Rheumatoid arthritis',
    'Artritis reumatoide',
    'condition',
    ['Joint pain', 'Stiffness', 'Swelling', 'Fatigue', 'Fever'],
  ),
  SymptomGroupDef(
    'ms',
    'Multiple sclerosis',
    'Esclerosis múltiple',
    'condition',
    [
      'Fatigue',
      'Numbness',
      'Tingling',
      'Brain fog',
      'Weakness',
      'Vision changes',
    ],
  ),
  SymptomGroupDef('mood_mind', 'Mood & mind', 'Ánimo y mente', 'everyday', [
    'Anxiety',
    'Low mood',
    'Trouble focusing',
    'Irritability',
    'Sleep problems',
  ]),
  SymptomGroupDef('migraine', 'Migraine day', 'Día de migraña', 'condition', [
    'Migraine',
    'Nausea',
    'Light sensitivity',
    'Sound sensitivity',
    'Aura',
    'Headache',
  ]),
  SymptomGroupDef('endo', 'Endometriosis', 'Endometriosis', 'condition', [
    'Pelvic pain',
    'Menstrual cramps',
    'Bloating',
    'Fatigue',
    'Back pain',
    'Painful bowel movement',
  ]),
  SymptomGroupDef('pcos', 'PCOS', 'SOP', 'condition', [
    'Irregular period',
    'Hair loss',
    'Fatigue',
    'Acne',
    'Mood',
    'Weight change',
  ]),
  SymptomGroupDef('tummy', 'Tummy & gut', 'Barriga e intestino', 'everyday', [
    'Abdominal pain',
    'Bloating',
    'Nausea',
    'Constipation',
    'Diarrhea',
    'Reflux',
  ]),
  SymptomGroupDef('cold_flu', 'Cold & flu', 'Resfriado y gripe', 'everyday', [
    'Fever',
    'Cough',
    'Sore throat',
    'Congestion',
    'Fatigue',
    'Headache',
  ]),
  SymptomGroupDef('ibs', 'IBS', 'SII', 'condition', [
    'Abdominal pain',
    'Bloating',
    'Diarrhea',
    'Constipation',
    'Nausea',
    'Urgency',
  ]),
  SymptomGroupDef('celiac', 'Celiac', 'Celíaco', 'condition', [
    'Abdominal pain',
    'Bloating',
    'Diarrhea',
    'Fatigue',
    'Brain fog',
    'Gluten exposure',
  ]),
  SymptomGroupDef('mcas', 'MCAS', 'MCAS', 'condition', [
    'Flushing',
    'Hives',
    'Itching',
    'Abdominal pain',
    'Brain fog',
    'Palpitations',
  ]),
  SymptomGroupDef('cvid', 'CVID', 'IDCV', 'condition', [
    'Cough',
    'Congestion',
    'Fever',
    'Fatigue',
    'Diarrhea',
    'Infection symptoms',
  ]),
  SymptomGroupDef('yao', 'Yao syndrome', 'Síndrome de Yao', 'condition', [
    'Fever',
    'Rash',
    'Joint pain',
    'Abdominal pain',
    'Fatigue',
  ]),
  SymptomGroupDef(
    'gastroparesis',
    'Gastroparesis',
    'Gastroparesia',
    'condition',
    [
      'Nausea',
      'Bloating',
      'Early fullness',
      'Vomiting',
      'Abdominal pain',
      'Reflux',
    ],
  ),
];

/// Spanish display for canonical symptoms (stored value stays English).
const Map<String, String> kSymptomEs = {
  'Fatigue': 'Fatiga',
  'Brain fog': 'Niebla mental',
  'Breathlessness': 'Falta de aire',
  'Post-exertional malaise': 'Malestar post-esfuerzo',
  'Palpitations': 'Palpitaciones',
  'Sleep problems': 'Problemas de sueño',
  'Joint pain': 'Dolor articular',
  'Headache': 'Dolor de cabeza',
  'Muscle pain': 'Dolor muscular',
  'Fever': 'Fiebre',
  'Rash': 'Sarpullido',
  'Back pain': 'Dolor de espalda',
  'Dizziness': 'Mareo',
  'Pain': 'Dolor',
  'Mood': 'Ánimo',
  'Nausea': 'Náuseas',
  'Insomnia': 'Insomnio',
  'Daytime sleepiness': 'Somnolencia diurna',
  'Lightheadedness': 'Aturdimiento',
  'Mouth sores': 'Llagas en la boca',
  'Neck pain': 'Dolor de cuello',
  'Wrist pain': 'Dolor de muñeca',
  'Leg pain': 'Dolor de pierna',
  'Arm pain': 'Dolor de brazo',
  'Skin pain': 'Dolor en la piel',
  'Bladder pain': 'Dolor de vejiga',
  'Painful urination': 'Dolor al orinar',
  'Pain from touch': 'Dolor al tacto',
  'Painful bowel movement': 'Dolor al evacuar',
  'Subluxation': 'Subluxación',
  'Menstrual cramps': 'Cólicos menstruales',
  'Bloating': 'Hinchazón',
  'Stiffness': 'Rigidez',
  'Swelling': 'Inflamación',
  'Numbness': 'Entumecimiento',
  'Tingling': 'Hormigueo',
  'Weakness': 'Debilidad',
  'Vision changes': 'Cambios de visión',
  'Anxiety': 'Ansiedad',
  'Low mood': 'Ánimo bajo',
  'Trouble focusing': 'Problemas de concentración',
  'Irritability': 'Irritabilidad',
  'Migraine': 'Migraña',
  'Light sensitivity': 'Sensibilidad a la luz',
  'Sound sensitivity': 'Sensibilidad al sonido',
  'Aura': 'Aura',
  'Pelvic pain': 'Dolor pélvico',
  'Irregular period': 'Período irregular',
  'Hair loss': 'Caída de cabello',
  'Acne': 'Acné',
  'Weight change': 'Cambio de peso',
  'Abdominal pain': 'Dolor abdominal',
  'Constipation': 'Estreñimiento',
  'Diarrhea': 'Diarrea',
  'Reflux': 'Reflujo',
  'Cough': 'Tos',
  'Sore throat': 'Dolor de garganta',
  'Congestion': 'Congestión',
  'Urgency': 'Urgencia',
  'Gluten exposure': 'Exposición al gluten',
  'Flushing': 'Enrojecimiento',
  'Hives': 'Urticaria',
  'Itching': 'Picazón',
  'Infection symptoms': 'Síntomas de infección',
  'Early fullness': 'Saciedad temprana',
  'Vomiting': 'Vómito',
};

String symptomDisplay(String canonical, bool es) =>
    es ? (kSymptomEs[canonical] ?? canonical) : canonical;

List<String> get allCatalogSymptoms {
  final seen = <String>{};
  return [
    for (final g in kSymptomGroups)
      for (final s in g.symptoms)
        if (seen.add(s)) s,
  ]..sort();
}

/// Most recent prior day's symptom set (for "Copy from N days ago").
({int daysAgo, List<String> symptoms})? copyCandidate(
  List<SymptomEntry> entries, {
  DateTime? now,
}) {
  final today = DateTime(
    (now ?? DateTime.now()).year,
    (now ?? DateTime.now()).month,
    (now ?? DateTime.now()).day,
  );
  final byDay = <DateTime, Set<String>>{};
  for (final e in entries) {
    if (e.symptom == 'Daily note') continue;
    final day = DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day);
    if (!day.isBefore(today)) continue;
    byDay.putIfAbsent(day, () => {}).add(e.symptom);
  }
  if (byDay.isEmpty) return null;
  final latest = byDay.keys.reduce((a, b) => a.isAfter(b) ? a : b);
  return (
    daysAgo: today.difference(latest).inDays,
    symptoms: byDay[latest]!.toList()..sort(),
  );
}

// ---------------------------------------------------------------------
// Insights widgets / lessons / tasks
// ---------------------------------------------------------------------

const List<String> kWidgetIds = [
  'hrv',
  'mood',
  'heart_rate',
  'weather',
  'air_pressure',
  'steps',
  'sleep',
  'streak',
];

class LessonDef {
  const LessonDef(
    this.number,
    this.unitEn,
    this.unitEs,
    this.titleEn,
    this.titleEs,
    this.minutes,
    this.bodyEn,
    this.bodyEs,
  );
  final int number, minutes;
  final String unitEn, unitEs, titleEn, titleEs, bodyEn, bodyEs;
}

/// Original wording. Sources named: NICE NG206 (ME/CFS) and CDC
/// ME/CFS activity guidance, general education only.
const List<LessonDef> kLessons = [
  LessonDef(
    1,
    'Unit 1 · Foundations',
    'Unidad 1 · Bases',
    'Notice Your Signals',
    'Nota tus señales',
    4,
    'Early signals are information, not failure. Note heaviness, '
        'fog, irritability or a need to lie down, and log them so '
        'patterns become visible over time.',
    'Las señales tempranas son información, no un fracaso. '
        'Regístralas para ver patrones con el tiempo.',
  ),
  LessonDef(
    2,
    'Unit 1 · Foundations',
    'Unidad 1 · Bases',
    'Your Energy Budget',
    'Tu presupuesto de energía',
    5,
    'Think of energy as a daily budget. Plan the must-dos first, '
        'leave a margin, and let optional things wait for a '
        'steadier day.',
    'Piensa en la energía como un presupuesto diario. Planea lo '
        'esencial primero y deja un margen.',
  ),
  LessonDef(
    3,
    'Unit 2 · Pacing',
    'Unidad 2 · Ritmo',
    'Rest Breaks That Count',
    'Descansos que cuentan',
    4,
    'Short planned rests work better than one collapse. Set a '
        'timer, rest before it rings, and note how you feel after.',
    'Descansos cortos y planeados funcionan mejor que un '
        'colapso. Usa un temporizador y registra cómo te sientes.',
  ),
  LessonDef(
    4,
    'Unit 2 · Pacing',
    'Unidad 2 · Ritmo',
    'A Gentle Flare Plan',
    'Un plan suave para brotes',
    5,
    'Write your flare plan on a good day: what to cancel, who to '
        'tell, what helps. On a hard day you only follow the list.',
    'Escribe tu plan para brotes en un buen día: qué cancelar, '
        'a quién avisar, qué ayuda.',
  ),
  LessonDef(
    5,
    'Unit 3 · Pacing',
    'Unidad 3 · Ritmo',
    'Rest Before the Warning Light',
    'Descansa antes de la señal',
    6,
    'Many people rest only after symptoms spike. Pacing asks '
        'for rest a little earlier, while prevention still works '
        'best. Rest is an active part of the plan, not giving up.',
    'Muchas personas descansan solo cuando los síntomas suben. '
        'El ritmo pide descansar un poco antes. Descansar es '
        'parte activa del plan.',
  ),
  LessonDef(
    6,
    'Unit 3 · Pacing',
    'Unidad 3 · Ritmo',
    'When Good Days Trick You',
    'Cuando los buenos días engañan',
    7,
    'Good days are wonderful, and they can tempt us to catch up '
        'on everything at once. CDC guidance notes this push can '
        'lead to a crash. Enjoy the good day, and keep a margin.',
    'Los buenos días pueden tentar a recuperar todo de golpe. '
        'La guía de los CDC nota que eso puede causar un bajón. '
        'Disfruta el día y guarda un margen.',
  ),
  LessonDef(
    7,
    'Unit 3 · Pacing',
    'Unidad 3 · Ritmo',
    'Plan the Day You Have',
    'Planea el día que tienes',
    6,
    'Plan for an average day, not your best day. If the day '
        'turns out harder, your backup plan keeps it from '
        'becoming a crisis. Sources: NICE NG206; CDC ME/CFS '
        'activity guidance. General education, not medical advice.',
    'Planea para un día promedio, no tu mejor día. Fuentes: '
        'NICE NG206; guía CDC sobre EM/SFC. Educación general, '
        'no consejo médico.',
  ),
];

const List<(String, String, String, String)> kQuickTasks = [
  // id, category, en, es
  ('water', 'nutrition', 'Drink a glass of water', 'Beber un vaso de agua'),
  ('meal', 'nutrition', 'Eat a nourishing meal', 'Comer una comida nutritiva'),
  ('medication', 'quick', 'Take my medication', 'Tomar mi medicación'),
  ('teeth', 'quick', 'Brush my teeth', 'Cepillarme los dientes'),
  ('walk', 'movement', 'Go for a gentle walk', 'Dar un paseo suave'),
  (
    'rest',
    'movement',
    'Take a proper rest break',
    'Tomar un descanso de verdad',
  ),
  ('stretch', 'movement', 'Gentle stretch', 'Estiramiento suave'),
  ('snack', 'nutrition', 'Eat a snack', 'Comer un bocadillo'),
];

/// Medication consistency for the last 30 days: per-day ratio of
/// taken to scheduled doses (null = nothing scheduled that day).
List<double?> medConsistency30({
  required List<MedicationSchedule> schedules,
  required List<MedicationEntry> logs,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  return [
    for (var i = 29; i >= 0; i--)
      () {
        final day = DateTime(
          today.year,
          today.month,
          today.day,
        ).subtract(Duration(days: i));
        final doses = computeDueList(
          schedules: schedules
              .where(
                (s) => !s.createdAt.isAfter(
                  day.add(const Duration(hours: 23, minutes: 59)),
                ),
              )
              .toList(),
          medicationLogs: logs,
          now: day.add(const Duration(hours: 23, minutes: 59)),
        );
        if (doses.isEmpty) return null;
        final taken = doses.where((d) => d.state == DoseState.taken).length;
        return taken / doses.length;
      }(),
  ];
}
