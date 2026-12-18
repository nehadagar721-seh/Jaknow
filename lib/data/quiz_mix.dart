import 'dart:math' as math;

import '../l10n/language.dart';

/// Picks the English or Hindi words, by the app's language.
String _pick(String en, String hi) => Language.isHindi ? hi : en;

// ---------- ✅ True or false ----------

class TrueFalse {
  const TrueFalse(
    this.id,
    this.isTrue,
    this.statementEn,
    this.explainEn,
    this.statementHi,
    this.explainHi,
  );

  final String id;
  final bool isTrue;
  final String statementEn;
  final String explainEn;
  final String statementHi;
  final String explainHi;

  String get statement => _pick(statementEn, statementHi);
  String get explain => _pick(explainEn, explainHi);
}

// ---------- 📅 Timeline: put events in order ----------

class TimelineEvent {
  const TimelineEvent(this.en, this.hi, this.yearEn, this.yearHi);

  final String en;
  final String hi;
  final String yearEn;
  final String yearHi;

  String get text => _pick(en, hi);
  String get year => _pick(yearEn, yearHi);
}

class TimelineSet {
  const TimelineSet(this.id, this.titleEn, this.titleHi, this.events);

  final String id;
  final String titleEn;
  final String titleHi;

  /// In the RIGHT order: oldest first.
  final List<TimelineEvent> events;

  String get title => _pick(titleEn, titleHi);
}

// ---------- 🔗 Match the pairs ----------

class MatchPair {
  const MatchPair(this.leftEn, this.rightEn, this.leftHi, this.rightHi);

  final String leftEn;
  final String rightEn;
  final String leftHi;
  final String rightHi;

  String get left => _pick(leftEn, leftHi);
  String get right => _pick(rightEn, rightHi);
}

class MatchSet {
  const MatchSet(this.id, this.titleEn, this.titleHi, this.pairs);

  final String id;
  final String titleEn;
  final String titleHi;
  final List<MatchPair> pairs;

  String get title => _pick(titleEn, titleHi);
}

// ---------- A round ----------

/// One challenge in a round: exactly one of the three is set.
class MixChallenge {
  const MixChallenge.trueFalse(TrueFalse this.trueFalse)
    : timeline = null,
      match = null;
  const MixChallenge.timeline(TimelineSet this.timeline)
    : trueFalse = null,
      match = null;
  const MixChallenge.match(MatchSet this.match)
    : trueFalse = null,
      timeline = null;

  final TrueFalse? trueFalse;
  final TimelineSet? timeline;
  final MatchSet? match;

  /// Most points this challenge can give.
  int get maxPoints => trueFalse != null ? trueFalsePoints : 20;
}

const int trueFalsePoints = 10;

/// Points per event in the right place (4 events = 20).
const int timelinePointsEach = 5;

/// Match the pairs starts at 20 and loses this much per wrong try.
const int matchMistakeCost = 5;

int matchPoints(int mistakes) => math.max(0, 20 - matchMistakeCost * mistakes);

/// A round: true/false, true/false, timeline, true/false, match, true/false.
List<MixChallenge> quizMixRound([math.Random? random]) {
  final r = random ?? math.Random();
  final tf = [...trueFalseQuestions]..shuffle(r);
  final timelines = [...timelineSets]..shuffle(r);
  final matches = [...matchSets]..shuffle(r);
  // 10 challenges: 6 true/false, 2 timelines, 2 match-the-pairs = 140 points.
  return [
    MixChallenge.trueFalse(tf[0]),
    MixChallenge.trueFalse(tf[1]),
    MixChallenge.timeline(timelines[0]),
    MixChallenge.trueFalse(tf[2]),
    MixChallenge.match(matches[0]),
    MixChallenge.trueFalse(tf[3]),
    MixChallenge.trueFalse(tf[4]),
    MixChallenge.timeline(timelines[1]),
    MixChallenge.trueFalse(tf[5]),
    MixChallenge.match(matches[1]),
  ];
}

// ---------- The content (written for JaKnow in our own words) ----------

const List<TrueFalse> trueFalseQuestions = [
  TrueFalse(
    'republic_day',
    true,
    'India’s Constitution came into force on 26 January 1950.',
    'True! That is why we celebrate Republic Day on 26 January.',
    'भारत का संविधान 26 जनवरी 1950 को लागू हुआ।',
    'सही! इसीलिए हम 26 जनवरी को गणतंत्र दिवस मनाते हैं।',
  ),
  TrueFalse(
    'everest',
    false,
    'Mount Everest is in India.',
    'False! Everest stands on the border of Nepal and China.',
    'माउंट एवरेस्ट भारत में है।',
    'ग़लत! एवरेस्ट नेपाल और चीन की सीमा पर है।',
  ),
  TrueFalse(
    'national_river',
    true,
    'The Ganga is India’s national river.',
    'True! It was declared the national river in 2008.',
    'गंगा भारत की राष्ट्रीय नदी है।',
    'सही! इसे 2008 में राष्ट्रीय नदी घोषित किया गया।',
  ),
  TrueFalse(
    'plassey',
    false,
    'The Battle of Plassey was fought in 1857.',
    'False! It was fought in 1757. The big revolt against the British was in 1857.',
    'प्लासी का युद्ध 1857 में लड़ा गया।',
    'ग़लत! यह 1757 में लड़ा गया। अंग्रेज़ों के ख़िलाफ़ बड़ा विद्रोह 1857 में हुआ।',
  ),
  TrueFalse(
    'rajasthan_area',
    true,
    'Rajasthan is India’s largest state by area.',
    'True! Rajasthan covers about a tenth of India’s land.',
    'क्षेत्रफल में राजस्थान भारत का सबसे बड़ा राज्य है।',
    'सही! राजस्थान भारत की लगभग दसवें हिस्से की ज़मीन पर फैला है।',
  ),
  TrueFalse(
    'smallest_state',
    false,
    'Sikkim is India’s smallest state by area.',
    'False! Goa is the smallest state by area. Sikkim has the fewest people.',
    'क्षेत्रफल में सिक्किम भारत का सबसे छोटा राज्य है।',
    'ग़लत! क्षेत्रफल में गोवा सबसे छोटा राज्य है। सिक्किम की आबादी सबसे कम है।',
  ),
  TrueFalse(
    'president_term',
    true,
    'The President of India is elected for five years.',
    'True! The President’s term is five years.',
    'भारत के राष्ट्रपति पाँच साल के लिए चुने जाते हैं।',
    'सही! राष्ट्रपति का कार्यकाल पाँच साल का होता है।',
  ),
  TrueFalse(
    'rajya_sabha',
    false,
    'The Rajya Sabha can be dissolved by the President.',
    'False! The Rajya Sabha is permanent. A third of its members retire every two years.',
    'राष्ट्रपति राज्य सभा को भंग कर सकते हैं।',
    'ग़लत! राज्य सभा स्थायी है। इसके एक-तिहाई सदस्य हर दो साल में रिटायर होते हैं।',
  ),
  TrueFalse(
    'tropic_cancer',
    true,
    'The Tropic of Cancer passes through India.',
    'True! It passes through eight states, from Gujarat to Mizoram.',
    'कर्क रेखा भारत से होकर गुज़रती है।',
    'सही! यह गुजरात से मिज़ोरम तक आठ राज्यों से गुज़रती है।',
  ),
  TrueFalse(
    'narmada',
    false,
    'The Narmada river flows from west to east.',
    'False! The Narmada flows westward into the Arabian Sea.',
    'नर्मदा नदी पश्चिम से पूर्व की ओर बहती है।',
    'ग़लत! नर्मदा पश्चिम की ओर बहकर अरब सागर में गिरती है।',
  ),
  TrueFalse(
    'chanakya',
    true,
    'Chanakya (Kautilya) was the adviser of Chandragupta Maurya.',
    'True! He is also known for the book Arthashastra.',
    'चाणक्य (कौटिल्य) चंद्रगुप्त मौर्य के सलाहकार थे।',
    'सही! वे अर्थशास्त्र नाम की किताब के लिए भी जाने जाते हैं।',
  ),
  TrueFalse(
    'babur_panipat',
    false,
    'Babur founded the Mughal Empire after the Battle of Plassey.',
    'False! Babur won the First Battle of Panipat in 1526.',
    'बाबर ने प्लासी के युद्ध के बाद मुग़ल साम्राज्य की स्थापना की।',
    'ग़लत! बाबर ने 1526 में पानीपत की पहली लड़ाई जीती थी।',
  ),
  TrueFalse(
    'rbi_mumbai',
    true,
    'The Reserve Bank of India has its headquarters in Mumbai.',
    'True! The RBI is India’s central bank.',
    'भारतीय रिज़र्व बैंक का मुख्यालय मुंबई में है।',
    'सही! RBI भारत का केंद्रीय बैंक है।',
  ),
  TrueFalse(
    'gst',
    false,
    'GST started in India in 2010.',
    'False! GST started on 1 July 2017.',
    'भारत में GST 2010 में शुरू हुआ।',
    'ग़लत! GST 1 जुलाई 2017 को शुरू हुआ।',
  ),
  TrueFalse(
    'sports_day',
    true,
    'National Sports Day, 29 August, is the birthday of hockey star Dhyan Chand.',
    'True! Dhyan Chand helped India win Olympic hockey gold three times.',
    'राष्ट्रीय खेल दिवस, 29 अगस्त, हॉकी के जादूगर ध्यानचंद का जन्मदिन है।',
    'सही! ध्यानचंद ने भारत को तीन बार ओलंपिक हॉकी स्वर्ण दिलाने में मदद की।',
  ),
  TrueFalse(
    'world_cup_1983',
    false,
    'India won its first cricket World Cup in 1987.',
    'False! India won its first World Cup in 1983, led by Kapil Dev.',
    'भारत ने अपना पहला क्रिकेट विश्व कप 1987 में जीता।',
    'ग़लत! भारत ने पहला विश्व कप 1983 में कपिल देव की कप्तानी में जीता।',
  ),
  TrueFalse(
    'neeraj',
    true,
    'Neeraj Chopra won India’s first Olympic gold in athletics, in the javelin throw.',
    'True! He won it at the Tokyo Olympics, held in 2021.',
    'नीरज चोपड़ा ने भाला फेंक में एथलेटिक्स का भारत का पहला ओलंपिक स्वर्ण जीता।',
    'सही! उन्होंने यह 2021 में हुए टोक्यो ओलंपिक में जीता।',
  ),
  TrueFalse(
    'venus_sun',
    false,
    'Venus is the planet closest to the Sun.',
    'False! Mercury is the closest. Venus is the hottest planet.',
    'शुक्र सूर्य के सबसे पास वाला ग्रह है।',
    'ग़लत! बुध सबसे पास है। शुक्र सबसे गर्म ग्रह है।',
  ),
  TrueFalse(
    'isro_bengaluru',
    true,
    'ISRO has its headquarters in Bengaluru.',
    'True! Its rockets launch from Sriharikota in Andhra Pradesh.',
    'इसरो का मुख्यालय बेंगलुरु में है।',
    'सही! इसके रॉकेट आंध्र प्रदेश के श्रीहरिकोटा से छोड़े जाते हैं।',
  ),
  TrueFalse(
    'quit_india',
    false,
    'The Quit India Movement began in 1920.',
    'False! Quit India began in 1942. The Non-Cooperation Movement began in 1920.',
    'भारत छोड़ो आंदोलन 1920 में शुरू हुआ।',
    'ग़लत! भारत छोड़ो आंदोलन 1942 में शुरू हुआ। असहयोग आंदोलन 1920 में शुरू हुआ था।',
  ),
  TrueFalse(
    'sarnath',
    true,
    'The Buddha gave his first sermon at Sarnath.',
    'True! Sarnath is near Varanasi in Uttar Pradesh.',
    'बुद्ध ने अपना पहला उपदेश सारनाथ में दिया।',
    'सही! सारनाथ उत्तर प्रदेश में वाराणसी के पास है।',
  ),
  TrueFalse(
    'cholas',
    false,
    'The Chola kingdom was in north India.',
    'False! The Cholas ruled in the south, around the Kaveri river.',
    'चोल राज्य उत्तर भारत में था।',
    'ग़लत! चोलों का राज दक्षिण में, कावेरी नदी के आसपास था।',
  ),
  TrueFalse(
    'sundarbans',
    true,
    'The Sundarbans are a home of the Royal Bengal tiger.',
    'True! It is the world’s largest mangrove forest.',
    'सुंदरबन रॉयल बंगाल टाइगर का घर है।',
    'सही! यह दुनिया का सबसे बड़ा मैंग्रोव वन है।',
  ),
  TrueFalse(
    'lakshadweep',
    false,
    'Lakshadweep is in the Bay of Bengal.',
    'False! Lakshadweep is in the Arabian Sea. Andaman and Nicobar is in the Bay of Bengal.',
    'लक्षद्वीप बंगाल की खाड़ी में है।',
    'ग़लत! लक्षद्वीप अरब सागर में है। अंडमान और निकोबार बंगाल की खाड़ी में है।',
  ),
  TrueFalse(
    'duties_1976',
    true,
    'Fundamental Duties were added to the Constitution in 1976.',
    'True! They were added by the 42nd Amendment.',
    'मौलिक कर्तव्य 1976 में संविधान में जोड़े गए।',
    'सही! इन्हें 42वें संशोधन से जोड़ा गया।',
  ),
  TrueFalse(
    'pm_elected',
    false,
    'The people of India vote directly for the Prime Minister.',
    'False! People elect MPs. The leader of the majority in the Lok Sabha becomes PM.',
    'भारत के लोग प्रधानमंत्री को सीधे वोट देकर चुनते हैं।',
    'ग़लत! लोग सांसद चुनते हैं। लोक सभा में बहुमत का नेता प्रधानमंत्री बनता है।',
  ),
  TrueFalse(
    'rupee_symbol',
    true,
    'The rupee symbol ₹ was adopted in 2010.',
    'True! It mixes the Devanagari “र” and the Roman “R”.',
    'रुपये का चिह्न ₹ 2010 में अपनाया गया।',
    'सही! इसमें देवनागरी का “र” और रोमन का “R” मिला है।',
  ),
  TrueFalse(
    'dandi_end',
    false,
    'The Dandi March ended at the Sabarmati Ashram.',
    'False! It STARTED at Sabarmati Ashram and ended at Dandi, by the sea.',
    'दांडी यात्रा साबरमती आश्रम पर ख़त्म हुई।',
    'ग़लत! यह साबरमती आश्रम से शुरू हुई और समुद्र किनारे दांडी पर ख़त्म हुई।',
  ),
  TrueFalse(
    'western_ghats',
    true,
    'The Western Ghats are much older than the Himalayas.',
    'True! The Himalayas are young mountains; the Western Ghats are far older.',
    'पश्चिमी घाट हिमालय से बहुत पुराने हैं।',
    'सही! हिमालय नए पर्वत हैं; पश्चिमी घाट उनसे बहुत पुराने हैं।',
  ),
  TrueFalse(
    'national_animal',
    false,
    'The lion is India’s national animal.',
    'False! The tiger is India’s national animal.',
    'शेर भारत का राष्ट्रीय पशु है।',
    'ग़लत! बाघ भारत का राष्ट्रीय पशु है।',
  ),
  TrueFalse(
    'jallianwala',
    true,
    'Jallianwala Bagh is in Amritsar.',
    'True! The massacre there took place on 13 April 1919.',
    'जलियाँवाला बाग़ अमृतसर में है।',
    'सही! वहाँ हत्याकांड 13 अप्रैल 1919 को हुआ।',
  ),
  TrueFalse(
    'article_370',
    false,
    'Article 370 gave special status to Punjab.',
    'False! It gave special status to Jammu and Kashmir, and was removed in 2019.',
    'अनुच्छेद 370 पंजाब को विशेष दर्जा देता था।',
    'ग़लत! यह जम्मू और कश्मीर को विशेष दर्जा देता था, और 2019 में हटा दिया गया।',
  ),
];

const List<TimelineSet> timelineSets = [
  TimelineSet('freedom_early', 'The freedom struggle', 'आज़ादी की लड़ाई', [
    TimelineEvent(
      'Indian National Congress is founded',
      'भारतीय राष्ट्रीय कांग्रेस की स्थापना',
      '1885',
      '1885',
    ),
    TimelineEvent('Partition of Bengal', 'बंगाल का विभाजन', '1905', '1905'),
    TimelineEvent(
      'Jallianwala Bagh massacre',
      'जलियाँवाला बाग़ हत्याकांड',
      '1919',
      '1919',
    ),
    TimelineEvent('Dandi March', 'दांडी यात्रा', '1930', '1930'),
  ]),
  TimelineSet('freedom_late', 'Road to freedom', 'आज़ादी की राह', [
    TimelineEvent(
      'Non-Cooperation Movement begins',
      'असहयोग आंदोलन शुरू',
      '1920',
      '1920',
    ),
    TimelineEvent(
      'Purna Swaraj (complete freedom) is declared',
      'पूर्ण स्वराज की घोषणा',
      '1929',
      '1929',
    ),
    TimelineEvent(
      'Quit India Movement begins',
      'भारत छोड़ो आंदोलन शुरू',
      '1942',
      '1942',
    ),
    TimelineEvent('India becomes free', 'भारत आज़ाद हुआ', '1947', '1947'),
  ]),
  TimelineSet('ancient', 'Ancient India', 'प्राचीन भारत', [
    TimelineEvent(
      'Cities of the Harappan civilisation grow',
      'हड़प्पा सभ्यता के नगर फलते-फूलते हैं',
      'c. 2600 BCE',
      'लगभग 2600 ई.पू.',
    ),
    TimelineEvent(
      'The Buddha teaches',
      'बुद्ध उपदेश देते हैं',
      'c. 500 BCE',
      'लगभग 500 ई.पू.',
    ),
    TimelineEvent(
      'Ashoka’s Kalinga war',
      'अशोक का कलिंग युद्ध',
      '261 BCE',
      '261 ई.पू.',
    ),
    TimelineEvent(
      'The Gupta Empire begins',
      'गुप्त साम्राज्य की शुरुआत',
      'c. 320 CE',
      'लगभग 320 ई.',
    ),
  ]),
  TimelineSet('medieval', 'Medieval India', 'मध्यकालीन भारत', [
    TimelineEvent(
      'The Delhi Sultanate begins',
      'दिल्ली सल्तनत की शुरुआत',
      '1206',
      '1206',
    ),
    TimelineEvent(
      'The Vijayanagara Empire is founded',
      'विजयनगर साम्राज्य की स्थापना',
      '1336',
      '1336',
    ),
    TimelineEvent(
      'First Battle of Panipat',
      'पानीपत की पहली लड़ाई',
      '1526',
      '1526',
    ),
    TimelineEvent('Akbar becomes emperor', 'अकबर बादशाह बने', '1556', '1556'),
  ]),
  TimelineSet('mughals', 'The Mughals', 'मुग़ल', [
    TimelineEvent(
      'Babur wins at Panipat',
      'बाबर की पानीपत में जीत',
      '1526',
      '1526',
    ),
    TimelineEvent('Akbar becomes emperor', 'अकबर बादशाह बने', '1556', '1556'),
    TimelineEvent(
      'Shah Jahan becomes emperor',
      'शाहजहाँ बादशाह बने',
      '1628',
      '1628',
    ),
    TimelineEvent('Aurangzeb dies', 'औरंगज़ेब की मृत्यु', '1707', '1707'),
  ]),
  TimelineSet('british', 'British rule', 'अंग्रेज़ी राज', [
    TimelineEvent('Battle of Plassey', 'प्लासी का युद्ध', '1757', '1757'),
    TimelineEvent('The revolt of 1857', '1857 का विद्रोह', '1857', '1857'),
    TimelineEvent(
      'Indian National Congress is founded',
      'भारतीय राष्ट्रीय कांग्रेस की स्थापना',
      '1885',
      '1885',
    ),
    TimelineEvent('Partition of Bengal', 'बंगाल का विभाजन', '1905', '1905'),
  ]),
  TimelineSet('constitution', 'Making the Constitution', 'संविधान का निर्माण', [
    TimelineEvent(
      'The Constituent Assembly first meets',
      'संविधान सभा की पहली बैठक',
      '1946',
      '1946',
    ),
    TimelineEvent(
      'The Constitution is adopted',
      'संविधान अपनाया गया',
      '1949',
      '1949',
    ),
    TimelineEvent(
      'The Constitution comes into force',
      'संविधान लागू हुआ',
      '1950',
      '1950',
    ),
    TimelineEvent(
      'Fundamental Duties are added',
      'मौलिक कर्तव्य जोड़े गए',
      '1976',
      '1976',
    ),
  ]),
  TimelineSet('free_india', 'Free India', 'आज़ाद भारत', [
    TimelineEvent(
      'The Constitution comes into force',
      'संविधान लागू हुआ',
      '1950',
      '1950',
    ),
    TimelineEvent(
      'First general election begins',
      'पहला आम चुनाव शुरू',
      '1951',
      '1951',
    ),
    TimelineEvent(
      'Big banks are nationalised',
      'बड़े बैंकों का राष्ट्रीयकरण',
      '1969',
      '1969',
    ),
    TimelineEvent(
      'Economic reforms open up the economy',
      'आर्थिक सुधारों से अर्थव्यवस्था खुली',
      '1991',
      '1991',
    ),
  ]),
  TimelineSet('space', 'India in space', 'अंतरिक्ष में भारत', [
    TimelineEvent(
      'First satellite, Aryabhata, is launched',
      'पहला उपग्रह, आर्यभट, छोड़ा गया',
      '1975',
      '1975',
    ),
    TimelineEvent(
      'Rakesh Sharma goes to space',
      'राकेश शर्मा अंतरिक्ष गए',
      '1984',
      '1984',
    ),
    TimelineEvent(
      'Chandrayaan-1 goes to the Moon',
      'चंद्रयान-1 चंद्रमा की ओर गया',
      '2008',
      '2008',
    ),
    TimelineEvent(
      'Chandrayaan-3 lands on the Moon',
      'चंद्रयान-3 चंद्रमा पर उतरा',
      '2023',
      '2023',
    ),
  ]),
  TimelineSet('sports', 'Sports moments', 'खेल के पल', [
    TimelineEvent(
      'India’s first Olympic hockey gold',
      'भारत का पहला ओलंपिक हॉकी स्वर्ण',
      '1928',
      '1928',
    ),
    TimelineEvent(
      'India wins its first cricket World Cup',
      'भारत ने पहला क्रिकेट विश्व कप जीता',
      '1983',
      '1983',
    ),
    TimelineEvent(
      'Abhinav Bindra wins shooting gold',
      'अभिनव बिंद्रा ने निशानेबाज़ी में स्वर्ण जीता',
      '2008',
      '2008',
    ),
    TimelineEvent(
      'Neeraj Chopra wins javelin gold',
      'नीरज चोपड़ा ने भाला फेंक में स्वर्ण जीता',
      '2021',
      '2021',
    ),
  ]),
  TimelineSet('economy', 'Money and the economy', 'पैसा और अर्थव्यवस्था', [
    TimelineEvent(
      'The Reserve Bank of India is set up',
      'भारतीय रिज़र्व बैंक की स्थापना',
      '1935',
      '1935',
    ),
    TimelineEvent(
      'The Planning Commission is set up',
      'योजना आयोग की स्थापना',
      '1950',
      '1950',
    ),
    TimelineEvent(
      'Economic reforms begin',
      'आर्थिक सुधार शुरू',
      '1991',
      '1991',
    ),
    TimelineEvent('GST begins', 'GST शुरू', '2017', '2017'),
  ]),
  TimelineSet('world', 'World history', 'विश्व इतिहास', [
    TimelineEvent(
      'The First World War begins',
      'पहला विश्व युद्ध शुरू',
      '1914',
      '1914',
    ),
    TimelineEvent('The Russian Revolution', 'रूसी क्रांति', '1917', '1917'),
    TimelineEvent(
      'The Second World War begins',
      'दूसरा विश्व युद्ध शुरू',
      '1939',
      '1939',
    ),
    TimelineEvent(
      'The United Nations is founded',
      'संयुक्त राष्ट्र की स्थापना',
      '1945',
      '1945',
    ),
  ]),
];

const List<MatchSet> matchSets = [
  MatchSet('capitals', 'State → capital', 'राज्य → राजधानी', [
    MatchPair('Kerala', 'Thiruvananthapuram', 'केरल', 'तिरुवनंतपुरम'),
    MatchPair('Odisha', 'Bhubaneswar', 'ओडिशा', 'भुवनेश्वर'),
    MatchPair('Assam', 'Dispur', 'असम', 'दिसपुर'),
    MatchPair('Himachal Pradesh', 'Shimla', 'हिमाचल प्रदेश', 'शिमला'),
  ]),
  MatchSet('dances', 'Dance → state', 'नृत्य → राज्य', [
    MatchPair('Kathakali', 'Kerala', 'कथकली', 'केरल'),
    MatchPair('Kuchipudi', 'Andhra Pradesh', 'कुचिपुड़ी', 'आंध्र प्रदेश'),
    MatchPair('Odissi', 'Odisha', 'ओडिसी', 'ओडिशा'),
    MatchPair('Bharatanatyam', 'Tamil Nadu', 'भरतनाट्यम', 'तमिलनाडु'),
  ]),
  MatchSet('titles', 'Leader → known as', 'नेता → किस नाम से जाने गए', [
    MatchPair('Mahatma Gandhi', 'Bapu', 'महात्मा गांधी', 'बापू'),
    MatchPair('Subhas Chandra Bose', 'Netaji', 'सुभाष चंद्र बोस', 'नेताजी'),
    MatchPair(
      'Sardar Patel',
      'Iron Man of India',
      'सरदार पटेल',
      'भारत के लौह पुरुष',
    ),
    MatchPair('Bal Gangadhar Tilak', 'Lokmanya', 'बाल गंगाधर तिलक', 'लोकमान्य'),
  ]),
  MatchSet('monuments', 'Monument → city', 'स्मारक → शहर', [
    MatchPair('Charminar', 'Hyderabad', 'चारमीनार', 'हैदराबाद'),
    MatchPair('Gateway of India', 'Mumbai', 'गेटवे ऑफ़ इंडिया', 'मुंबई'),
    MatchPair('Hawa Mahal', 'Jaipur', 'हवा महल', 'जयपुर'),
    MatchPair('Victoria Memorial', 'Kolkata', 'विक्टोरिया मेमोरियल', 'कोलकाता'),
  ]),
  MatchSet('rivers', 'City → river', 'शहर → नदी', [
    MatchPair('Varanasi', 'Ganga', 'वाराणसी', 'गंगा'),
    MatchPair('Agra', 'Yamuna', 'आगरा', 'यमुना'),
    MatchPair('Guwahati', 'Brahmaputra', 'गुवाहाटी', 'ब्रह्मपुत्र'),
    MatchPair('Ahmedabad', 'Sabarmati', 'अहमदाबाद', 'साबरमती'),
  ]),
  MatchSet(
    'scientists',
    'Scientist → known for',
    'वैज्ञानिक → किसके लिए प्रसिद्ध',
    [
      MatchPair('C. V. Raman', 'Raman Effect', 'सी. वी. रमन', 'रमन प्रभाव'),
      MatchPair(
        'Homi J. Bhabha',
        'Atomic energy programme',
        'होमी जे. भाभा',
        'परमाणु ऊर्जा कार्यक्रम',
      ),
      MatchPair(
        'Vikram Sarabhai',
        'Space programme',
        'विक्रम साराभाई',
        'अंतरिक्ष कार्यक्रम',
      ),
      MatchPair(
        'Srinivasa Ramanujan',
        'Mathematics',
        'श्रीनिवास रामानुजन',
        'गणित',
      ),
    ],
  ),
  MatchSet('sports', 'Sport → star', 'खेल → सितारा', [
    MatchPair('Chess', 'Viswanathan Anand', 'शतरंज', 'विश्वनाथन आनंद'),
    MatchPair('Boxing', 'Mary Kom', 'मुक्केबाज़ी', 'मैरी कॉम'),
    MatchPair('Hockey', 'Dhyan Chand', 'हॉकी', 'ध्यानचंद'),
    MatchPair('Shooting', 'Abhinav Bindra', 'निशानेबाज़ी', 'अभिनव बिंद्रा'),
  ]),
  MatchSet('bodies', 'Body → its job', 'संस्था → उसका काम', [
    MatchPair(
      'Election Commission',
      'Runs elections',
      'चुनाव आयोग',
      'चुनाव करवाता है',
    ),
    MatchPair(
      'Reserve Bank of India',
      'Looks after money and banks',
      'भारतीय रिज़र्व बैंक',
      'पैसे और बैंकों की देखरेख',
    ),
    MatchPair(
      'Supreme Court',
      'Guardian of the Constitution',
      'सर्वोच्च न्यायालय',
      'संविधान का रक्षक',
    ),
    MatchPair(
      'CAG',
      'Checks government spending',
      'नियंत्रक एवं महालेखा परीक्षक (CAG)',
      'सरकारी ख़र्च की जाँच',
    ),
  ]),
  MatchSet('symbols', 'National symbol', 'राष्ट्रीय प्रतीक', [
    MatchPair('National animal', 'Tiger', 'राष्ट्रीय पशु', 'बाघ'),
    MatchPair('National bird', 'Peacock', 'राष्ट्रीय पक्षी', 'मोर'),
    MatchPair('National flower', 'Lotus', 'राष्ट्रीय फूल', 'कमल'),
    MatchPair('National tree', 'Banyan', 'राष्ट्रीय वृक्ष', 'बरगद'),
  ]),
  MatchSet('planets', 'Planet → fact', 'ग्रह → ख़ास बात', [
    MatchPair('Mercury', 'Closest to the Sun', 'बुध', 'सूर्य के सबसे पास'),
    MatchPair('Jupiter', 'Largest planet', 'बृहस्पति', 'सबसे बड़ा ग्रह'),
    MatchPair('Mars', 'The Red Planet', 'मंगल', 'लाल ग्रह'),
    MatchPair(
      'Saturn',
      'Famous for its rings',
      'शनि',
      'अपने छल्लों के लिए प्रसिद्ध',
    ),
  ]),
  MatchSet('festivals', 'Festival → state', 'त्योहार → राज्य', [
    MatchPair('Bihu', 'Assam', 'बिहू', 'असम'),
    MatchPair('Onam', 'Kerala', 'ओणम', 'केरल'),
    MatchPair('Pongal', 'Tamil Nadu', 'पोंगल', 'तमिलनाडु'),
    MatchPair('Lohri', 'Punjab', 'लोहड़ी', 'पंजाब'),
  ]),
  MatchSet('dynasties', 'Dynasty → capital', 'राजवंश → राजधानी', [
    MatchPair('Mauryas', 'Pataliputra', 'मौर्य', 'पाटलिपुत्र'),
    MatchPair('Cholas', 'Thanjavur', 'चोल', 'तंजावुर'),
    MatchPair('Vijayanagara', 'Hampi', 'विजयनगर', 'हम्पी'),
    MatchPair('Kakatiyas', 'Warangal', 'काकतीय', 'वारंगल'),
  ]),
];
