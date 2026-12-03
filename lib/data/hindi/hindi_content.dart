import '../../l10n/language.dart';
import '../lessons.dart';
import '../library.dart';
import 'hi_bkj_culture.dart';
import 'hi_class10_civics.dart';
import 'hi_class10_economics.dart';
import 'hi_class10_geography.dart';
import 'hi_class10_history.dart';
import 'hi_class11_constitution.dart';
import 'hi_class11_economic_development.dart';
import 'hi_class11_history.dart';
import 'hi_class11_india_geography.dart';
import 'hi_class11_physical_geography.dart';
import 'hi_class11_political_theory.dart';
import 'hi_class12_history.dart';
import 'hi_class12_human_geography.dart';
import 'hi_class12_india_people_economy.dart';
import 'hi_class12_macroeconomics.dart';
import 'hi_class12_politics_india.dart';
import 'hi_class12_world_politics.dart';
import 'hi_class5_environment.dart';
import 'hi_class6_civics.dart';
import 'hi_class6_geography.dart';
import 'hi_class6_history.dart';
import 'hi_class7_civics.dart';
import 'hi_class7_geography.dart';
import 'hi_class7_history.dart';
import 'hi_class8_civics.dart';
import 'hi_class8_geography.dart';
import 'hi_class8_history.dart';
import 'hi_class9_civics.dart';
import 'hi_class9_economics.dart';
import 'hi_class9_geography.dart';
import 'hi_class9_history.dart';
import 'hi_bkj_defence_security.dart';
import 'hi_bkj_democracy.dart';
import 'hi_bkj_economy_agriculture.dart';
import 'hi_bkj_environment.dart';
import 'hi_bkj_languages_literature.dart';
import 'hi_bkj_great_indians.dart';
import 'hi_bkj_india_world.dart';
import 'hi_bkj_knowledge_science.dart';
import 'hi_bkj_sports_india.dart';
import 'hi_bkj_states_symbols.dart';
import 'hi_gk_indian_economy.dart';
import 'hi_gk_indian_geography.dart';
import 'hi_gk_medieval_india.dart';
import 'hi_gk_modern_india.dart';
import 'hi_gk_polity.dart';
import 'hi_gk_world_geography.dart';
import 'hi_gk_world_sports.dart';

/// HINDI LESSON CONTENT.
///
/// Each translated course has a file here (e.g. hi_gk_polity.dart) with
/// the same lessons in Hindi: the SAME lesson ids, the same number of quiz
/// questions and the same right answers, so scores and progress don't
/// change. When the app is in Hindi, [coursesInLanguage] swaps in the
/// Hindi lessons; lessons without a translation stay in English.

/// Hindi titles and descriptions of translated courses, by course id.
const Map<String, (String, String)> hindiCourseText = {
  'class12-macroeconomics': (
    'समष्टि अर्थशास्त्र: एक परिचय',
    'राष्ट्रीय आय, मुद्रा और बैंक, रिज़र्व बैंक, आय और रोज़गार, सरकारी बजट और खुली अर्थव्यवस्था।',
  ),
  'class12-india-people-economy': (
    'भारत: लोग और अर्थव्यवस्था',
    'जनसंख्या, बस्तियाँ, भूमि और कृषि, जल, खनिज और ऊर्जा, नियोजन, परिवहन, व्यापार और पर्यावरण के मुद्दे।',
  ),
  'class12-human-geography': (
    'मानव भूगोल के मूल सिद्धांत',
    'मानव भूगोल, जनसंख्या, मानव विकास, आर्थिक क्रियाएँ, परिवहन, संचार और अंतरराष्ट्रीय व्यापार।',
  ),
  'class12-politics-india': (
    'स्वतंत्र भारत में राजनीति',
    'राष्ट्र निर्माण, पहले चुनाव, नियोजित विकास, विदेश नीति, आपातकाल, क्षेत्रीय आकांक्षाएँ और हाल के बदलाव।',
  ),
  'class12-world-politics': (
    'समकालीन विश्व राजनीति',
    'शीत युद्ध का अंत, सत्ता के नए केंद्र, दक्षिण एशिया, संयुक्त राष्ट्र, सुरक्षा, पर्यावरण और वैश्वीकरण।',
  ),
  'class12-history': (
    'भारतीय इतिहास: स्रोत और कहानियाँ',
    'हड़प्पा से संविधान तक: अभिलेख, यात्री, भक्ति और सूफ़ी, विजयनगर, मुग़ल गाँव, 1857, गांधी और संविधान सभा।',
  ),
  'class11-economic-development': (
    'भारतीय आर्थिक विकास',
    'आज़ादी के समय की अर्थव्यवस्था, योजना, 1991 के सुधार, मानव पूँजी, ग्रामीण विकास, रोज़गार, पर्यावरण और भारत, चीन और पाकिस्तान की तुलना।',
  ),
  'class11-india-geography': (
    'भारत: भौतिक पर्यावरण',
    'भारत की स्थिति, संरचना, नदियाँ, जलवायु और मानसून, प्राकृतिक वनस्पति और प्राकृतिक आपदाएँ।',
  ),
  'class11-physical-geography': (
    'भौतिक भूगोल',
    'पृथ्वी का जन्म और भीतरी भाग, भू-आकृतियाँ, वायुमंडल, मौसम और जलवायु, महासागर और जैव विविधता।',
  ),
  'class11-political-theory': (
    'राजनीतिक सिद्धांत',
    'स्वतंत्रता, समानता, न्याय, अधिकार, नागरिकता, राष्ट्रवाद और धर्मनिरपेक्षता जैसे बड़े विचार।',
  ),
  'class11-constitution': (
    'संविधान: सिद्धांत और व्यवहार',
    'हमारे पास संविधान क्यों है, अधिकार, चुनाव, तीन अंग, संघवाद, स्थानीय शासन और संविधान कैसे बढ़ता है।',
  ),
  'class11-history': (
    'विश्व इतिहास',
    'मेसोपोटामिया, रोम, मंगोल, मध्यकालीन यूरोप, पुनर्जागरण, मूल निवासी, और आधुनिक जापान और चीन।',
  ),
  'class10-economics': (
    'विकास को समझना',
    'विकास, क्षेत्रक, मुद्रा और साख, वैश्वीकरण, उपभोक्ता।',
  ),
  'class10-geography': (
    'भारत के संसाधन',
    'भूमि, वन, पानी, खेती, खनिज, उद्योग और परिवहन।',
  ),
  'class10-civics': (
    'लोकतंत्र कैसे काम करता है',
    'सत्ता की साझेदारी, संघवाद, विविधता, दल और परिणाम।',
  ),
  'class10-history': (
    'आधुनिक दुनिया का निर्माण',
    'यूरोप और भारत में राष्ट्रवाद, विश्व अर्थव्यवस्था, उद्योग और छपाई।',
  ),
  'class9-economics': (
    'अर्थशास्त्र: पहले क़दम',
    'दुर्लभता, चुनाव, उत्पादन, माँग और दाम।',
  ),
  'class9-civics': (
    'लोकतंत्र और चुनाव',
    'लोकतंत्र का अर्थ और भारत कैसे वोट देता है।',
  ),
  'class9-geography': (
    'पृथ्वी और जलवायु',
    'पृथ्वी की सतह कैसे बनती है, हवा और जलवायु।',
  ),
  'class9-history': (
    'प्रारंभिक भारत और विश्व',
    'सामाजिक विज्ञान, शुरुआती मनुष्य, सभ्यताएँ और राज्य।',
  ),
  'class8-civics': (
    'संविधान और हम',
    'संविधान, संसद, अदालतें और सामाजिक न्याय।',
  ),
  'class8-geography': (
    'संसाधन और विकास',
    'ज़मीन, पानी, जंगल, खनिज, खेती और उद्योग।',
  ),
  'class8-history': (
    'व्यापार से आज़ादी तक',
    'कंपनी का शासन, विद्रोह, सुधार और 1947 तक की राह।',
  ),
  'class7-civics': (
    'लोकतंत्र और हम',
    'समानता, स्वास्थ्य, राज्य सरकार, मीडिया और बाज़ार।',
  ),
  'class7-geography': (
    'हमारा पर्यावरण',
    'पृथ्वी अंदर और बाहर, हवा, पानी और वनस्पति।',
  ),
  'class7-history': (
    'राजा और राज्य',
    'नए राज्य, दिल्ली के सुल्तान, मुग़ल और उसके बाद।',
  ),
  'class6-civics': (
    'साथ मिलकर रहना',
    'विविधता, समानता, सरकार और रोज़ी-रोटी कमाना।',
  ),
  'class6-geography': (
    'पृथ्वी और हम',
    'अंतरिक्ष में पृथ्वी, ग्लोब, नक्शे और भू-आकृतियाँ।',
  ),
  'class6-history-ancient-india': (
    'प्राचीन भारत',
    'पाषाण युग से गुप्त साम्राज्य तक।',
  ),
  'class5-evs': (
    'हमारा पर्यावरण',
    'हमारा शरीर, पौधे और जानवर, पानी, ईंधन, नक्शे और हमारा देश।',
  ),
  'bkj-defence-security': (
    'भारत की रक्षा और सुरक्षा',
    'थल सेना, नौसेना और वायु सेना, 1947 से युद्ध, वीरता पुरस्कार, सेनाओं में महिलाएँ, सीमा बल, पुलिस, आपदा में बचाव और रक्षा दिवस।',
  ),
  'bkj-languages-literature': (
    'भाषाएँ, साहित्य और मीडिया',
    'भाषाएँ और लिपियाँ, वेद और महाकाव्य, भक्ति और आधुनिक लेखक, प्रसिद्ध किताबें, साहित्य पुरस्कार, अख़बार, रेडियो, टीवी और सिनेमा।',
  ),
  'bkj-environment': (
    'भारत का पर्यावरण और वन्यजीव',
    'वन और जानवर, राष्ट्रीय उद्यान, प्रोजेक्ट टाइगर, आर्द्रभूमियाँ, हरित नायक, क़ानून, स्वच्छ हवा और पानी, और स्वच्छ ऊर्जा।',
  ),
  'bkj-democracy': (
    'संविधान और लोकतंत्र',
    'चुनाव, संसद का कामकाज, मुख्य अनुच्छेद और संशोधन, ऐतिहासिक मामले, निगरानी संस्थाएँ, नागरिकों के क़ानून और कर्तव्य।',
  ),
  'bkj-economy-agriculture': (
    'भारतीय अर्थव्यवस्था और कृषि',
    'खेती और फ़सलें, खाद्य सुरक्षा, उद्योग और स्टार्ट-अप, परिवहन, व्यापार, पैसा और काम।',
  ),
  'bkj-sports-india': (
    'भारत के खेल',
    'पारंपरिक खेल, कुश्ती और शतरंज, क्रिकेट, हॉकी, फ़ुटबॉल, ओलंपिक और पैरालंपिक, और भारत के खेल पुरस्कार।',
  ),
  'bkj-india-world': (
    'भारत और विश्व',
    'पड़ोसी, विदेश नीति, संयुक्त राष्ट्र और विश्व समूह, दुनिया को भारत के उपहार, प्रवासी भारतीय, जलवायु कार्रवाई और सॉफ़्ट पावर।',
  ),
  'bkj-knowledge-science': (
    'भारत का ज्ञान और विज्ञान',
    'प्राचीन गणित और खगोलशास्त्र, आयुर्वेद, पुरानी अभियांत्रिकी, इसरो और अंतरिक्ष मिशन, रक्षा, परमाणु ऊर्जा और डिजिटल इंडिया।',
  ),
  'bkj-states-symbols': (
    'हमारे राज्य और प्रतीक',
    'राष्ट्रीय प्रतीक, दिवस और सम्मान, राज्य और उनकी राजधानियाँ, भाषाएँ, शहरों के उपनाम और प्रसिद्ध स्थान।',
  ),
  'bkj-great-indians': (
    'महान भारतीय',
    'विचारक, संत, सुधारक, स्वतंत्रता सेनानी, वैज्ञानिक, लेखक और खेल दिग्गज।',
  ),
  'bkj-culture-heritage': (
    'संस्कृति और विरासत',
    'भारत के नृत्य, संगीत, कला, शिल्प, मंदिर, स्मारक, विश्व धरोहर स्थल और त्योहार।',
  ),
  'gk-indian-economy': (
    'भारतीय अर्थव्यवस्था',
    'योजना, बैंकिंग, महँगाई, बजट, जीएसटी और कल्याण योजनाएँ।',
  ),
  'gk-indian-geography': (
    'भारत का भूगोल',
    'भारत के पर्वत, नदियाँ, जलवायु, मिट्टियाँ, वन और संसाधन।',
  ),
  'gk-medieval-india': (
    'मध्यकालीन भारत',
    'राजपूत, चोल, दिल्ली सल्तनत, मुग़ल और मराठा।',
  ),
  'gk-modern-india': (
    'आधुनिक भारत',
    'पहले यूरोपीय व्यापारियों से लेकर स्वतंत्रता संग्राम और 1947 तक।',
  ),
  'gk-polity': (
    'भारतीय राजव्यवस्था',
    'संविधान, हमारे अधिकार और कर्तव्य, और भारत का शासन कैसे चलता है।',
  ),
  'gk-world-geography': (
    'विश्व भूगोल',
    'सौरमंडल, अशांत पृथ्वी, हवा, महासागर और दुनिया का नक़्शा।',
  ),
  'gk-world-sports': (
    'विश्व खेल',
    'ओलंपिक, फ़ुटबॉल और क्रिकेट विश्व कप, टेनिस, शतरंज और बहुत कुछ: ट्रॉफ़ियाँ, शब्द, मैदान और विश्व खेल संस्थाएँ।',
  ),
};

/// Every Hindi lesson, by lesson id.
final Map<String, Lesson> hindiLessons = {
  for (final l in [
    ...polityLessonsHi,
    ...indianGeographyLessonsHi,
    ...modernIndiaLessonsHi,
    ...medievalIndiaLessonsHi,
    ...indianEconomyLessonsHi,
    ...worldGeographyLessonsHi,
    ...worldSportsLessonsHi,
    ...cultureLessonsHi,
    ...greatIndiansLessonsHi,
    ...statesSymbolsLessonsHi,
    ...knowledgeScienceLessonsHi,
    ...indiaWorldLessonsHi,
    ...sportsIndiaLessonsHi,
    ...economyAgricultureLessonsHi,
    ...democracyLessonsHi,
    ...environmentLessonsHi,
    ...languagesLiteratureLessonsHi,
    ...defenceSecurityLessonsHi,
    ...class5EnvironmentLessonsHi,
    ...class6HistoryLessonsHi,
    ...class6GeographyLessonsHi,
    ...class6CivicsLessonsHi,
    ...class7HistoryLessonsHi,
    ...class7GeographyLessonsHi,
    ...class7CivicsLessonsHi,
    ...class8HistoryLessonsHi,
    ...class8GeographyLessonsHi,
    ...class8CivicsLessonsHi,
    ...class9HistoryLessonsHi,
    ...class9GeographyLessonsHi,
    ...class9CivicsLessonsHi,
    ...class9EconomicsLessonsHi,
    ...class10HistoryLessonsHi,
    ...class10CivicsLessonsHi,
    ...class10GeographyLessonsHi,
    ...class10EconomicsLessonsHi,
    ...class11HistoryLessonsHi,
    ...class11ConstitutionLessonsHi,
    ...class11PoliticalTheoryLessonsHi,
    ...class11PhysicalGeographyLessonsHi,
    ...class11IndiaGeographyLessonsHi,
    ...class11EconomicDevelopmentLessonsHi,
    ...class12HistoryLessonsHi,
    ...class12WorldPoliticsLessonsHi,
    ...class12PoliticsIndiaLessonsHi,
    ...class12HumanGeographyLessonsHi,
    ...class12IndiaPeopleEconomyLessonsHi,
    ...class12MacroeconomicsLessonsHi,
  ])
    l.id: l,
};

/// [lesson] in the app's language: the Hindi copy when the app is in
/// Hindi and one exists, otherwise the lesson as it is.
Lesson lessonInLanguage(Lesson lesson) =>
    Language.isHindi ? (hindiLessons[lesson.id] ?? lesson) : lesson;

/// [course] in the app's language (title, description and lessons).
Course courseInLanguage(Course course) {
  if (!Language.isHindi) return course;
  final text = hindiCourseText[course.id];
  return Course(
    id: course.id,
    title: text?.$1 ?? course.title,
    subject: course.subject,
    section: course.section,
    studentClass: course.studentClass,
    collection: course.collection,
    description: text?.$2 ?? course.description,
    lessons: [for (final l in course.lessons) lessonInLanguage(l)],
  );
}

/// All [courses] in the app's language.
List<Course> coursesInLanguage(List<Course> courses) =>
    Language.isHindi ? [for (final c in courses) courseInLanguage(c)] : courses;
