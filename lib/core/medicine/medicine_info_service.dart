import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/error/app_logger.dart';

/// HTTP callback signature enabling deterministic offline/mock unit testing.
typedef MedicineHttpGet = Future<({int statusCode, String body})?> Function(
  Uri uri,
  Duration timeout,
);

/// Resolved medicine metadata returned from QR, OpenFDA, or SQLite v2 cache.
class MedicineInfoResult {
  const MedicineInfoResult({
    required this.displayName,
    this.genericName,
    this.brandName,
    this.dosageNote,
    this.purposeSummary = '',
    this.usageInstructions = '',
    this.infoSource = 'OpenFDA',
    this.fromCache = false,
    this.suggestedQuantity,
    this.suggestedTime,
  });

  final String displayName;
  final String? genericName;
  final String? brandName;
  final String? dosageNote;
  final String purposeSummary;
  final String usageInstructions;
  final String infoSource;
  final bool fromCache;
  final int? suggestedQuantity;
  final ({int hour, int minute})? suggestedTime;
}

/// Bundled offline medicine reference entry for instant zero-network auto-fill.
class BundledMedicineEntry {
  const BundledMedicineEntry({
    required this.displayName,
    this.genericName,
    this.brandName,
    required this.purposeSummary,
    required this.usageInstructions,
  });

  final String displayName;
  final String? genericName;
  final String? brandName;
  final String purposeSummary;
  final String usageInstructions;

  MedicineInfoResult toResult() {
    return MedicineInfoResult(
      displayName: displayName,
      genericName: genericName,
      brandName: brandName,
      purposeSummary: purposeSummary,
      usageInstructions: usageInstructions,
      infoSource: 'Offline Dictionary',
    );
  }
}

const BundledMedicineEntry _kMetformin = BundledMedicineEntry(
  displayName: 'Metformin',
  genericName: 'Metformin Hydrochloride',
  brandName: 'Glucophage',
  purposeSummary: 'Helps lower and control blood sugar in type 2 diabetes.',
  usageInstructions:
      'Take with or right after meals with water to reduce stomach upset.',
);

const BundledMedicineEntry _kSitagliptin = BundledMedicineEntry(
  displayName: 'Sitagliptin',
  genericName: 'Sitagliptin',
  brandName: 'Januvia',
  purposeSummary: 'Helps regulate insulin and lower blood sugar in type 2 diabetes.',
  usageInstructions: 'Take once daily with or without food at the same time each day.',
);

const BundledMedicineEntry _kEmpagliflozin = BundledMedicineEntry(
  displayName: 'Empagliflozin',
  genericName: 'Empagliflozin',
  brandName: 'Jardiance',
  purposeSummary:
      'Lowers blood sugar and supports heart and kidney health in type 2 diabetes.',
  usageInstructions:
      'Take once daily in the morning with or without food; stay well hydrated.',
);

const BundledMedicineEntry _kGlimepiride = BundledMedicineEntry(
  displayName: 'Glimepiride',
  genericName: 'Glimepiride',
  brandName: 'Amaryl',
  purposeSummary: 'Stimulates insulin release to control blood sugar levels.',
  usageInstructions:
      'Take once daily with breakfast or the first main meal; watch for low blood sugar.',
);

const BundledMedicineEntry _kGliclazide = BundledMedicineEntry(
  displayName: 'Gliclazide',
  genericName: 'Gliclazide',
  brandName: 'Diamicron',
  purposeSummary: 'Helps lower blood glucose in adults with type 2 diabetes.',
  usageInstructions: 'Take before or with breakfast; swallow modified-release tablets whole.',
);

const BundledMedicineEntry _kDapagliflozin = BundledMedicineEntry(
  displayName: 'Dapagliflozin',
  genericName: 'Dapagliflozin',
  brandName: 'Forxiga',
  purposeSummary: 'Helps control blood sugar and protects heart and kidney function.',
  usageInstructions: 'Take once daily in the morning with or without food.',
);

const BundledMedicineEntry _kVildagliptin = BundledMedicineEntry(
  displayName: 'Vildagliptin',
  genericName: 'Vildagliptin',
  brandName: 'Galvus',
  purposeSummary: 'Improves blood sugar control in type 2 diabetes.',
  usageInstructions: 'Take once or twice daily with or without meals as prescribed.',
);

const BundledMedicineEntry _kPioglitazone = BundledMedicineEntry(
  displayName: 'Pioglitazone',
  genericName: 'Pioglitazone',
  purposeSummary: 'Improves insulin sensitivity to help manage type 2 diabetes.',
  usageInstructions: 'Take once daily with or without food.',
);

const BundledMedicineEntry _kAmlodipine = BundledMedicineEntry(
  displayName: 'Amlodipine',
  genericName: 'Amlodipine Besylate',
  brandName: 'Norvasc / Sofvasc',
  purposeSummary: 'Lowers high blood pressure and helps prevent chest pain (angina).',
  usageInstructions: 'Take once daily with or without food at a consistent time.',
);

const BundledMedicineEntry _kLosartan = BundledMedicineEntry(
  displayName: 'Losartan',
  genericName: 'Losartan Potassium',
  brandName: 'Cozaar',
  purposeSummary: 'Relaxes blood vessels to lower blood pressure and protect kidneys.',
  usageInstructions: 'Take once or twice daily with or without food.',
);

const BundledMedicineEntry _kTelmisartan = BundledMedicineEntry(
  displayName: 'Telmisartan',
  genericName: 'Telmisartan',
  brandName: 'Micardis',
  purposeSummary: 'Lowers high blood pressure and reduces cardiovascular risk.',
  usageInstructions: 'Take once daily with or without food.',
);

const BundledMedicineEntry _kValsartan = BundledMedicineEntry(
  displayName: 'Valsartan',
  genericName: 'Valsartan',
  brandName: 'Diovan',
  purposeSummary: 'Treats high blood pressure and supports heart function.',
  usageInstructions: 'Take once or twice daily with or without meals.',
);

const BundledMedicineEntry _kLisinopril = BundledMedicineEntry(
  displayName: 'Lisinopril',
  genericName: 'Lisinopril',
  brandName: 'Zestril',
  purposeSummary: 'ACE inhibitor used to lower blood pressure and protect the heart.',
  usageInstructions: 'Take once daily at the same time with or without food.',
);

const BundledMedicineEntry _kRamipril = BundledMedicineEntry(
  displayName: 'Ramipril',
  genericName: 'Ramipril',
  brandName: 'Tritace',
  purposeSummary: 'Controls high blood pressure and supports heart recovery.',
  usageInstructions: 'Take once daily with water, with or without food.',
);

const BundledMedicineEntry _kEnalapril = BundledMedicineEntry(
  displayName: 'Enalapril',
  genericName: 'Enalapril Maleate',
  purposeSummary: 'Lowers blood pressure and reduces strain on the heart.',
  usageInstructions: 'Take once or twice daily with or without meals.',
);

const BundledMedicineEntry _kBisoprolol = BundledMedicineEntry(
  displayName: 'Bisoprolol',
  genericName: 'Bisoprolol Fumarate',
  brandName: 'Concor',
  purposeSummary: 'Slows heart rate and lowers blood pressure for heart protection.',
  usageInstructions: 'Take once daily in the morning with or without food.',
);

const BundledMedicineEntry _kAtenolol = BundledMedicineEntry(
  displayName: 'Atenolol',
  genericName: 'Atenolol',
  brandName: 'Tenormin',
  purposeSummary: 'Beta-blocker used for high blood pressure and heart rhythm control.',
  usageInstructions: 'Take once daily with water; do not stop suddenly without medical advice.',
);

const BundledMedicineEntry _kMetoprolol = BundledMedicineEntry(
  displayName: 'Metoprolol',
  genericName: 'Metoprolol Tartrate / Succinate',
  brandName: 'Betaloc',
  purposeSummary: 'Controls blood pressure, chest pain, and rapid heart rate.',
  usageInstructions: 'Take with or immediately after a meal; do not crush extended-release tablets.',
);

const BundledMedicineEntry _kCarvedilol = BundledMedicineEntry(
  displayName: 'Carvedilol',
  genericName: 'Carvedilol',
  brandName: 'Coreg',
  purposeSummary: 'Treats high blood pressure and heart failure.',
  usageInstructions: 'Take with food to slow absorption and reduce dizziness.',
);

const BundledMedicineEntry _kNebivolol = BundledMedicineEntry(
  displayName: 'Nebivolol',
  genericName: 'Nebivolol',
  purposeSummary: 'Relaxes blood vessels and lowers high blood pressure.',
  usageInstructions: 'Take once daily with or without food.',
);

const BundledMedicineEntry _kHctz = BundledMedicineEntry(
  displayName: 'Hydrochlorothiazide',
  genericName: 'Hydrochlorothiazide',
  purposeSummary: 'Water pill (diuretic) that reduces fluid retention and blood pressure.',
  usageInstructions: 'Take in the morning with food to avoid nighttime urination.',
);

const BundledMedicineEntry _kFurosemide = BundledMedicineEntry(
  displayName: 'Furosemide',
  genericName: 'Furosemide',
  brandName: 'Lasix',
  purposeSummary: 'Removes excess fluid and swelling caused by heart, kidney, or liver issues.',
  usageInstructions: 'Take in the morning or early afternoon to avoid disturbing sleep.',
);

const BundledMedicineEntry _kSpironolactone = BundledMedicineEntry(
  displayName: 'Spironolactone',
  genericName: 'Spironolactone',
  brandName: 'Aldactone',
  purposeSummary: 'Potassium-sparing diuretic for blood pressure and fluid balance.',
  usageInstructions: 'Take once daily with food or milk to reduce stomach irritation.',
);

const BundledMedicineEntry _kAtorvastatin = BundledMedicineEntry(
  displayName: 'Atorvastatin',
  genericName: 'Atorvastatin Calcium',
  brandName: 'Lipitor',
  purposeSummary: 'Lowers LDL cholesterol and triglycerides to protect against heart disease.',
  usageInstructions: 'Take once daily, commonly in the evening, with or without food.',
);

const BundledMedicineEntry _kRosuvastatin = BundledMedicineEntry(
  displayName: 'Rosuvastatin',
  genericName: 'Rosuvastatin Calcium',
  brandName: 'Crestor',
  purposeSummary: 'Lowers bad cholesterol and raises HDL to reduce cardiovascular risk.',
  usageInstructions: 'Take once daily at any consistent time, with or without food.',
);

const BundledMedicineEntry _kSimvastatin = BundledMedicineEntry(
  displayName: 'Simvastatin',
  genericName: 'Simvastatin',
  brandName: 'Zocor',
  purposeSummary: 'Reduces blood cholesterol and lowers heart attack/stroke risk.',
  usageInstructions: 'Take once daily in the evening; avoid grapefruit juice.',
);

const BundledMedicineEntry _kAspirin = BundledMedicineEntry(
  displayName: 'Aspirin',
  genericName: 'Acetylsalicylic Acid',
  brandName: 'Loprin',
  purposeSummary: 'Low-dose blood thinner for heart/stroke prevention, or pain/fever relief.',
  usageInstructions: 'Take after meals with a full glass of water to protect the stomach.',
);

const BundledMedicineEntry _kClopidogrel = BundledMedicineEntry(
  displayName: 'Clopidogrel',
  genericName: 'Clopidogrel Bisulfate',
  brandName: 'Plavix / Lowplat',
  purposeSummary: 'Antiplatelet medicine that helps prevent blood clots and strokes.',
  usageInstructions: 'Take once daily at the same time with or without food.',
);

const BundledMedicineEntry _kNitroglycerin = BundledMedicineEntry(
  displayName: 'Nitroglycerin',
  genericName: 'Glyceryl Trinitrate',
  brandName: 'Angised',
  purposeSummary: 'Quickly relieves or prevents angina (heart-related chest pain).',
  usageInstructions: 'Dissolve under the tongue while seated when chest pain occurs.',
);

const BundledMedicineEntry _kOmeprazole = BundledMedicineEntry(
  displayName: 'Omeprazole',
  genericName: 'Omeprazole',
  brandName: 'Risek',
  purposeSummary: 'Reduces stomach acid for acid reflux, heartburn, and ulcers.',
  usageInstructions: 'Take 30 to 60 minutes before breakfast on an empty stomach; swallow whole.',
);

const BundledMedicineEntry _kEsomeprazole = BundledMedicineEntry(
  displayName: 'Esomeprazole',
  genericName: 'Esomeprazole',
  brandName: 'Nexum / Nexium',
  purposeSummary: 'Controls excess stomach acid, GERD, and gastric irritation.',
  usageInstructions: 'Take 30 to 60 minutes before a meal, preferably in the morning.',
);

const BundledMedicineEntry _kPantoprazole = BundledMedicineEntry(
  displayName: 'Pantoprazole',
  genericName: 'Pantoprazole',
  brandName: 'Controloc',
  purposeSummary: 'Reduces stomach acid to heal ulcers and relieve acid reflux.',
  usageInstructions: 'Take 30 minutes before breakfast; swallow the tablet whole.',
);

const BundledMedicineEntry _kRabeprazole = BundledMedicineEntry(
  displayName: 'Rabeprazole',
  genericName: 'Rabeprazole Sodium',
  purposeSummary: 'Suppresses stomach acid for GERD and ulcer protection.',
  usageInstructions: 'Take once daily before breakfast without crushing or chewing.',
);

const BundledMedicineEntry _kFamotidine = BundledMedicineEntry(
  displayName: 'Famotidine',
  genericName: 'Famotidine',
  brandName: 'Pepcid',
  purposeSummary: 'H2 blocker that relieves heartburn, indigestion, and acid reflux.',
  usageInstructions: 'Take before meals or at bedtime with water as directed.',
);

const BundledMedicineEntry _kDomperidone = BundledMedicineEntry(
  displayName: 'Domperidone',
  genericName: 'Domperidone',
  brandName: 'Motilium',
  purposeSummary: 'Relieves nausea, vomiting, bloating, and slow stomach emptying.',
  usageInstructions: 'Take 15 to 30 minutes before meals.',
);

const BundledMedicineEntry _kOndansetron = BundledMedicineEntry(
  displayName: 'Ondansetron',
  genericName: 'Ondansetron',
  brandName: 'Zofran',
  purposeSummary: 'Prevents and treats nausea and vomiting.',
  usageInstructions: 'Take with or without food as prescribed.',
);

const BundledMedicineEntry _kSucralfate = BundledMedicineEntry(
  displayName: 'Sucralfate',
  genericName: 'Sucralfate',
  purposeSummary: 'Coats and protects stomach and duodenal ulcers from acid.',
  usageInstructions: 'Take on an empty stomach 1 hour before meals.',
);

const BundledMedicineEntry _kParacetamol = BundledMedicineEntry(
  displayName: 'Paracetamol',
  genericName: 'Paracetamol (Acetaminophen)',
  brandName: 'Panadol / Calpol',
  purposeSummary: 'Relieves mild-to-moderate pain and reduces fever.',
  usageInstructions:
      'Take with water with or without food; leave at least 4–6 hours between doses.',
);

const BundledMedicineEntry _kIbuprofen = BundledMedicineEntry(
  displayName: 'Ibuprofen',
  genericName: 'Ibuprofen',
  brandName: 'Brufen',
  purposeSummary: 'Anti-inflammatory pain reliever for joint pain, swelling, and fever.',
  usageInstructions: 'Always take with or after food or milk to protect the stomach.',
);

const BundledMedicineEntry _kDiclofenac = BundledMedicineEntry(
  displayName: 'Diclofenac',
  genericName: 'Diclofenac Sodium / Potassium',
  brandName: 'Voltaren',
  purposeSummary: 'NSAID used to reduce joint inflammation, arthritis pain, and swelling.',
  usageInstructions: 'Take with or right after a meal; swallow enteric-coated tablets whole.',
);

const BundledMedicineEntry _kMefenamicAcid = BundledMedicineEntry(
  displayName: 'Mefenamic Acid',
  genericName: 'Mefenamic Acid',
  brandName: 'Ponstan',
  purposeSummary: 'Relieves mild-to-moderate pain, muscle aches, and cramps.',
  usageInstructions: 'Take with or immediately after food.',
);

const BundledMedicineEntry _kNaproxen = BundledMedicineEntry(
  displayName: 'Naproxen',
  genericName: 'Naproxen Sodium',
  brandName: 'Synflex',
  purposeSummary: 'Long-acting anti-inflammatory pain reliever for arthritis and body pain.',
  usageInstructions: 'Take with food or milk and plenty of water.',
);

const BundledMedicineEntry _kCelecoxib = BundledMedicineEntry(
  displayName: 'Celecoxib',
  genericName: 'Celecoxib',
  brandName: 'Celebrex',
  purposeSummary: 'Targeted anti-inflammatory medicine for arthritis and joint stiffness.',
  usageInstructions: 'Take with or without food; take with a meal if stomach upset occurs.',
);

const BundledMedicineEntry _kCetirizine = BundledMedicineEntry(
  displayName: 'Cetirizine',
  genericName: 'Cetirizine Hydrochloride',
  brandName: 'Rigix / Zyrtec',
  purposeSummary: 'Relieves sneezing, runny nose, itching, and allergy symptoms.',
  usageInstructions: 'Take once daily, preferably in the evening if mild drowsiness occurs.',
);

const BundledMedicineEntry _kLoratadine = BundledMedicineEntry(
  displayName: 'Loratadine',
  genericName: 'Loratadine',
  brandName: 'Claritin',
  purposeSummary: 'Non-drowsy antihistamine for seasonal allergies and hives.',
  usageInstructions: 'Take once daily with or without food.',
);

const BundledMedicineEntry _kFexofenadine = BundledMedicineEntry(
  displayName: 'Fexofenadine',
  genericName: 'Fexofenadine Hydrochloride',
  brandName: 'Telfast',
  purposeSummary: 'Non-drowsy antihistamine for hay fever, sneezing, and skin allergies.',
  usageInstructions: 'Take once daily with water; avoid fruit juices around dose time.',
);

const BundledMedicineEntry _kMontelukast = BundledMedicineEntry(
  displayName: 'Montelukast',
  genericName: 'Montelukast Sodium',
  brandName: 'Singulair',
  purposeSummary: 'Helps prevent asthma wheezing and relieves allergic rhinitis.',
  usageInstructions: 'Take once daily in the evening with or without food.',
);

const BundledMedicineEntry _kLevocetirizine = BundledMedicineEntry(
  displayName: 'Levocetirizine',
  genericName: 'Levocetirizine',
  brandName: 'Xyzal',
  purposeSummary: 'Treats nasal allergies, watery eyes, and chronic hives.',
  usageInstructions: 'Take once daily in the evening with or without food.',
);

const BundledMedicineEntry _kAzithromycin = BundledMedicineEntry(
  displayName: 'Azithromycin',
  genericName: 'Azithromycin',
  brandName: 'Zithromax',
  purposeSummary: 'Macrolide antibiotic for respiratory, ear, throat, and skin infections.',
  usageInstructions: 'Take once daily at the same time; finish the full prescribed course.',
);

const BundledMedicineEntry _kAmoxicillin = BundledMedicineEntry(
  displayName: 'Amoxicillin',
  genericName: 'Amoxicillin / Co-Amoxiclav',
  brandName: 'Augmentin',
  purposeSummary: 'Broad-spectrum antibiotic for bacterial chest, sinus, and urinary infections.',
  usageInstructions: 'Take at the start of a meal to reduce stomach upset; complete the course.',
);

const BundledMedicineEntry _kCiprofloxacin = BundledMedicineEntry(
  displayName: 'Ciprofloxacin',
  genericName: 'Ciprofloxacin',
  brandName: 'Ciproxin',
  purposeSummary: 'Antibiotic used for urinary tract and bacterial infections.',
  usageInstructions:
      'Take with water; avoid taking with dairy or calcium/iron supplements within 2 hours.',
);

const BundledMedicineEntry _kCefixime = BundledMedicineEntry(
  displayName: 'Cefixime',
  genericName: 'Cefixime',
  brandName: 'Cefspan',
  purposeSummary: 'Cephalosporin antibiotic for throat, chest, and urinary infections.',
  usageInstructions: 'Take once or twice daily with or without food; finish the full course.',
);

const BundledMedicineEntry _kLevofloxacin = BundledMedicineEntry(
  displayName: 'Levofloxacin',
  genericName: 'Levofloxacin',
  purposeSummary: 'Antibiotic for respiratory, sinus, and urinary tract infections.',
  usageInstructions: 'Take once daily with a full glass of water; separate from antacids/iron.',
);

const BundledMedicineEntry _kDoxycycline = BundledMedicineEntry(
  displayName: 'Doxycycline',
  genericName: 'Doxycycline',
  purposeSummary: 'Antibiotic for chest, skin, and respiratory tract infections.',
  usageInstructions:
      'Take with food and a full glass of water while sitting upright; stay upright 30 mins.',
);

const BundledMedicineEntry _kMetronidazole = BundledMedicineEntry(
  displayName: 'Metronidazole',
  genericName: 'Metronidazole',
  brandName: 'Flagyl',
  purposeSummary: 'Treats stomach, dental, and anaerobic bacterial or parasitic infections.',
  usageInstructions: 'Take with or right after food; avoid alcohol during treatment.',
);

const BundledMedicineEntry _kLevothyroxine = BundledMedicineEntry(
  displayName: 'Levothyroxine',
  genericName: 'Levothyroxine Sodium',
  brandName: 'Thyrax',
  purposeSummary: 'Replaces thyroid hormone to treat an underactive thyroid (hypothyroidism).',
  usageInstructions:
      'Take on an empty stomach 30–60 minutes before breakfast; separate from calcium/iron by 4 hrs.',
);

const BundledMedicineEntry _kVitaminD3 = BundledMedicineEntry(
  displayName: 'Vitamin D3',
  genericName: 'Cholecalciferol',
  brandName: 'SunnyD',
  purposeSummary: 'Supports bone strength, calcium absorption, and immune health.',
  usageInstructions: 'Take with your largest meal containing healthy fats for best absorption.',
);

const BundledMedicineEntry _kMecobalamin = BundledMedicineEntry(
  displayName: 'Mecobalamin (Vitamin B12)',
  genericName: 'Mecobalamin',
  brandName: 'Methycobal',
  purposeSummary: 'Supports nerve health, red blood cells, and reduces tingling/numbness.',
  usageInstructions: 'Take once to three times daily with or after meals as advised.',
);

const BundledMedicineEntry _kFolicAcid = BundledMedicineEntry(
  displayName: 'Folic Acid',
  genericName: 'Folic Acid (Vitamin B9)',
  purposeSummary: 'Supports red blood cell production and prevents folate deficiency.',
  usageInstructions: 'Take once daily with or without food.',
);

const BundledMedicineEntry _kCalciumVitaminD = BundledMedicineEntry(
  displayName: 'Calcium + Vitamin D',
  genericName: 'Calcium Carbonate + Cholecalciferol',
  purposeSummary: 'Strengthens bones and helps prevent osteoporosis.',
  usageInstructions: 'Take with food for better absorption; separate from thyroid/iron doses.',
);

const BundledMedicineEntry _kIronSupplement = BundledMedicineEntry(
  displayName: 'Iron Supplement',
  genericName: 'Ferrous Sulfate / Fumarate',
  purposeSummary: 'Treats iron-deficiency anemia and restores hemoglobin levels.',
  usageInstructions:
      'Take with water or vitamin C; take after food if stomach upset occurs and avoid tea/milk.',
);

const BundledMedicineEntry _kSalbutamol = BundledMedicineEntry(
  displayName: 'Salbutamol',
  genericName: 'Salbutamol Sulfate',
  brandName: 'Ventolin',
  purposeSummary: 'Relaxes airway muscles to ease wheezing and shortness of breath.',
  usageInstructions: 'Use as directed for breathing relief or before triggers.',
);

const BundledMedicineEntry _kTamsulosin = BundledMedicineEntry(
  displayName: 'Tamsulosin',
  genericName: 'Tamsulosin Hydrochloride',
  brandName: 'Flomax',
  purposeSummary: 'Relaxes bladder and prostate muscles to improve urine flow.',
  usageInstructions: 'Take once daily 30 minutes after the same meal each day; swallow whole.',
);

const BundledMedicineEntry _kAllopurinol = BundledMedicineEntry(
  displayName: 'Allopurinol',
  genericName: 'Allopurinol',
  brandName: 'Zyloric',
  purposeSummary: 'Lowers uric acid levels to prevent gout flares and kidney stones.',
  usageInstructions: 'Take once daily after a meal with plenty of water.',
);

const BundledMedicineEntry _kGabapentin = BundledMedicineEntry(
  displayName: 'Gabapentin',
  genericName: 'Gabapentin',
  brandName: 'Neurontin',
  purposeSummary: 'Calms overactive nerve signals to relieve nerve pain.',
  usageInstructions: 'Take evenly spaced doses with or without food.',
);

const BundledMedicineEntry _kPregabalin = BundledMedicineEntry(
  displayName: 'Pregabalin',
  genericName: 'Pregabalin',
  brandName: 'Lyrica',
  purposeSummary: 'Relieves nerve pain (neuropathy) and calms nerve signaling.',
  usageInstructions: 'Take with or without food; bedtime dosing may help if sleepy.',
);

const BundledMedicineEntry _kPrednisolone = BundledMedicineEntry(
  displayName: 'Prednisolone',
  genericName: 'Prednisolone',
  purposeSummary: 'Corticosteroid that reduces severe inflammation and allergic flare-ups.',
  usageInstructions: 'Take in the morning with food to protect the stomach and sleep.',
);

const BundledMedicineEntry _kBetahistine = BundledMedicineEntry(
  displayName: 'Betahistine',
  genericName: 'Betahistine Dihydrochloride',
  brandName: 'Serc',
  purposeSummary: 'Improves inner-ear blood flow to relieve vertigo and dizziness.',
  usageInstructions: 'Take with or after meals to minimize stomach discomfort.',
);

/// Built-in offline medicine dictionary (~60+ common drugs & regional brand aliases).
const Map<String, BundledMedicineEntry> kBundledCommonMedicines =
    <String, BundledMedicineEntry>{
  // Diabetes
  'metformin': _kMetformin,
  'metformin hydrochloride': _kMetformin,
  'glucophage': _kMetformin,
  'sitagliptin': _kSitagliptin,
  'januvia': _kSitagliptin,
  'empagliflozin': _kEmpagliflozin,
  'jardiance': _kEmpagliflozin,
  'glimepiride': _kGlimepiride,
  'amaryl': _kGlimepiride,
  'gliclazide': _kGliclazide,
  'diamicron': _kGliclazide,
  'dapagliflozin': _kDapagliflozin,
  'forxiga': _kDapagliflozin,
  'vildagliptin': _kVildagliptin,
  'galvus': _kVildagliptin,
  'pioglitazone': _kPioglitazone,

  // Blood Pressure & Heart
  'amlodipine': _kAmlodipine,
  'amlodipine besylate': _kAmlodipine,
  'sofvasc': _kAmlodipine,
  'norvasc': _kAmlodipine,
  'losartan': _kLosartan,
  'losartan potassium': _kLosartan,
  'cozaar': _kLosartan,
  'telmisartan': _kTelmisartan,
  'micardis': _kTelmisartan,
  'valsartan': _kValsartan,
  'diovan': _kValsartan,
  'lisinopril': _kLisinopril,
  'zestril': _kLisinopril,
  'ramipril': _kRamipril,
  'tritace': _kRamipril,
  'enalapril': _kEnalapril,
  'bisoprolol': _kBisoprolol,
  'concor': _kBisoprolol,
  'atenolol': _kAtenolol,
  'tenormin': _kAtenolol,
  'metoprolol': _kMetoprolol,
  'betaloc': _kMetoprolol,
  'carvedilol': _kCarvedilol,
  'coreg': _kCarvedilol,
  'nebivolol': _kNebivolol,
  'hydrochlorothiazide': _kHctz,
  'hctz': _kHctz,
  'furosemide': _kFurosemide,
  'lasix': _kFurosemide,
  'spironolactone': _kSpironolactone,
  'aldactone': _kSpironolactone,
  'atorvastatin': _kAtorvastatin,
  'lipitor': _kAtorvastatin,
  'rosuvastatin': _kRosuvastatin,
  'crestor': _kRosuvastatin,
  'simvastatin': _kSimvastatin,
  'zocor': _kSimvastatin,
  'aspirin': _kAspirin,
  'loprin': _kAspirin,
  'disprin': _kAspirin,
  'clopidogrel': _kClopidogrel,
  'plavix': _kClopidogrel,
  'lowplat': _kClopidogrel,
  'nitroglycerin': _kNitroglycerin,
  'angised': _kNitroglycerin,

  // Stomach & Acidity
  'omeprazole': _kOmeprazole,
  'risek': _kOmeprazole,
  'losec': _kOmeprazole,
  'esomeprazole': _kEsomeprazole,
  'nexum': _kEsomeprazole,
  'nexium': _kEsomeprazole,
  'pantoprazole': _kPantoprazole,
  'controloc': _kPantoprazole,
  'rabeprazole': _kRabeprazole,
  'famotidine': _kFamotidine,
  'pepcid': _kFamotidine,
  'domperidone': _kDomperidone,
  'motilium': _kDomperidone,
  'ondansetron': _kOndansetron,
  'zofran': _kOndansetron,
  'sucralfate': _kSucralfate,

  // Pain, Fever & Allergy
  'paracetamol': _kParacetamol,
  'acetaminophen': _kParacetamol,
  'panadol': _kParacetamol,
  'calpol': _kParacetamol,
  'tylenol': _kParacetamol,
  'ibuprofen': _kIbuprofen,
  'brufen': _kIbuprofen,
  'advil': _kIbuprofen,
  'diclofenac': _kDiclofenac,
  'voltaren': _kDiclofenac,
  'caflam': _kDiclofenac,
  'mefenamic acid': _kMefenamicAcid,
  'ponstan': _kMefenamicAcid,
  'naproxen': _kNaproxen,
  'synflex': _kNaproxen,
  'celecoxib': _kCelecoxib,
  'celebrex': _kCelecoxib,
  'cetirizine': _kCetirizine,
  'rigix': _kCetirizine,
  'zyrtec': _kCetirizine,
  'loratadine': _kLoratadine,
  'claritin': _kLoratadine,
  'fexofenadine': _kFexofenadine,
  'telfast': _kFexofenadine,
  'allegra': _kFexofenadine,
  'montelukast': _kMontelukast,
  'singulair': _kMontelukast,
  'myteka': _kMontelukast,
  'levocetirizine': _kLevocetirizine,
  'xyzal': _kLevocetirizine,

  // Antibiotics, Thyroid, Respiratory, Neuro & Supplements
  'azithromycin': _kAzithromycin,
  'zithromax': _kAzithromycin,
  'azomax': _kAzithromycin,
  'amoxicillin': _kAmoxicillin,
  'co-amoxiclav': _kAmoxicillin,
  'augmentin': _kAmoxicillin,
  'amoxil': _kAmoxicillin,
  'ciprofloxacin': _kCiprofloxacin,
  'ciproxin': _kCiprofloxacin,
  'cipro': _kCiprofloxacin,
  'cefixime': _kCefixime,
  'cefspan': _kCefixime,
  'cefim': _kCefixime,
  'levofloxacin': _kLevofloxacin,
  'doxycycline': _kDoxycycline,
  'metronidazole': _kMetronidazole,
  'flagyl': _kMetronidazole,
  'levothyroxine': _kLevothyroxine,
  'thyrax': _kLevothyroxine,
  'thyronorm': _kLevothyroxine,
  'eltroxin': _kLevothyroxine,
  'vitamin d3': _kVitaminD3,
  'cholecalciferol': _kVitaminD3,
  'sunnyd': _kVitaminD3,
  'sunny d': _kVitaminD3,
  'mecobalamin': _kMecobalamin,
  'methylcobalamin': _kMecobalamin,
  'vitamin b12': _kMecobalamin,
  'methycobal': _kMecobalamin,
  'folic acid': _kFolicAcid,
  'folate': _kFolicAcid,
  'calcium + vitamin d': _kCalciumVitaminD,
  'calcium vitamin d': _kCalciumVitaminD,
  'calcium': _kCalciumVitaminD,
  'caltrate': _kCalciumVitaminD,
  'cac 1000': _kCalciumVitaminD,
  'iron': _kIronSupplement,
  'ferrous sulfate': _kIronSupplement,
  'salbutamol': _kSalbutamol,
  'ventolin': _kSalbutamol,
  'tamsulosin': _kTamsulosin,
  'flomax': _kTamsulosin,
  'allopurinol': _kAllopurinol,
  'zyloric': _kAllopurinol,
  'gabapentin': _kGabapentin,
  'neurontin': _kGabapentin,
  'pregabalin': _kPregabalin,
  'lyrica': _kPregabalin,
  'prednisolone': _kPrednisolone,
  'betahistine': _kBetahistine,
  'serc': _kBetahistine,
};

/// Offline-first OpenFDA drug label & NDC lookup service backed by SQLite v2.
class MedicineInfoService {
  MedicineInfoService(
    this._db, {
    MedicineHttpGet? httpGet,
    this.networkTimeout = const Duration(seconds: 4),
  }) : _httpGet = httpGet ?? _defaultHttpGet;

  final AppDatabase _db;
  final MedicineHttpGet _httpGet;
  final Duration networkTimeout;

  static const String _labelBaseUrl = 'https://api.fda.gov/drug/label.json';
  static const String _ndcBaseUrl = 'https://api.fda.gov/drug/ndc.json';

  /// Looks up medicine info by brand or generic [name]:
  /// 1) SQLite `MedicineCache` -> 2) Bundled `kBundledCommonMedicines` -> 3) OpenFDA.
  Future<MedicineInfoResult?> fetchByName(String name) async {
    final String rawClean = name.trim();
    if (rawClean.isEmpty) return null;

    final String normalizedKey = _normalizeNameKey(rawClean);
    final MedicineCacheData? cached = await _readCache('name:$normalizedKey');
    if (cached != null) {
      return _fromCacheRow(cached, fallbackName: rawClean);
    }

    final BundledMedicineEntry? bundled = lookupBundledMedicine(rawClean);
    if (bundled != null) {
      return bundled.toResult();
    }

    final List<String> searchTerms = _buildNameSearchTerms(rawClean);
    for (final String term in searchTerms) {
      final String encoded = Uri.encodeQueryComponent(
        'openfda.brand_name:"$term"+openfda.generic_name:"$term"',
      );
      final Uri uri = Uri.parse('$_labelBaseUrl?search=$encoded&limit=1');
      final Map<String, dynamic>? json = await _fetchJson(uri);
      final MedicineInfoResult? parsed = _parseLabelResponse(
        json,
        fallbackName: rawClean,
      );
      if (parsed != null) {
        await _writeCache('name:$normalizedKey', parsed);
        return parsed;
      }
    }

    return null;
  }

  /// Resolves [rawQuery] against [kBundledCommonMedicines] completely offline.
  static BundledMedicineEntry? lookupBundledMedicine(String rawQuery) {
    final String lowered = _normalizeNameKey(rawQuery);
    if (lowered.isEmpty) return null;

    final BundledMedicineEntry? exact = kBundledCommonMedicines[lowered];
    if (exact != null) return exact;

    final String stripped = _stripStrengthAndFormTokens(lowered);
    if (stripped.isNotEmpty) {
      final BundledMedicineEntry? byStripped = kBundledCommonMedicines[stripped];
      if (byStripped != null) return byStripped;

      final List<String> tokens = stripped.split(' ');
      if (tokens.length > 1) {
        for (int len = tokens.length - 1; len >= 1; len--) {
          final String prefix = tokens.sublist(0, len).join(' ');
          final BundledMedicineEntry? byPrefix = kBundledCommonMedicines[prefix];
          if (byPrefix != null) return byPrefix;
        }
      }
    }

    return null;
  }

  /// Looks up medicine info by UPC/EAN/NDC [rawBarcode], checking cache first.
  Future<MedicineInfoResult?> fetchByBarcode(String rawBarcode) async {
    final String trimmed = rawBarcode.trim();
    if (trimmed.isEmpty) return null;

    final String cacheKey = _barcodeCacheKey(trimmed);
    final MedicineCacheData? cached = await _readCache(cacheKey);
    if (cached != null) {
      return _fromCacheRow(cached, fallbackName: trimmed);
    }

    final List<String> candidates = formatNdcCandidates(trimmed);
    for (final String ndc in candidates) {
      final String ndcQuery = Uri.encodeQueryComponent(
        'package_ndc:"$ndc"+product_ndc:"$ndc"',
      );
      final Uri ndcUri = Uri.parse('$_ndcBaseUrl?search=$ndcQuery&limit=1');
      final Map<String, dynamic>? ndcJson = await _fetchJson(ndcUri);
      final MedicineInfoResult? ndcInfo = _parseNdcResponse(ndcJson);
      if (ndcInfo != null) {
        final MedicineInfoResult enriched = await _enrichWithLabel(ndcInfo);
        await _writeCache(cacheKey, enriched);
        return enriched;
      }

      final String labelQuery = Uri.encodeQueryComponent(
        'openfda.package_ndc:"$ndc"+openfda.product_ndc:"$ndc"',
      );
      final Uri labelUri =
          Uri.parse('$_labelBaseUrl?search=$labelQuery&limit=1');
      final Map<String, dynamic>? labelJson = await _fetchJson(labelUri);
      final MedicineInfoResult? labelInfo = _parseLabelResponse(
        labelJson,
        fallbackName: trimmed,
        infoSource: 'OpenFDA NDC Label',
      );
      if (labelInfo != null) {
        await _writeCache(cacheKey, labelInfo);
        return labelInfo;
      }
    }

    return null;
  }

  /// Links a locally scanned [rawBarcode] to [tabletName] & guidance offline.
  Future<void> cacheCustomBarcode({
    required String rawBarcode,
    required String tabletName,
    String? dosageNote,
    String? purposeSummary,
    String? usageInstructions,
  }) async {
    final String cleanBarcode = rawBarcode.trim();
    final String cleanName = tabletName.trim();
    if (cleanBarcode.isEmpty || cleanName.isEmpty) return;

    final String cacheKey = _barcodeCacheKey(cleanBarcode);
    await _db.into(_db.medicineCache).insertOnConflictUpdate(
          MedicineCacheCompanion.insert(
            cacheKey: cacheKey,
            genericName: const Value(''),
            brandName: Value(cleanName),
            purposeSummary: Value((purposeSummary ?? '').trim()),
            usageInstructions: Value((usageInstructions ?? '').trim()),
            infoSource: const Value('Saved Barcode'),
            cachedAt: DateTime.now(),
          ),
        );
  }

  static String _barcodeCacheKey(String rawBarcode) {
    final String trimmed = rawBarcode.trim();
    final String digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    final String cacheId =
        digitsOnly.isNotEmpty ? digitsOnly : trimmed.toLowerCase();
    return 'barcode:$cacheId';
  }

  /// Parses a prescription/strip QR JSON payload when present, else returns null.
  static MedicineInfoResult? tryParseQrJson(String rawText) {
    final String trimmed = rawText.trim();
    if (!trimmed.startsWith('{') || !trimmed.endsWith('}')) {
      return null;
    }
    try {
      final dynamic decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, dynamic>) return null;

      final String? name = _firstString(
        decoded,
        const ['name', 'tabletName', 'tablet', 'medicine', 'drug'],
      );
      if (name == null || name.isEmpty) return null;

      final String? dosage = _firstString(
        decoded,
        const ['dosage', 'dosageNote', 'dose', 'note'],
      );
      final String purpose = _firstString(
            decoded,
            const ['purpose', 'purposeSummary', 'reason', 'indication'],
          ) ??
          '';
      final String usage = _firstString(
            decoded,
            const ['usage', 'usageInstructions', 'instructions', 'directions'],
          ) ??
          '';

      int? qty;
      final dynamic rawQty =
          decoded['qty'] ?? decoded['quantity'] ?? decoded['pendingQuantity'];
      if (rawQty is num) {
        qty = rawQty.toInt().clamp(0, 100000);
      } else if (rawQty is String) {
        qty = int.tryParse(rawQty.trim())?.clamp(0, 100000);
      }

      ({int hour, int minute})? timeSlot;
      final String? rawTime =
          _firstString(decoded, const ['time', 'schedule', 'slot']);
      if (rawTime != null) {
        timeSlot = _parseClock24h(rawTime);
      }

      return MedicineInfoResult(
        displayName: name,
        brandName: name,
        dosageNote: dosage,
        purposeSummary: purpose,
        usageInstructions: usage,
        infoSource: 'QR Prescription',
        suggestedQuantity: qty,
        suggestedTime: timeSlot,
      );
    } catch (_) {
      return null;
    }
  }

  /// Converts UPC-A / EAN-13 / 10-digit / 11-digit / hyphenated strings into
  /// OpenFDA `package_ndc` and `product_ndc` search candidates.
  static List<String> formatNdcCandidates(String rawBarcode) {
    final String trimmed = rawBarcode.trim();
    if (trimmed.isEmpty) return const <String>[];

    final Set<String> candidates = <String>{};

    // Preserve pre-hyphenated NDC (e.g. 0069-3150-83 or 0069-3150).
    if (RegExp(r'^\d{4,5}-\d{3,4}(-\d{1,2})?$').hasMatch(trimmed)) {
      candidates.add(trimmed);
      final List<String> parts = trimmed.split('-');
      if (parts.length == 3) {
        candidates.add('${parts[0]}-${parts[1]}');
      }
    }

    final String digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return candidates.toList(growable: false);
    }

    String? tenDigitNdc;
    if (digits.length == 12 && digits.startsWith('3')) {
      // UPC-A pharmaceutical barcode: '3' + 10-digit NDC + check digit.
      tenDigitNdc = digits.substring(1, 11);
    } else if (digits.length == 13 && digits.startsWith('03')) {
      // EAN-13 pharmaceutical barcode: '03' + 10-digit NDC + check digit.
      tenDigitNdc = digits.substring(2, 12);
    } else if (digits.length == 10) {
      tenDigitNdc = digits;
    } else if (digits.length == 11) {
      // 11-digit HIPAA 5-4-2 NDC -> derive 4-4-2, 5-3-2, 5-4-1 10-digit forms.
      if (digits[0] == '0') {
        _add10DigitSplits(digits.substring(1), candidates);
      }
      if (digits[5] == '0') {
        _add10DigitSplits(
          digits.substring(0, 5) + digits.substring(6),
          candidates,
        );
      }
      if (digits[9] == '0') {
        _add10DigitSplits(
          digits.substring(0, 9) + digits.substring(10),
          candidates,
        );
      }
      candidates.add(
        '${digits.substring(0, 5)}-${digits.substring(5, 9)}-${digits.substring(9, 11)}',
      );
      candidates.add('${digits.substring(0, 5)}-${digits.substring(5, 9)}');
    }

    if (tenDigitNdc != null) {
      _add10DigitSplits(tenDigitNdc, candidates);
    }

    return candidates.toList(growable: false);
  }

  static void _add10DigitSplits(String ten, Set<String> out) {
    if (ten.length != 10) return;
    // 4-4-2 format
    final String p44 = '${ten.substring(0, 4)}-${ten.substring(4, 8)}';
    out.add('$p44-${ten.substring(8, 10)}');
    out.add(p44);
    // 5-3-2 format
    final String p53 = '${ten.substring(0, 5)}-${ten.substring(5, 8)}';
    out.add('$p53-${ten.substring(8, 10)}');
    out.add(p53);
    // 5-4-1 format
    final String p54 = '${ten.substring(0, 5)}-${ten.substring(5, 9)}';
    out.add('$p54-${ten.substring(9, 10)}');
    out.add(p54);
  }

  Future<MedicineInfoResult> _enrichWithLabel(MedicineInfoResult ndc) async {
    final String? lookupName = ndc.genericName ?? ndc.brandName;
    if (lookupName == null || lookupName.isEmpty) {
      return ndc;
    }

    final String encoded = Uri.encodeQueryComponent(
      'openfda.brand_name:"$lookupName"+openfda.generic_name:"$lookupName"',
    );
    final Uri uri = Uri.parse('$_labelBaseUrl?search=$encoded&limit=1');
    final Map<String, dynamic>? labelJson = await _fetchJson(uri);
    final MedicineInfoResult? label = _parseLabelResponse(
      labelJson,
      fallbackName: ndc.displayName,
    );
    if (label == null) {
      return ndc;
    }

    return MedicineInfoResult(
      displayName: ndc.displayName,
      genericName: ndc.genericName ?? label.genericName,
      brandName: ndc.brandName ?? label.brandName,
      dosageNote: ndc.dosageNote ?? label.dosageNote,
      purposeSummary: label.purposeSummary.isNotEmpty
          ? label.purposeSummary
          : ndc.purposeSummary,
      usageInstructions: label.usageInstructions.isNotEmpty
          ? label.usageInstructions
          : ndc.usageInstructions,
      infoSource: 'OpenFDA NDC + Label',
    );
  }

  Future<MedicineCacheData?> _readCache(String key) {
    return (_db.select(_db.medicineCache)
          ..where((c) => c.cacheKey.equals(key)))
        .getSingleOrNull();
  }

  Future<void> _writeCache(String key, MedicineInfoResult info) async {
    await _db.into(_db.medicineCache).insertOnConflictUpdate(
          MedicineCacheCompanion.insert(
            cacheKey: key,
            genericName: Value(info.genericName ?? ''),
            brandName: Value(info.brandName ?? info.displayName),
            purposeSummary: Value(info.purposeSummary),
            usageInstructions: Value(info.usageInstructions),
            infoSource: Value(info.infoSource),
            cachedAt: DateTime.now(),
          ),
        );
  }

  static MedicineInfoResult _fromCacheRow(
    MedicineCacheData row, {
    required String fallbackName,
  }) {
    final String display = row.brandName.trim().isNotEmpty
        ? row.brandName.trim()
        : (row.genericName.trim().isNotEmpty
            ? row.genericName.trim()
            : fallbackName);
    return MedicineInfoResult(
      displayName: display,
      genericName: row.genericName.trim().isEmpty ? null : row.genericName,
      brandName: row.brandName.trim().isEmpty ? null : row.brandName,
      purposeSummary: row.purposeSummary,
      usageInstructions: row.usageInstructions,
      infoSource: row.infoSource,
      fromCache: true,
    );
  }

  Future<Map<String, dynamic>?> _fetchJson(Uri uri) async {
    try {
      final ({int statusCode, String body})? response = await _httpGet(
        uri,
        networkTimeout,
      ).timeout(networkTimeout);
      if (response == null || response.statusCode != 200) {
        return null;
      }
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } on TimeoutException catch (e, st) {
      AppLogger.recordError(e, st, context: 'MedicineInfoService.timeout');
      return null;
    } on SocketException catch (e, st) {
      AppLogger.recordError(e, st, context: 'MedicineInfoService.offline');
      return null;
    } catch (e, st) {
      AppLogger.recordError(e, st, context: 'MedicineInfoService.fetch');
      return null;
    }
  }

  static Future<({int statusCode, String body})?> _defaultHttpGet(
    Uri uri,
    Duration timeout,
  ) async {
    final HttpClient client = HttpClient()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request =
          await client.getUrl(uri).timeout(timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final HttpClientResponse response =
          await request.close().timeout(timeout);
      final String body =
          await response.transform(utf8.decoder).join().timeout(timeout);
      return (statusCode: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }

  static MedicineInfoResult? _parseLabelResponse(
    Map<String, dynamic>? json, {
    required String fallbackName,
    String infoSource = 'OpenFDA Drug Label',
  }) {
    final List<dynamic>? results = json?['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return null;
    final dynamic first = results.first;
    if (first is! Map<String, dynamic>) return null;

    final Map<String, dynamic>? openfda =
        first['openfda'] as Map<String, dynamic>?;
    final String? brand = _firstArrayString(openfda?['brand_name']);
    final String? generic = _firstArrayString(openfda?['generic_name']);

    final String purposeRaw = _firstArrayString(first['purpose']) ??
        _firstArrayString(first['indications_and_usage']) ??
        '';
    final String usageRaw =
        _firstArrayString(first['dosage_and_administration']) ??
            _firstArrayString(first['directions']) ??
            _firstArrayString(first['when_using']) ??
            '';

    final String purpose = _summarizeClinicalText(purposeRaw, maxLength: 320);
    final String usage = _summarizeClinicalText(usageRaw, maxLength: 360);
    final String display = brand ?? generic ?? fallbackName;

    return MedicineInfoResult(
      displayName: _toTitleCase(display),
      genericName: generic != null ? _toTitleCase(generic) : null,
      brandName: brand != null ? _toTitleCase(brand) : null,
      purposeSummary: purpose,
      usageInstructions: usage,
      infoSource: infoSource,
    );
  }

  static MedicineInfoResult? _parseNdcResponse(Map<String, dynamic>? json) {
    final List<dynamic>? results = json?['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return null;
    final dynamic first = results.first;
    if (first is! Map<String, dynamic>) return null;

    final String? brand = (first['brand_name'] as String?)?.trim();
    final String? generic = (first['generic_name'] as String?)?.trim();
    final String? dosageForm = (first['dosage_form'] as String?)?.trim();
    final List<dynamic>? routes = first['route'] as List<dynamic>?;
    final List<dynamic>? pharmClasses = first['pharm_class'] as List<dynamic>?;

    final String display = (brand != null && brand.isNotEmpty)
        ? brand
        : ((generic != null && generic.isNotEmpty) ? generic : '');
    if (display.isEmpty) return null;

    final String purpose = pharmClasses != null && pharmClasses.isNotEmpty
        ? pharmClasses.take(2).join(', ')
        : '';
    final String usageParts = [
      if (dosageForm != null && dosageForm.isNotEmpty) dosageForm,
      if (routes != null && routes.isNotEmpty) routes.first.toString(),
    ].join(' • ');

    return MedicineInfoResult(
      displayName: _toTitleCase(display),
      genericName: generic != null ? _toTitleCase(generic) : null,
      brandName: brand != null ? _toTitleCase(brand) : null,
      purposeSummary: purpose,
      usageInstructions: usageParts,
      infoSource: 'OpenFDA NDC Directory',
    );
  }

  static String _normalizeNameKey(String name) {
    return name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String _stripStrengthAndFormTokens(String normalizedLower) {
    return normalizedLower
        .replaceAll(
          RegExp(
            r'\b\d+(\.\d+)?\s*(mg|mcg|ug|g|ml|iu|%|cc)\b',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(
          RegExp(
            r'\b(tab|tabs|tablet|tablets|cap|caps|capsule|capsules|sr|xr|er|cr|mr|ds|forte|plus|extra|oral|syrup|drops)\b',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'[,/]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static List<String> _buildNameSearchTerms(String raw) {
    final String clean = raw.trim().replaceAll('"', '');
    final String stripped = _stripStrengthAndFormTokens(clean);

    return <String>{
      if (clean.isNotEmpty) clean,
      if (stripped.isNotEmpty) stripped,
    }.toList(growable: false);
  }

  static String? _firstArrayString(dynamic value) {
    if (value is List && value.isNotEmpty) {
      final String text = value.first.toString().trim();
      return text.isEmpty ? null : text;
    }
    return null;
  }

  static String? _firstString(Map<String, dynamic> map, List<String> keys) {
    for (final String key in keys) {
      final dynamic value = map[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  static ({int hour, int minute})? _parseClock24h(String raw) {
    final RegExpMatch? match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(
      raw.trim(),
    );
    if (match == null) return null;
    final int? hour = int.tryParse(match.group(1)!);
    final int? minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return (hour: hour, minute: minute);
  }

  static String _summarizeClinicalText(String raw, {required int maxLength}) {
    String cleaned = raw
        .replaceAll(
          RegExp(
            r'^\s*\d+(\.\d+)?\s*(INDICATIONS AND USAGE|DOSAGE AND ADMINISTRATION|PURPOSE|DIRECTIONS)\s*',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.length <= maxLength) {
      return cleaned;
    }
    final String slice = cleaned.substring(0, maxLength);
    final int lastPeriod = slice.lastIndexOf('.');
    if (lastPeriod > maxLength ~/ 2) {
      return slice.substring(0, lastPeriod + 1).trim();
    }
    final int lastSpace = slice.lastIndexOf(' ');
    if (lastSpace > 0) {
      return '${slice.substring(0, lastSpace).trim()}...';
    }
    return '$slice...';
  }

  static String _toTitleCase(String input) {
    final List<String> words = input.trim().split(RegExp(r'\s+'));
    return words
        .map((w) {
          if (w.isEmpty) return w;
          if (w.length <= 2) return w.toUpperCase();
          return '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}';
        })
        .join(' ');
  }
}

/// Riverpod provider for the offline-first OpenFDA medicine service.
final medicineInfoServiceProvider = Provider<MedicineInfoService>((ref) {
  return MedicineInfoService(ref.watch(databaseProvider));
});
