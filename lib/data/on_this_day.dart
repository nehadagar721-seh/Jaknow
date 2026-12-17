import 'dart:math' as math;

import '../l10n/language.dart';

/// 📅 A real event that happened on this day of the year.
class HistoryEvent {
  const HistoryEvent(this.month, this.day, this.year, this.en, this.hi);

  final int month;
  final int day;
  final int year;
  final String en;
  final String hi;

  String get text => Language.isHindi ? hi : en;

  /// Position in the year (for finding the next event).
  int get dayOfYear => month * 100 + day;
}

const _monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];
const _monthsHi = [
  'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून', 'जुलाई', //
  'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर',
];

/// "December" / "दिसंबर".
String monthName(int month) =>
    (Language.isHindi ? _monthsHi : _monthsEn)[month - 1];

/// "17 December" / "17 दिसंबर".
String dayAndMonth(int month, int day) => '$day ${monthName(month)}';

/// Today's event if there is one ([isToday] true); otherwise the next
/// one coming up in the year.
({HistoryEvent event, bool isToday}) historyFor(DateTime today) {
  final key = today.month * 100 + today.day;
  final sorted = [...historyEvents]
    ..sort((a, b) => a.dayOfYear.compareTo(b.dayOfYear));
  for (final e in sorted) {
    if (e.dayOfYear == key) return (event: e, isToday: true);
  }
  final next = sorted.firstWhere(
    (e) => e.dayOfYear > key,
    orElse: () => sorted.first, // after the last one: start of next year
  );
  return (event: next, isToday: false);
}

/// The other events in the same month, in date order.
List<HistoryEvent> sameMonth(HistoryEvent event) =>
    historyEvents.where((e) => e.month == event.month && e != event).toList()
      ..sort((a, b) => a.day.compareTo(b.day));

/// Four years to guess from: the right one and three near it, oldest
/// first, never later than [thisYear].
List<int> yearChoices(int year, int thisYear, [math.Random? random]) {
  final r = random ?? math.Random(year);
  final offsets = [-30, -20, -15, -10, -5, 5, 10, 15, 20, 30]..shuffle(r);
  final years = <int>{year};
  for (final o in offsets) {
    if (years.length == 4) break;
    final y = year + o;
    if (y <= thisYear) years.add(y);
  }
  return years.toList()..sort();
}

/// Written for JaKnow in our own words. One event per date.
const List<HistoryEvent> historyEvents = [
  // January
  HistoryEvent(
    1,
    1,
    1877,
    'Queen Victoria was declared Empress of India at a grand Delhi Durbar.',
    'दिल्ली दरबार में महारानी विक्टोरिया को भारत की साम्राज्ञी घोषित किया गया।',
  ),
  HistoryEvent(
    1,
    9,
    1915,
    'Mahatma Gandhi came back to India from South Africa. This day is now Pravasi Bharatiya Divas.',
    'महात्मा गांधी दक्षिण अफ़्रीका से भारत लौटे। यह दिन अब प्रवासी भारतीय दिवस है।',
  ),
  HistoryEvent(
    1,
    12,
    1863,
    'Swami Vivekananda was born in Kolkata. His birthday is National Youth Day.',
    'कोलकाता में स्वामी विवेकानंद का जन्म हुआ। उनका जन्मदिन राष्ट्रीय युवा दिवस है।',
  ),
  HistoryEvent(
    1,
    15,
    1949,
    'K. M. Cariappa became the first Indian chief of the Indian Army. We mark it as Army Day.',
    'के. एम. करियप्पा भारतीय सेना के पहले भारतीय प्रमुख बने। इसे हम सेना दिवस के रूप में मनाते हैं।',
  ),
  HistoryEvent(
    1,
    23,
    1897,
    'Netaji Subhas Chandra Bose was born in Cuttack, Odisha.',
    'ओडिशा के कटक में नेताजी सुभाष चंद्र बोस का जन्म हुआ।',
  ),
  HistoryEvent(
    1,
    24,
    1950,
    'The Constituent Assembly adopted Jana Gana Mana as India’s national anthem.',
    'संविधान सभा ने जन गण मन को भारत का राष्ट्रगान अपनाया।',
  ),
  HistoryEvent(
    1,
    25,
    1950,
    'The Election Commission of India was set up. This day is National Voters’ Day.',
    'भारत निर्वाचन आयोग की स्थापना हुई। यह दिन राष्ट्रीय मतदाता दिवस है।',
  ),
  HistoryEvent(
    1,
    26,
    1950,
    'India’s Constitution came into force and India became a republic.',
    'भारत का संविधान लागू हुआ और भारत गणतंत्र बना।',
  ),
  HistoryEvent(
    1,
    28,
    1865,
    'Lala Lajpat Rai, the “Punjab Kesari”, was born.',
    '“पंजाब केसरी” लाला लाजपत राय का जन्म हुआ।',
  ),
  HistoryEvent(
    1,
    30,
    1948,
    'Mahatma Gandhi was shot dead in Delhi. The day is remembered as Martyrs’ Day.',
    'दिल्ली में महात्मा गांधी की गोली मारकर हत्या कर दी गई। इस दिन को शहीद दिवस के रूप में याद किया जाता है।',
  ),
  // February
  HistoryEvent(
    2,
    19,
    1630,
    'Chhatrapati Shivaji Maharaj was born at Shivneri fort.',
    'शिवनेरी क़िले में छत्रपति शिवाजी महाराज का जन्म हुआ।',
  ),
  HistoryEvent(
    2,
    27,
    1931,
    'Chandrashekhar Azad died fighting the police in a park in Allahabad.',
    'इलाहाबाद के एक पार्क में पुलिस से लड़ते हुए चंद्रशेखर आज़ाद शहीद हुए।',
  ),
  HistoryEvent(
    2,
    28,
    1928,
    'C. V. Raman discovered the Raman Effect. We celebrate National Science Day on this date.',
    'सी. वी. रमन ने रमन प्रभाव की खोज की। इस दिन हम राष्ट्रीय विज्ञान दिवस मनाते हैं।',
  ),
  // March
  HistoryEvent(
    3,
    12,
    1930,
    'Gandhi set out from Sabarmati Ashram on the Dandi March against the salt tax.',
    'गांधी जी नमक कर के विरोध में साबरमती आश्रम से दांडी यात्रा पर निकले।',
  ),
  HistoryEvent(
    3,
    23,
    1931,
    'Bhagat Singh, Rajguru and Sukhdev were hanged in Lahore. It is remembered as Shaheed Diwas.',
    'लाहौर में भगत सिंह, राजगुरु और सुखदेव को फाँसी दी गई। इसे शहीद दिवस के रूप में याद किया जाता है।',
  ),
  // April
  HistoryEvent(
    4,
    1,
    1935,
    'The Reserve Bank of India started work.',
    'भारतीय रिज़र्व बैंक ने काम शुरू किया।',
  ),
  HistoryEvent(
    4,
    2,
    2011,
    'India won the Cricket World Cup, beating Sri Lanka in the final in Mumbai.',
    'भारत ने मुंबई में फ़ाइनल में श्रीलंका को हराकर क्रिकेट विश्व कप जीता।',
  ),
  HistoryEvent(
    4,
    6,
    1930,
    'At Dandi, Gandhi picked up salt from the shore and broke the British salt law.',
    'दांडी में गांधी जी ने समुद्र तट से नमक उठाकर अंग्रेज़ों का नमक क़ानून तोड़ा।',
  ),
  HistoryEvent(
    4,
    12,
    1961,
    'Yuri Gagarin of the Soviet Union became the first human to travel into space.',
    'सोवियत संघ के यूरी गागरिन अंतरिक्ष में जाने वाले पहले इंसान बने।',
  ),
  HistoryEvent(
    4,
    13,
    1919,
    'British troops fired on a peaceful crowd at Jallianwala Bagh in Amritsar.',
    'अमृतसर के जलियाँवाला बाग़ में अंग्रेज़ सैनिकों ने शांत भीड़ पर गोलियाँ चलाईं।',
  ),
  HistoryEvent(
    4,
    14,
    1891,
    'Dr B. R. Ambedkar, the main maker of our Constitution, was born in Mhow.',
    'हमारे संविधान के मुख्य निर्माता डॉ. बी. आर. आंबेडकर का जन्म महू में हुआ।',
  ),
  HistoryEvent(
    4,
    19,
    1975,
    'India’s first satellite, Aryabhata, was launched.',
    'भारत का पहला उपग्रह, आर्यभट, छोड़ा गया।',
  ),
  // May
  HistoryEvent(
    5,
    1,
    1960,
    'The states of Maharashtra and Gujarat were formed from Bombay State.',
    'बंबई राज्य से महाराष्ट्र और गुजरात राज्य बने।',
  ),
  HistoryEvent(
    5,
    7,
    1861,
    'Rabindranath Tagore, who wrote our national anthem, was born in Kolkata.',
    'हमारे राष्ट्रगान के रचयिता रवींद्रनाथ टैगोर का जन्म कोलकाता में हुआ।',
  ),
  HistoryEvent(
    5,
    10,
    1857,
    'Soldiers rose against the British at Meerut, starting the great revolt.',
    'मेरठ में सिपाहियों ने अंग्रेज़ों के ख़िलाफ़ विद्रोह किया, और महान विद्रोह शुरू हुआ।',
  ),
  HistoryEvent(
    5,
    11,
    1998,
    'India carried out nuclear tests at Pokhran. The day is National Technology Day.',
    'भारत ने पोखरण में परमाणु परीक्षण किए। यह दिन राष्ट्रीय प्रौद्योगिकी दिवस है।',
  ),
  HistoryEvent(
    5,
    29,
    1953,
    'Tenzing Norgay and Edmund Hillary became the first to stand on top of Mount Everest.',
    'तेनज़िंग नोर्गे और एडमंड हिलेरी माउंट एवरेस्ट की चोटी पर पहुँचने वाले पहले लोग बने।',
  ),
  // June
  HistoryEvent(
    6,
    21,
    2015,
    'The first International Day of Yoga was celebrated around the world.',
    'पहला अंतरराष्ट्रीय योग दिवस दुनिया भर में मनाया गया।',
  ),
  HistoryEvent(
    6,
    25,
    1983,
    'Kapil Dev’s team won India’s first Cricket World Cup at Lord’s in London.',
    'कपिल देव की टीम ने लंदन के लॉर्ड्स में भारत का पहला क्रिकेट विश्व कप जीता।',
  ),
  // July
  HistoryEvent(
    7,
    1,
    2017,
    'GST, one tax for goods and services across India, began.',
    'पूरे भारत में वस्तुओं और सेवाओं पर एक कर, GST, शुरू हुआ।',
  ),
  HistoryEvent(
    7,
    14,
    2023,
    'Chandrayaan-3 was launched from Sriharikota on its way to the Moon.',
    'चंद्रयान-3 श्रीहरिकोटा से चंद्रमा की ओर छोड़ा गया।',
  ),
  HistoryEvent(
    7,
    19,
    1969,
    'Fourteen big private banks were nationalised by the government.',
    'सरकार ने चौदह बड़े निजी बैंकों का राष्ट्रीयकरण किया।',
  ),
  HistoryEvent(
    7,
    20,
    1969,
    'Apollo 11 landed on the Moon; Neil Armstrong became the first person to walk there.',
    'अपोलो 11 चंद्रमा पर उतरा; नील आर्मस्ट्रांग वहाँ चलने वाले पहले इंसान बने।',
  ),
  HistoryEvent(
    7,
    22,
    1947,
    'The Constituent Assembly adopted the tricolour as India’s national flag.',
    'संविधान सभा ने तिरंगे को भारत का राष्ट्रीय ध्वज अपनाया।',
  ),
  HistoryEvent(
    7,
    24,
    1991,
    'A budget with big economic reforms opened up India’s economy.',
    'बड़े आर्थिक सुधारों वाले बजट ने भारत की अर्थव्यवस्था को खोल दिया।',
  ),
  HistoryEvent(
    7,
    26,
    1999,
    'The Kargil War ended in India’s victory. The day is Kargil Vijay Diwas.',
    'कारगिल युद्ध भारत की जीत के साथ ख़त्म हुआ। यह दिन कारगिल विजय दिवस है।',
  ),
  // August
  HistoryEvent(
    8,
    6,
    1945,
    'An atomic bomb was dropped on Hiroshima in Japan, near the end of the Second World War.',
    'दूसरे विश्व युद्ध के अंत के पास जापान के हिरोशिमा पर परमाणु बम गिराया गया।',
  ),
  HistoryEvent(
    8,
    7,
    2021,
    'Neeraj Chopra won Olympic gold in the javelin throw at the Tokyo Olympics.',
    'नीरज चोपड़ा ने टोक्यो ओलंपिक में भाला फेंक में स्वर्ण पदक जीता।',
  ),
  HistoryEvent(
    8,
    8,
    1942,
    'The Quit India Movement was launched in Bombay with the call “Do or Die”.',
    'बंबई में “करो या मरो” के नारे के साथ भारत छोड़ो आंदोलन शुरू हुआ।',
  ),
  HistoryEvent(
    8,
    12,
    1919,
    'Vikram Sarabhai, father of India’s space programme, was born in Ahmedabad.',
    'भारत के अंतरिक्ष कार्यक्रम के जनक विक्रम साराभाई का जन्म अहमदाबाद में हुआ।',
  ),
  HistoryEvent(
    8,
    15,
    1947,
    'India became free from British rule.',
    'भारत अंग्रेज़ी राज से आज़ाद हुआ।',
  ),
  HistoryEvent(
    8,
    23,
    2023,
    'Chandrayaan-3 landed near the Moon’s south pole. The day is National Space Day.',
    'चंद्रयान-3 चंद्रमा के दक्षिणी ध्रुव के पास उतरा। यह दिन राष्ट्रीय अंतरिक्ष दिवस है।',
  ),
  HistoryEvent(
    8,
    29,
    1905,
    'Hockey wizard Dhyan Chand was born. His birthday is National Sports Day.',
    'हॉकी के जादूगर ध्यानचंद का जन्म हुआ। उनका जन्मदिन राष्ट्रीय खेल दिवस है।',
  ),
  // September
  HistoryEvent(
    9,
    5,
    1888,
    'Dr S. Radhakrishnan, teacher and later President, was born. We celebrate Teachers’ Day.',
    'शिक्षक और बाद में राष्ट्रपति बने डॉ. एस. राधाकृष्णन का जन्म हुआ। हम शिक्षक दिवस मनाते हैं।',
  ),
  HistoryEvent(
    9,
    11,
    1893,
    'Swami Vivekananda gave his famous speech in Chicago: “Sisters and Brothers of America”.',
    'स्वामी विवेकानंद ने शिकागो में अपना प्रसिद्ध भाषण दिया: “अमेरिका के बहनो और भाइयो”।',
  ),
  HistoryEvent(
    9,
    14,
    1949,
    'The Constituent Assembly chose Hindi in Devanagari as an official language. It is Hindi Diwas.',
    'संविधान सभा ने देवनागरी में हिन्दी को राजभाषा चुना। यह हिन्दी दिवस है।',
  ),
  HistoryEvent(
    9,
    15,
    1861,
    'Engineer M. Visvesvaraya was born. India celebrates Engineers’ Day.',
    'इंजीनियर एम. विश्वेश्वरैया का जन्म हुआ। भारत अभियंता दिवस मनाता है।',
  ),
  HistoryEvent(
    9,
    24,
    2014,
    'Mangalyaan reached Mars orbit, making India the first to succeed on its first try.',
    'मंगलयान मंगल की कक्षा में पहुँचा, और भारत पहली ही कोशिश में सफल होने वाला पहला देश बना।',
  ),
  // October
  HistoryEvent(
    10,
    2,
    1869,
    'Mahatma Gandhi was born in Porbandar, Gujarat.',
    'गुजरात के पोरबंदर में महात्मा गांधी का जन्म हुआ।',
  ),
  HistoryEvent(
    10,
    4,
    1957,
    'The Soviet Union launched Sputnik 1, the world’s first artificial satellite.',
    'सोवियत संघ ने दुनिया का पहला कृत्रिम उपग्रह, स्पुतनिक 1, छोड़ा।',
  ),
  HistoryEvent(
    10,
    8,
    1932,
    'The Indian Air Force was set up. The day is Air Force Day.',
    'भारतीय वायु सेना की स्थापना हुई। यह दिन वायु सेना दिवस है।',
  ),
  HistoryEvent(
    10,
    15,
    1931,
    'Dr A. P. J. Abdul Kalam, the Missile Man of India, was born in Rameswaram.',
    'भारत के मिसाइल मैन डॉ. ए. पी. जे. अब्दुल कलाम का जन्म रामेश्वरम में हुआ।',
  ),
  HistoryEvent(
    10,
    22,
    2008,
    'Chandrayaan-1, India’s first mission to the Moon, was launched.',
    'भारत का पहला चंद्र मिशन, चंद्रयान-1, छोड़ा गया।',
  ),
  HistoryEvent(
    10,
    24,
    1945,
    'The United Nations came into being. The day is UN Day.',
    'संयुक्त राष्ट्र अस्तित्व में आया। यह दिन संयुक्त राष्ट्र दिवस है।',
  ),
  HistoryEvent(
    10,
    31,
    1875,
    'Sardar Vallabhbhai Patel was born. His birthday is National Unity Day.',
    'सरदार वल्लभभाई पटेल का जन्म हुआ। उनका जन्मदिन राष्ट्रीय एकता दिवस है।',
  ),
  // November
  HistoryEvent(
    11,
    1,
    1956,
    'States were redrawn by language; Kerala and several other states were formed.',
    'राज्यों को भाषा के आधार पर नए सिरे से बनाया गया; केरल और कई दूसरे राज्य बने।',
  ),
  HistoryEvent(
    11,
    9,
    1989,
    'The Berlin Wall, which divided the city of Berlin, was opened and soon torn down.',
    'बर्लिन शहर को बाँटने वाली बर्लिन की दीवार खोल दी गई और जल्द ही गिरा दी गई।',
  ),
  HistoryEvent(
    11,
    11,
    1888,
    'Maulana Abul Kalam Azad, India’s first Education Minister, was born. It is National Education Day.',
    'भारत के पहले शिक्षा मंत्री मौलाना अबुल कलाम आज़ाद का जन्म हुआ। यह राष्ट्रीय शिक्षा दिवस है।',
  ),
  HistoryEvent(
    11,
    14,
    1889,
    'Jawaharlal Nehru, India’s first Prime Minister, was born. We celebrate Children’s Day.',
    'भारत के पहले प्रधानमंत्री जवाहरलाल नेहरू का जन्म हुआ। हम बाल दिवस मनाते हैं।',
  ),
  HistoryEvent(
    11,
    26,
    1949,
    'The Constituent Assembly adopted the Constitution. The day is Constitution Day.',
    'संविधान सभा ने संविधान को अपनाया। यह दिन संविधान दिवस है।',
  ),
  // December
  HistoryEvent(
    12,
    4,
    1971,
    'The Indian Navy struck Karachi harbour in Operation Trident. We celebrate Navy Day.',
    'ऑपरेशन ट्राइडेंट में भारतीय नौसेना ने कराची बंदरगाह पर हमला किया। हम नौसेना दिवस मनाते हैं।',
  ),
  HistoryEvent(
    12,
    10,
    1948,
    'The United Nations adopted the Universal Declaration of Human Rights.',
    'संयुक्त राष्ट्र ने मानव अधिकारों की सार्वभौम घोषणा को अपनाया।',
  ),
  HistoryEvent(
    12,
    16,
    1971,
    'Pakistan’s army surrendered in Dhaka and Bangladesh was born. India marks Vijay Diwas.',
    'ढाका में पाकिस्तानी सेना ने आत्मसमर्पण किया और बांग्लादेश बना। भारत विजय दिवस मनाता है।',
  ),
  HistoryEvent(
    12,
    17,
    1903,
    'The Wright brothers made the first powered aeroplane flight in the USA.',
    'राइट बंधुओं ने अमेरिका में इंजन वाले हवाई जहाज़ की पहली उड़ान भरी।',
  ),
  HistoryEvent(
    12,
    19,
    1961,
    'Goa was freed from Portuguese rule and became part of India.',
    'गोवा पुर्तगाली शासन से आज़ाद होकर भारत का हिस्सा बना।',
  ),
  HistoryEvent(
    12,
    22,
    1887,
    'Maths genius Srinivasa Ramanujan was born. It is National Mathematics Day.',
    'गणित के जीनियस श्रीनिवास रामानुजन का जन्म हुआ। यह राष्ट्रीय गणित दिवस है।',
  ),
  HistoryEvent(
    12,
    23,
    1902,
    'Former Prime Minister Chaudhary Charan Singh was born. It is Kisan Diwas, Farmers’ Day.',
    'पूर्व प्रधानमंत्री चौधरी चरण सिंह का जन्म हुआ। यह किसान दिवस है।',
  ),
  HistoryEvent(
    12,
    28,
    1885,
    'The Indian National Congress held its first meeting in Bombay.',
    'भारतीय राष्ट्रीय कांग्रेस की पहली बैठक बंबई में हुई।',
  ),
];
