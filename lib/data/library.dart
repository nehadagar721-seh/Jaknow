import 'content/bkj_culture.dart';
import 'content/bkj_defence_security.dart';
import 'content/bkj_democracy.dart';
import 'content/bkj_economy_agriculture.dart';
import 'content/bkj_environment.dart';
import 'content/bkj_great_indians.dart';
import 'content/bkj_india_world.dart';
import 'content/bkj_languages_literature.dart';
import 'content/bkj_knowledge_science.dart';
import 'content/bkj_sports_india.dart';
import 'content/bkj_states_symbols.dart';
import 'content/class5_environment.dart';
import 'content/class6_civics.dart';
import 'content/class6_geography.dart';
import 'content/class7_civics.dart';
import 'content/class7_geography.dart';
import 'content/class7_history.dart';
import 'content/class8_civics.dart';
import 'content/class8_geography.dart';
import 'content/class8_history.dart';
import 'content/class10_civics.dart';
import 'content/class10_economics.dart';
import 'content/class10_geography.dart';
import 'content/class10_history.dart';
import 'content/class11_constitution.dart';
import 'content/class11_economic_development.dart';
import 'content/class11_india_geography.dart';
import 'content/class11_physical_geography.dart';
import 'content/class11_political_theory.dart';
import 'content/class12_history.dart';
import 'content/class12_world_politics.dart';
import 'content/class12_politics_india.dart';
import 'content/class12_human_geography.dart';
import 'content/class12_india_people_economy.dart';
import 'content/class12_macroeconomics.dart';
import 'content/class11_history.dart';
import 'content/class9_social_science.dart';
import 'content/gk_indian_economy.dart';
import 'content/gk_indian_geography.dart';
import 'content/gk_medieval_india.dart';
import 'content/gk_modern_india.dart';
import 'content/gk_polity.dart';
import 'content/gk_world_geography.dart';
import 'content/gk_world_sports.dart';
import 'lessons.dart';

/// Where a course appears in the Library.
enum CourseSection {
  /// Part of a school class's syllabus ("For Class 8").
  forClass,

  /// Extra topics anyone can browse ("Explore more"): GK, culture, …
  explore,
}

/// A group of lessons on one subject, e.g. "Class 6 · History · Ancient
/// India", or "General Knowledge · Indian Polity".
class Course {
  const Course({
    required this.id,
    required this.title,
    required this.subject,
    required this.section,
    required this.lessons,
    this.studentClass = '',
    this.collection = '',
    this.description = '',
  });

  /// Fixed ID, e.g. 'class6-history-ancient-india'. Must match Supabase.
  final String id;
  final String title;

  /// History, Geography, Politics, Science, Economy, Sports, …
  final String subject;
  final CourseSection section;

  /// For class courses: 'Class 5' … 'Class 12'.
  final String studentClass;

  /// For explore courses: e.g. 'General Knowledge', 'Bharat Ko Jano'.
  final String collection;
  final String description;
  final List<Lesson> lessons;
}

/// Learners who are not in a school class get a hand-picked set of the
/// existing courses as their "For you" courses (the user's choice):
/// exam aspirants → GK + Constitution/Defence/Science/World, college →
/// Class 12 politics/economy + GK, not a student → Bharat Ko Jano + GK.
const Map<String, List<String>> learnerCourseIds = {
  'Preparing for exams': [
    'gk-polity',
    'gk-indian-economy',
    'gk-modern-india',
    'gk-indian-geography',
    'gk-medieval-india',
    'gk-world-geography',
    'bkj-democracy',
    'bkj-knowledge-science',
    'bkj-india-world',
    'bkj-environment',
    'bkj-defence-security',
    'gk-world-sports',
  ],
  'College': [
    'class12-politics-india',
    'class12-world-politics',
    'class12-macroeconomics',
    'class12-india-people-economy',
    'gk-polity',
    'gk-indian-economy',
    'gk-modern-india',
    'gk-world-geography',
  ],
  'Not a student': [
    'bkj-great-indians',
    'bkj-culture-heritage',
    'bkj-states-symbols',
    'bkj-india-world',
    'bkj-sports-india',
    'bkj-environment',
    'gk-modern-india',
    'gk-world-geography',
  ],
};

/// The "For you" courses of a learner: their class's courses (Class 5–12),
/// or the hand-picked set for College / Preparing for exams / Not a student.
List<Course> coursesForLearner(List<Course> courses, String studentClass) {
  if (studentClass.isEmpty) return const [];
  final ids = learnerCourseIds[studentClass];
  if (ids == null) {
    return [
      for (final c in courses)
        if (c.studentClass == studentClass) c,
    ];
  }
  final byId = {for (final c in courses) c.id: c};
  return [
    for (final id in ids)
      if (byId[id] != null) byId[id]!,
  ];
}

/// Names of the "Explore more" collections.
const String generalKnowledge = 'General Knowledge';
const String bharatKoJano = 'Bharat Ko Jano';

/// Every course built into the app. The same lessons are also stored in
/// Supabase (made from this list by `dart run tool/content_to_sql.dart`),
/// so new content can reach users without a new app version.
const List<Course> builtInCourses = [
  // ---------- For Class N ----------
  Course(
    id: 'class5-evs',
    title: 'Our Environment',
    subject: 'Science',
    section: CourseSection.forClass,
    studentClass: 'Class 5',
    description:
        'Our body, plants and animals, water, fuels, maps and our country.',
    lessons: class5EnvironmentLessons,
  ),
  Course(
    id: 'class6-history-ancient-india',
    title: 'Ancient India',
    subject: 'History',
    section: CourseSection.forClass,
    studentClass: 'Class 6',
    description: 'From the Stone Age to the Gupta Empire.',
    lessons: ancientIndiaLessons,
  ),
  Course(
    id: 'class6-geography',
    title: 'The Earth and Us',
    subject: 'Geography',
    section: CourseSection.forClass,
    studentClass: 'Class 6',
    description: 'The Earth in space, globes, maps and landforms.',
    lessons: class6GeographyLessons,
  ),
  Course(
    id: 'class6-civics',
    title: 'Living Together',
    subject: 'Politics',
    section: CourseSection.forClass,
    studentClass: 'Class 6',
    description: 'Diversity, equality, government and earning a living.',
    lessons: class6CivicsLessons,
  ),
  Course(
    id: 'class7-history',
    title: 'Kings and Kingdoms',
    subject: 'History',
    section: CourseSection.forClass,
    studentClass: 'Class 7',
    description: 'New kingdoms, the Delhi Sultans, the Mughals and after.',
    lessons: class7HistoryLessons,
  ),
  Course(
    id: 'class7-geography',
    title: 'Our Environment',
    subject: 'Geography',
    section: CourseSection.forClass,
    studentClass: 'Class 7',
    description: 'The Earth inside and out, air, water and vegetation.',
    lessons: class7GeographyLessons,
  ),
  Course(
    id: 'class7-civics',
    title: 'Democracy and Us',
    subject: 'Politics',
    section: CourseSection.forClass,
    studentClass: 'Class 7',
    description: 'Equality, health, state government, media and markets.',
    lessons: class7CivicsLessons,
  ),
  Course(
    id: 'class8-history',
    title: 'From Trade to Freedom',
    subject: 'History',
    section: CourseSection.forClass,
    studentClass: 'Class 8',
    description: 'Company rule, revolts, reforms and the road to 1947.',
    lessons: class8HistoryLessons,
  ),
  Course(
    id: 'class8-geography',
    title: 'Resources and Development',
    subject: 'Geography',
    section: CourseSection.forClass,
    studentClass: 'Class 8',
    description: 'Land, water, forests, minerals, farming and industries.',
    lessons: class8GeographyLessons,
  ),
  Course(
    id: 'class8-civics',
    title: 'The Constitution and Us',
    subject: 'Politics',
    section: CourseSection.forClass,
    studentClass: 'Class 8',
    description: 'The Constitution, Parliament, courts and social justice.',
    lessons: class8CivicsLessons,
  ),
  // Class 9 follows the new 2026-27 book (Understanding Society, Part 1),
  // split by subject.
  Course(
    id: 'class9-history',
    title: 'Early India and the World',
    subject: 'History',
    section: CourseSection.forClass,
    studentClass: 'Class 9',
    description: 'Social science, early humans, civilisations and states.',
    lessons: class9HistoryLessons,
  ),
  Course(
    id: 'class9-geography',
    title: 'Earth and Climate',
    subject: 'Geography',
    section: CourseSection.forClass,
    studentClass: 'Class 9',
    description: 'How the Earth’s surface is shaped, the air and climate.',
    lessons: class9GeographyLessons,
  ),
  Course(
    id: 'class9-civics',
    title: 'Democracy and Elections',
    subject: 'Politics',
    section: CourseSection.forClass,
    studentClass: 'Class 9',
    description: 'What democracy means and how India votes.',
    lessons: class9CivicsLessons,
  ),
  Course(
    id: 'class9-economics',
    title: 'Economics: First Steps',
    subject: 'Economy',
    section: CourseSection.forClass,
    studentClass: 'Class 9',
    description: 'Scarcity, choices, production, demand and prices.',
    lessons: class9EconomicsLessons,
  ),
  // Class 10: current (rationalised) syllabus, one course per subject.
  Course(
    id: 'class10-history',
    title: 'Making the Modern World',
    subject: 'History',
    section: CourseSection.forClass,
    studentClass: 'Class 10',
    description:
        'Nationalism in Europe and India, the world economy, industry and '
        'print.',
    lessons: class10HistoryLessons,
  ),
  Course(
    id: 'class10-civics',
    title: 'How Democracy Works',
    subject: 'Politics',
    section: CourseSection.forClass,
    studentClass: 'Class 10',
    description: 'Power sharing, federalism, diversity, parties and outcomes.',
    lessons: class10CivicsLessons,
  ),
  Course(
    id: 'class10-geography',
    title: 'India’s Resources',
    subject: 'Geography',
    section: CourseSection.forClass,
    studentClass: 'Class 10',
    description:
        'Land, forests, water, farming, minerals, industry and transport.',
    lessons: class10GeographyLessons,
  ),
  Course(
    id: 'class10-economics',
    title: 'Understanding Development',
    subject: 'Economy',
    section: CourseSection.forClass,
    studentClass: 'Class 10',
    description:
        'Development, sectors, money and credit, globalisation, consumers.',
    lessons: class10EconomicsLessons,
  ),

  // Class 11: current syllabus (still in use for 2026-27), one course per
  // subject.
  Course(
    id: 'class11-history',
    title: 'World History',
    subject: 'History',
    section: CourseSection.forClass,
    studentClass: 'Class 11',
    description:
        'Mesopotamia, Rome, the Mongols, medieval Europe, the Renaissance, '
        'indigenous peoples, and modern Japan and China.',
    lessons: class11HistoryLessons,
  ),
  Course(
    id: 'class11-constitution',
    title: 'Constitution at Work',
    subject: 'Politics',
    section: CourseSection.forClass,
    studentClass: 'Class 11',
    description:
        'Why we have a constitution, rights, elections, the three organs, '
        'federalism, local government and how the Constitution grows.',
    lessons: class11ConstitutionLessons,
  ),
  Course(
    id: 'class11-political-theory',
    title: 'Political Theory',
    subject: 'Politics',
    section: CourseSection.forClass,
    studentClass: 'Class 11',
    description:
        'Big ideas of politics: freedom, equality, social justice, rights, '
        'citizenship, nationalism and secularism.',
    lessons: class11PoliticalTheoryLessons,
  ),
  Course(
    id: 'class11-physical-geography',
    title: 'Physical Geography',
    subject: 'Geography',
    section: CourseSection.forClass,
    studentClass: 'Class 11',
    description:
        'The Earth’s origin and interior, landforms, atmosphere and weather, '
        'climate change, oceans and biodiversity.',
    lessons: class11PhysicalGeographyLessons,
  ),
  Course(
    id: 'class11-india-geography',
    title: 'India: Physical Environment',
    subject: 'Geography',
    section: CourseSection.forClass,
    studentClass: 'Class 11',
    description:
        'India’s location, structure and landforms, rivers, monsoon climate, '
        'natural vegetation and natural hazards.',
    lessons: class11IndiaGeographyLessons,
  ),
  Course(
    id: 'class11-economic-development',
    title: 'Indian Economic Development',
    subject: 'Economy',
    section: CourseSection.forClass,
    studentClass: 'Class 11',
    description:
        'From the colonial economy to planning and the 1991 reforms, human '
        'capital, rural development, jobs, sustainability and neighbours.',
    lessons: class11EconomicDevelopmentLessons,
  ),

  // Class 12: current syllabus, one course per subject.
  Course(
    id: 'class12-history',
    title: 'Indian History: Sources and Stories',
    subject: 'History',
    section: CourseSection.forClass,
    studentClass: 'Class 12',
    description:
        'From the Harappans to the Constitution, through digs, inscriptions, '
        'travellers’ accounts and records.',
    lessons: class12HistoryLessons,
  ),
  Course(
    id: 'class12-world-politics',
    title: 'Contemporary World Politics',
    subject: 'Politics',
    section: CourseSection.forClass,
    studentClass: 'Class 12',
    description:
        'The end of the Cold War, new centres of power, South Asia, the UN, '
        'security, the environment and globalisation.',
    lessons: class12WorldPoliticsLessons,
  ),
  Course(
    id: 'class12-politics-india',
    title: 'Politics in India since Independence',
    subject: 'Politics',
    section: CourseSection.forClass,
    studentClass: 'Class 12',
    description:
        'Nation building, the first elections, planning, foreign policy, '
        'the Emergency, regional movements and politics today.',
    lessons: class12PoliticsIndiaLessons,
  ),
  Course(
    id: 'class12-human-geography',
    title: 'Fundamentals of Human Geography',
    subject: 'Geography',
    section: CourseSection.forClass,
    studentClass: 'Class 12',
    description:
        'People and the Earth: population, human development, farming, '
        'industry, services, transport and world trade.',
    lessons: class12HumanGeographyLessons,
  ),
  Course(
    id: 'class12-india-people-economy',
    title: 'India: People and Economy',
    subject: 'Geography',
    section: CourseSection.forClass,
    studentClass: 'Class 12',
    description:
        'India’s people and settlements, land, water, minerals and energy, '
        'planning, transport, trade and environmental issues.',
    lessons: class12IndiaPeopleEconomyLessons,
  ),
  Course(
    id: 'class12-macroeconomics',
    title: 'Introductory Macroeconomics',
    subject: 'Economy',
    section: CourseSection.forClass,
    studentClass: 'Class 12',
    description:
        'The whole economy: national income, money and banks, the RBI, '
        'income and jobs, the budget and the open economy.',
    lessons: class12MacroeconomicsLessons,
  ),

  // ---------- Explore more: General Knowledge ----------
  Course(
    id: 'gk-polity',
    title: 'Indian Polity',
    subject: 'Politics',
    section: CourseSection.explore,
    collection: generalKnowledge,
    description:
        'The Constitution, our rights and duties, and how India is governed.',
    lessons: polityLessons,
  ),
  Course(
    id: 'gk-medieval-india',
    title: 'Medieval India',
    subject: 'History',
    section: CourseSection.explore,
    collection: generalKnowledge,
    description:
        'Rajputs, Cholas, the Delhi Sultanate, the Mughals and the Marathas.',
    lessons: medievalIndiaLessons,
  ),
  Course(
    id: 'gk-modern-india',
    title: 'Modern India',
    subject: 'History',
    section: CourseSection.explore,
    collection: generalKnowledge,
    description:
        'From the first European traders to the freedom struggle and 1947.',
    lessons: modernIndiaLessons,
  ),
  Course(
    id: 'gk-indian-geography',
    title: 'Indian Geography',
    subject: 'Geography',
    section: CourseSection.explore,
    collection: generalKnowledge,
    description:
        'Mountains, rivers, climate, soils, forests and resources of India.',
    lessons: indianGeographyLessons,
  ),
  Course(
    id: 'gk-world-geography',
    title: 'World Geography',
    subject: 'Geography',
    section: CourseSection.explore,
    collection: generalKnowledge,
    description:
        'The Solar System, the restless Earth, air, oceans and the world map.',
    lessons: worldGeographyLessons,
  ),
  Course(
    id: 'gk-indian-economy',
    title: 'Indian Economy',
    subject: 'Economy',
    section: CourseSection.explore,
    collection: generalKnowledge,
    description:
        'Planning, banking, inflation, the Budget, GST and welfare schemes.',
    lessons: indianEconomyLessons,
  ),
  Course(
    id: 'gk-world-sports',
    title: 'World Sports',
    subject: 'Sports',
    section: CourseSection.explore,
    collection: generalKnowledge,
    description:
        'The Olympics, the football and cricket World Cups, tennis, chess '
        'and more: trophies, terms, grounds and world sports bodies.',
    lessons: worldSportsLessons,
  ),
  // ---------- Bharat Ko Jano ----------
  Course(
    id: 'bkj-culture-heritage',
    title: 'Culture and Heritage',
    subject: 'History',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'Dance, music, art, crafts, temples, monuments, World Heritage '
        'Sites and festivals of India.',
    lessons: bkjCultureLessons,
  ),
  Course(
    id: 'bkj-great-indians',
    title: 'Great Indians',
    subject: 'History',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'Saints, reformers, women pioneers, freedom fighters, scientists, '
        'nation-builders, writers and sports legends.',
    lessons: bkjGreatIndiansLessons,
  ),
  Course(
    id: 'bkj-states-symbols',
    title: 'Our States and Symbols',
    subject: 'Geography',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'National symbols, days and honours, the states and their '
        'capitals, languages, city nicknames and famous places.',
    lessons: bkjStatesLessons,
  ),
  Course(
    id: 'bkj-knowledge-science',
    title: 'India’s Knowledge and Science',
    subject: 'Science',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'Ancient maths and astronomy, Ayurveda, old engineering, ISRO and '
        'space missions, defence, atomic energy and Digital India.',
    lessons: bkjScienceLessons,
  ),
  Course(
    id: 'bkj-india-world',
    title: 'India and the World',
    subject: 'Politics',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'Neighbours, foreign policy, the UN and world groups, India’s '
        'gifts to the world, the diaspora, climate action and soft power.',
    lessons: bkjWorldLessons,
  ),
  Course(
    id: 'bkj-sports-india',
    title: 'Sports of India',
    subject: 'Sports',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'Traditional games, wrestling and chess, cricket, hockey, football, '
        'the Olympics and Paralympics, and India’s sports awards.',
    lessons: bkjSportsLessons,
  ),
  Course(
    id: 'bkj-economy-agriculture',
    title: 'Indian Economy and Agriculture',
    subject: 'Economy',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'Farming and crops, food security, industries and start-ups, '
        'transport, trade, money and work.',
    lessons: bkjEconomyLessons,
  ),
  Course(
    id: 'bkj-democracy',
    title: 'Constitution and Democracy in Action',
    subject: 'Politics',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'Elections, Parliament at work, key Articles and amendments, '
        'landmark cases, watchdog bodies, citizens’ laws and duties.',
    lessons: bkjDemocracyLessons,
  ),
  Course(
    id: 'bkj-environment',
    title: 'Environment and Wildlife of India',
    subject: 'Geography',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'Forests and animals, national parks, Project Tiger, wetlands, '
        'green heroes, laws, clean air and water, and clean energy.',
    lessons: bkjEnvironmentLessons,
  ),
  Course(
    id: 'bkj-languages-literature',
    title: 'Languages, Literature and Media',
    subject: 'History',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'Languages and scripts, the Vedas and epics, great books and '
        'writers, literary awards, newspapers, radio, TV and cinema.',
    lessons: bkjLiteratureLessons,
  ),
  Course(
    id: 'bkj-defence-security',
    title: 'Defence and Security of India',
    subject: 'Politics',
    section: CourseSection.explore,
    collection: bharatKoJano,
    description:
        'The Army, Navy and Air Force, wars since 1947, gallantry awards, '
        'women in uniform, police forces, disaster response and defence days.',
    lessons: bkjDefenceLessons,
  ),
];
