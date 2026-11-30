/// Code-lookup reference cards. Values verified against published NEC 2023
/// tables on 2026-11-28; the 2026 edition text is not verified (free NFPA
/// viewing requires registration) (Table 310.16 ampacities cross-checked at
/// cerrowire.com/ampacity-charts; NFPA edition status at
/// nfpa.org/codes-and-standards/nfpa-70-standard-development/70).
library;

import '../exam/exam.dart';

class CodeCard {
  const CodeCard({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.ref,
    required this.rowsEn,
    required this.rowsAr,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String ref;

  /// Two-column rows rendered as label: value.
  final List<(String, String)> rowsEn;
  final List<(String, String)> rowsAr;

  String title(String code) => code == 'ar' ? titleAr : titleEn;
  List<(String, String)> rows(String code) => code == 'ar' ? rowsAr : rowsEn;
}

/// Ampacity card built from the verified table in the exam engine.
CodeCard get ampacityCard => CodeCard(
  id: 'ampacity',
  titleEn: 'Copper ampacities, Table 310.16',
  titleAr: 'سعات الموصلات النحاسية، الجدول 310.16',
  ref: 'NEC Table 310.16',
  rowsEn: [
    for (final e in ampacityCu75.entries)
      (
        '${e.key} AWG/kcmil Cu',
        '60 C: ${ampacity60[e.key] ?? '-'} A · 75 C: ${e.value} A · 90 C: ${ampacityCu90[e.key] ?? '-'} A',
      ),
  ],
  rowsAr: [
    for (final e in ampacityCu75.entries)
      (
        '${e.key} AWG نحاس',
        '60°م: ${ampacity60[e.key] ?? '-'} · 75°م: ${e.value} · 90°م: ${ampacityCu90[e.key] ?? '-'} أمبير',
      ),
  ],
);

/// 60 C column for the reference card (NM/UF work).
const ampacity60 = <String, int>{
  '14': 15,
  '12': 20,
  '10': 30,
  '8': 40,
  '6': 55,
  '4': 70,
  '3': 85,
  '2': 95,
  '1': 110,
  '1/0': 125,
  '2/0': 145,
  '3/0': 165,
  '4/0': 195,
  '250': 215,
  '300': 240,
  '350': 260,
  '400': 280,
  '500': 320,
};

const codeCards = <CodeCard>[
  CodeCard(
    id: 'ocpd',
    titleEn: 'Standard overcurrent device ratings',
    titleAr: 'تصنيفات أجهزة الحماية القياسية',
    ref: 'NEC 240.6(A)',
    rowsEn: [
      ('15-100 A', '15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100'),
      ('110-200 A', '110, 125, 150, 175, 200'),
      ('225-800 A', '225, 250, 300, 350, 400, 450, 500, 600, 700, 800'),
      (
        'Round-up rule',
        'Next size up allowed when 240.4(B) conditions are met',
      ),
    ],
    rowsAr: [
      ('15-100 أمبير', '15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100'),
      ('110-200 أمبير', '110, 125, 150, 175, 200'),
      ('225-800 أمبير', '225, 250, 300, 350, 400, 450, 500, 600, 700, 800'),
      ('قاعدة التقريب', 'يسمح بالحجم الأعلى التالي عند تحقق شروط 240.4(B)'),
    ],
  ),
  CodeCard(
    id: 'smallconductor',
    titleEn: 'Small-conductor overcurrent limits',
    titleAr: 'حدود حماية الموصلات الصغيرة',
    ref: 'NEC 240.4(D)',
    rowsEn: [
      ('14 AWG Cu', '15 A max'),
      ('12 AWG Cu', '20 A max'),
      ('10 AWG Cu', '30 A max'),
      ('Note', 'Unless a listed allowance applies (motors, HVAC, welders)'),
    ],
    rowsAr: [
      ('14 AWG نحاس', '15 أمبير كحد أقصى'),
      ('12 AWG نحاس', '20 أمبير كحد أقصى'),
      ('10 AWG نحاس', '30 أمبير كحد أقصى'),
      ('ملاحظة', 'ما لم ينطبق استثناء مدرج (محركات، تكييف، لحام)'),
    ],
  ),
  CodeCard(
    id: 'gfci',
    titleEn: 'Dwelling GFCI locations',
    titleAr: 'مواقع GFCI في المساكن',
    ref: 'NEC 210.8(A)',
    rowsEn: [
      (
        'Required',
        'Bathrooms, garages & accessory buildings, outdoors, crawl spaces, basements, kitchens, sinks within 6 ft, boathouses, laundry areas, bathtub/shower areas',
      ),
      (
        'Not required',
        'Bedrooms, living rooms, hallways (AFCI instead, 210.12)',
      ),
    ],
    rowsAr: [
      (
        'مطلوب',
        'الحمامات، الكراجات والملحقات، الخارج، الفراغات السفلية، الأقبية، المطابخ، المغاسل ضمن 6 أقدام، مرائب القوارب، مناطق الغسيل، مناطق أحواض الاستحمام',
      ),
      (
        'غير مطلوب',
        'غرف النوم والمعيشة والممرات (تحتاج AFCI بدلًا منها، 210.12)',
      ),
    ],
  ),
  CodeCard(
    id: 'egc',
    titleEn: 'Equipment grounding conductor sizes',
    titleAr: 'مقاطع موصل تأريض المعدات',
    ref: 'NEC Table 250.122',
    rowsEn: [
      ('15 A circuit', '14 AWG Cu'),
      ('20 A circuit', '12 AWG Cu'),
      ('60 A circuit', '10 AWG Cu'),
      ('100 A circuit', '8 AWG Cu'),
      ('200 A circuit', '6 AWG Cu'),
      ('400 A circuit', '3 AWG Cu'),
    ],
    rowsAr: [
      ('دائرة 15 أمبير', 'نحاس 14 AWG'),
      ('دائرة 20 أمبير', 'نحاس 12 AWG'),
      ('دائرة 60 أمبير', 'نحاس 10 AWG'),
      ('دائرة 100 أمبير', 'نحاس 8 AWG'),
      ('دائرة 200 أمبير', 'نحاس 6 AWG'),
      ('دائرة 400 أمبير', 'نحاس 3 AWG'),
    ],
  ),
  CodeCard(
    id: 'gec',
    titleEn: 'Grounding electrode conductor sizes',
    titleAr: 'مقاطع موصل قطب التأريض',
    ref: 'NEC Table 250.66',
    rowsEn: [
      ('Service 1 AWG or smaller Cu', '6 AWG Cu'),
      ('Service 2/0-3/0 AWG Cu', '4 AWG Cu'),
      ('Service over 3/0 to 350 kcmil Cu', '2 AWG Cu'),
      (
        'Rod/pipe/plate electrode only',
        'Never larger than 6 AWG Cu (250.66(A))',
      ),
    ],
    rowsAr: [
      ('خدمة 1 AWG نحاس أو أصغر', 'نحاس 6 AWG'),
      ('خدمة 2/0-3/0 نحاس', 'نحاس 4 AWG'),
      ('خدمة أكبر من 3/0 حتى 350 kcmil نحاس', 'نحاس 2 AWG'),
      ('قطب قضيب/أنبوب/لوح فقط', 'لا يتجاوز 6 AWG نحاس أبدًا (250.66(A))'),
    ],
  ),
  CodeCard(
    id: 'boxfill',
    titleEn: 'Box fill volume per conductor',
    titleAr: 'حجم تعبئة العلبة لكل موصل',
    ref: 'NEC Table 314.16(B)',
    rowsEn: [
      ('14 AWG', '2.00 cu in'),
      ('12 AWG', '2.25 cu in'),
      ('10 AWG', '2.50 cu in'),
      ('8 AWG', '3.00 cu in'),
      ('6 AWG', '5.00 cu in'),
      (
        'Counting',
        'All grounds = 1 allowance; clamps = 1; each device yoke = 2',
      ),
    ],
    rowsAr: [
      ('14 AWG', '2.00 بوصة مكعبة'),
      ('12 AWG', '2.25 بوصة مكعبة'),
      ('10 AWG', '2.50 بوصة مكعبة'),
      ('8 AWG', '3.00 بوصة مكعبة'),
      ('6 AWG', '5.00 بوصة مكعبة'),
      ('العد', 'كل الأراضي = حسم واحد؛ المشابك = 1؛ كل نير جهاز = 2'),
    ],
  ),
  CodeCard(
    id: 'burial',
    titleEn: 'Minimum burial cover depths',
    titleAr: 'أعماق التغطية الدنيا للدفن',
    ref: 'NEC Table 300.5',
    rowsEn: [
      ('Rigid metal conduit (RMC)', '6 in'),
      ('PVC / nonmetallic conduit', '18 in'),
      ('UF direct-burial cable', '24 in'),
      ('Residential 120 V, 20 A, GFCI branch circuits', '12 in'),
      ('Under streets / roads', '24 in (all methods)'),
    ],
    rowsAr: [
      ('أنبوب معدني صلب RMC', '6 بوصات'),
      ('أنبوب PVC غير معدني', '18 بوصة'),
      ('كابل UF مدفون مباشرة', '24 بوصة'),
      ('دوائر سكنية 120 فولت 20 أمبير محمية GFCI', '12 بوصة'),
      ('تحت الشوارع والطرق', '24 بوصة (كل الطرق)'),
    ],
  ),
  CodeCard(
    id: 'dwellingload',
    titleEn: 'Dwelling load calculation figures',
    titleAr: 'أرقام حساب أحمال المساكن',
    ref: 'NEC 220.12, 220.52, 220.54, 220.55',
    rowsEn: [
      ('General lighting', '3 VA per sq ft'),
      ('Small-appliance circuit', '1500 VA each (2 min)'),
      ('Laundry circuit', '1500 VA'),
      ('Electric range to 12 kW', '8 kW demand (Table 220.55 col C)'),
      ('Clothes dryer', '5000 VA or nameplate, larger'),
      ('Demand (Table 220.45)', 'First 3000 VA at 100%, rest at 35%'),
    ],
    rowsAr: [
      ('الإنارة العامة', '3 فولت أمبير للقدم المربعة'),
      ('دائرة الأجهزة الصغيرة', '1500 فولت أمبير لكل منها (اثنتان كحد أدنى)'),
      ('دائرة الغسيل', '1500 فولت أمبير'),
      ('موقد كهربائي حتى 12 كيلوواط', 'طلب 8 كيلوواط (الجدول 220.55 العمود C)'),
      ('المجفف', '5000 فولت أمبير أو الاسمية أيهما أكبر'),
      ('الطلب (الجدول 220.45)', 'أول 3000 بنسبة 100٪ والباقي 35٪'),
    ],
  ),
  CodeCard(
    id: 'clearances',
    titleEn: 'Service-drop clearances',
    titleAr: 'ارتفاعات أسلاك الخدمة الهوائية',
    ref: 'NEC 230.24(B)',
    rowsEn: [
      ('Roofs', '8 ft (exceptions apply)'),
      ('Sidewalks', '10 ft'),
      ('Residential driveways', '12 ft'),
      ('Public streets & alleys', '18 ft'),
    ],
    rowsAr: [
      ('الأسطح', '8 أقدام (تطبق استثناءات)'),
      ('الأرصفة', '10 أقدام'),
      ('ممرات السيارات السكنية', '12 قدمًا'),
      ('الشوارع والأزقة العامة', '18 قدمًا'),
    ],
  ),
  CodeCard(
    id: 'motors',
    titleEn: 'Motor sizing percentages',
    titleAr: 'نسب قياس المحركات',
    ref: 'NEC 430.22, 430.32, 430.52',
    rowsEn: [
      ('Branch conductor', '125% of table FLC'),
      ('Overload, SF 1.15+', '125% of nameplate'),
      ('Overload, other', '115% of nameplate'),
      ('Inverse-time breaker', 'Up to 250% of FLC (Table 430.52)'),
      ('Time-delay fuse', 'Up to 175% of FLC'),
      ('Feeder, largest motor', 'All FLCs + 25% of largest'),
    ],
    rowsAr: [
      ('موصل الدائرة', '125٪ من تيار الحمل الجدولي'),
      ('حمل زائد، معامل خدمة 1.15+', '125٪ من الاسمية'),
      ('حمل زائد، غير ذلك', '115٪ من الاسمية'),
      ('قاطع زمن عكسي', 'حتى 250٪ من FLC (الجدول 430.52)'),
      ('مصهر مؤجل', 'حتى 175٪ من FLC'),
      ('مغذٍ، أكبر محرك', 'كل التيارات + 25٪ من الأكبر'),
    ],
  ),
];
