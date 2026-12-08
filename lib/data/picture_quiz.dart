// Picture quiz questions. Made by a script from the Wikimedia Commons
// photos in assets/pictures/ (each photo's credit and licence is kept
// with its question and shown under the picture).

import 'dart:math';

import '../l10n/language.dart';
import 'daily_quiz.dart';
import 'quiz_questions.dart';

/// One picture and its question in English and Hindi. The right answer
/// is always the FIRST option here; the quiz shuffles them.
class PicturePuzzle {
  const PicturePuzzle({
    required this.key,
    required this.credit,
    required this.question,
    required this.options,
    required this.explanation,
    required this.questionHi,
    required this.optionsHi,
    required this.explanationHi,
  });
  final String key;
  final String credit;
  final String question;
  final List<String> options;
  final String explanation;
  final String questionHi;
  final List<String> optionsHi;
  final String explanationHi;

  String get image => 'assets/pictures/$key.jpg';

  /// The question in the app's language (right answer first).
  QuizQuestion toQuestion(String topic) => QuizQuestion(
    topic: topic,
    question: Language.isHindi ? questionHi : question,
    options: Language.isHindi ? optionsHi : options,
    correctIndex: 0,
    explanation: Language.isHindi ? explanationHi : explanation,
    image: image,
    imageCredit: credit,
  );
}

/// A group of picture questions (one card on the Pictures screen).
class PictureSet {
  const PictureSet({
    required this.id,
    required this.title,
    required this.titleHi,
    required this.emoji,
    required this.puzzles,
  });
  final String id;
  final String title;
  final String titleHi;
  final String emoji;
  final List<PicturePuzzle> puzzles;

  String get name => Language.isHindi ? titleHi : title;

  /// The first picture, shown on the set's card.
  String get cover => puzzles.first.image;

  /// The questions in a new order, with the answers shuffled.
  List<QuizQuestion> quiz([Random? random]) {
    final r = random ?? Random();
    final list = [for (final p in puzzles) p.toQuestion(title)]..shuffle(r);
    return [for (final q in list) shuffleAnswers(q, r)];
  }
}

const pictureSets = <PictureSet>[
  PictureSet(
    id: 'monuments',
    title: 'Monuments of India',
    titleHi: 'भारत के स्मारक',
    emoji: '🕌',
    puzzles: [
      PicturePuzzle(
        key: 'taj_mahal',
        credit: 'Photo: Yann; edited by King of Hearts, CC BY-SA 4.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'Taj Mahal',
          'Humayun\'s Tomb',
          'Bibi Ka Maqbara',
          'Jama Masjid',
        ],
        explanation: 'The Taj Mahal in Agra was built by Shah Jahan in memory of his wife Mumtaz Mahal. It is made of white marble.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'ताजमहल',
          'हुमायूँ का मक़बरा',
          'बीबी का मक़बरा',
          'जामा मस्जिद',
        ],
        explanationHi: 'आगरा का ताजमहल शाहजहाँ ने अपनी पत्नी मुमताज़ महल की याद में बनवाया था। यह सफ़ेद संगमरमर से बना है।',
      ),
      PicturePuzzle(
        key: 'india_gate',
        credit: 'Photo: Nikhilb239, CC BY-SA 4.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'India Gate',
          'Gateway of India',
          'Buland Darwaza',
          'Rumi Darwaza',
        ],
        explanation: 'India Gate in New Delhi is a war memorial for Indian soldiers who died in the First World War.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'इंडिया गेट',
          'गेटवे ऑफ़ इंडिया',
          'बुलंद दरवाज़ा',
          'रूमी दरवाज़ा',
        ],
        explanationHi: 'नई दिल्ली का इंडिया गेट पहले विश्व युद्ध में शहीद हुए भारतीय सैनिकों की याद में बना युद्ध स्मारक है।',
      ),
      PicturePuzzle(
        key: 'gateway_of_india',
        credit: 'Photo: Mayur Jha, CC BY-SA 3.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'Gateway of India',
          'India Gate',
          'Buland Darwaza',
          'Victoria Memorial',
        ],
        explanation: 'The Gateway of India stands by the sea in Mumbai. It was built to mark the visit of King George V in 1911.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'गेटवे ऑफ़ इंडिया',
          'इंडिया गेट',
          'बुलंद दरवाज़ा',
          'विक्टोरिया मेमोरियल',
        ],
        explanationHi: 'गेटवे ऑफ़ इंडिया मुंबई में समुद्र के किनारे है। इसे 1911 में राजा जॉर्ज पंचम के आने की याद में बनाया गया।',
      ),
      PicturePuzzle(
        key: 'charminar',
        credit: 'Photo: DidierTais, CC BY-SA 3.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: ['Charminar', 'Qutub Minar', 'Gol Gumbaz', 'Hawa Mahal'],
        explanation: 'The Charminar in Hyderabad has four tall minarets. Muhammad Quli Qutb Shah built it in 1591.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: ['चारमीनार', 'क़ुतुब मीनार', 'गोल गुंबज़', 'हवा महल'],
        explanationHi: 'हैदराबाद की चारमीनार में चार ऊँची मीनारें हैं। इसे मुहम्मद क़ुली क़ुतुब शाह ने 1591 में बनवाया।',
      ),
      PicturePuzzle(
        key: 'hawa_mahal',
        credit: 'Photo: Chainwit., CC BY-SA 4.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'Hawa Mahal',
          'City Palace, Udaipur',
          'Amer Fort',
          'Jal Mahal',
        ],
        explanation: 'The Hawa Mahal or \'Palace of Winds\' in Jaipur has hundreds of small windows so royal women could watch the street.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: ['हवा महल', 'सिटी पैलेस, उदयपुर', 'आमेर क़िला', 'जल महल'],
        explanationHi: 'जयपुर के हवा महल में सैकड़ों छोटी खिड़कियाँ हैं, ताकि रानियाँ बाहर सड़क देख सकें।',
      ),
      PicturePuzzle(
        key: 'konark',
        credit: 'Photo: Joydeep, CC BY-SA 4.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'Konark Sun Temple',
          'Meenakshi Temple',
          'Khajuraho temples',
          'Brihadeeswara Temple',
        ],
        explanation: 'The Sun Temple at Konark in Odisha is shaped like a huge chariot with carved stone wheels. It is a World Heritage Site.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'कोणार्क सूर्य मंदिर',
          'मीनाक्षी मंदिर',
          'खजुराहो के मंदिर',
          'बृहदेश्वर मंदिर',
        ],
        explanationHi: 'ओडिशा का कोणार्क सूर्य मंदिर एक बड़े रथ जैसा है, जिसके पत्थर के पहिए नक़्क़ाशीदार हैं। यह विश्व धरोहर है।',
      ),
      PicturePuzzle(
        key: 'golden_temple',
        credit: 'Photo: Oleg Yunakov, CC BY-SA 3.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'Golden Temple (Harmandir Sahib)',
          'Akshardham',
          'Lotus Temple',
          'Somnath Temple',
        ],
        explanation: 'The Golden Temple or Harmandir Sahib in Amritsar is the holiest gurdwara of the Sikhs. It stands in a sacred pool.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'स्वर्ण मंदिर (हरमंदिर साहिब)',
          'अक्षरधाम',
          'लोटस टेम्पल',
          'सोमनाथ मंदिर',
        ],
        explanationHi: 'अमृतसर का स्वर्ण मंदिर या हरमंदिर साहिब सिखों का सबसे पवित्र गुरुद्वारा है। यह एक पवित्र सरोवर के बीच है।',
      ),
      PicturePuzzle(
        key: 'victoria_memorial',
        credit: 'Photo: Subhrajyoti07, CC BY-SA 4.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'Victoria Memorial',
          'Rashtrapati Bhavan',
          'Mysore Palace',
          'Taj Mahal',
        ],
        explanation: 'The Victoria Memorial in Kolkata is a large white marble hall built in memory of Queen Victoria. Today it is a museum.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'विक्टोरिया मेमोरियल',
          'राष्ट्रपति भवन',
          'मैसूर पैलेस',
          'ताजमहल',
        ],
        explanationHi: 'कोलकाता का विक्टोरिया मेमोरियल रानी विक्टोरिया की याद में बना सफ़ेद संगमरमर का भवन है। आज यह संग्रहालय है।',
      ),
      PicturePuzzle(
        key: 'statue_of_unity',
        credit: 'Photo: Snehrashmi, CC BY-SA 4.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'Statue of Unity',
          'Statue of Equality',
          'Thiruvalluvar Statue',
          'Statue of Liberty',
        ],
        explanation: 'The Statue of Unity in Gujarat shows Sardar Vallabhbhai Patel. At 182 metres, it is the tallest statue in the world.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'स्टैच्यू ऑफ़ यूनिटी',
          'स्टैच्यू ऑफ़ इक्वैलिटी',
          'तिरुवल्लुवर प्रतिमा',
          'स्टैच्यू ऑफ़ लिबर्टी',
        ],
        explanationHi: 'गुजरात की स्टैच्यू ऑफ़ यूनिटी सरदार वल्लभभाई पटेल की प्रतिमा है। 182 मीटर ऊँची यह दुनिया की सबसे ऊँची प्रतिमा है।',
      ),
      PicturePuzzle(
        key: 'sanchi_stupa',
        credit: 'Photo: Bernard Gagnon, CC BY-SA 3.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'Sanchi Stupa',
          'Mahabodhi Temple',
          'Dhamek Stupa',
          'Ajanta Caves',
        ],
        explanation: 'The Great Stupa at Sanchi in Madhya Pradesh was first built in the time of Emperor Ashoka. It is a Buddhist monument.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'साँची स्तूप',
          'महाबोधि मंदिर',
          'धमेख स्तूप',
          'अजंता की गुफाएँ',
        ],
        explanationHi: 'मध्य प्रदेश का साँची का महान स्तूप सबसे पहले सम्राट अशोक के समय बना था। यह बौद्ध स्मारक है।',
      ),
    ],
  ),
  PictureSet(
    id: 'world',
    title: 'World landmarks',
    titleHi: 'दुनिया की प्रसिद्ध जगहें',
    emoji: '🗼',
    puzzles: [
      PicturePuzzle(
        key: 'eiffel_tower',
        credit: 'Photo: Benh LIEU SONG, Public domain, Wikimedia Commons',
        question: 'Which famous landmark is this?',
        options: ['Eiffel Tower', 'Tokyo Tower', 'CN Tower', 'Big Ben'],
        explanation: 'The Eiffel Tower is an iron tower in Paris, France. It was built for a world fair in 1889.',
        questionHi: 'यह कौन-सी प्रसिद्ध जगह है?',
        optionsHi: ['एफ़िल टॉवर', 'टोक्यो टॉवर', 'सीएन टॉवर', 'बिग बेन'],
        explanationHi: 'एफ़िल टॉवर फ़्रांस के पेरिस में लोहे का टॉवर है। इसे 1889 के एक विश्व मेले के लिए बनाया गया था।',
      ),
      PicturePuzzle(
        key: 'statue_of_liberty',
        credit: 'Photo: Don Ramey Logan, CC BY 4.0, Wikimedia Commons',
        question: 'Which famous landmark is this?',
        options: [
          'Statue of Liberty',
          'Christ the Redeemer',
          'Statue of Unity',
          'The Motherland Calls',
        ],
        explanation: 'The Statue of Liberty stands in New York, USA. France gave it to the United States as a gift in 1886.',
        questionHi: 'यह कौन-सी प्रसिद्ध जगह है?',
        optionsHi: [
          'स्टैच्यू ऑफ़ लिबर्टी',
          'क्राइस्ट द रिडीमर',
          'स्टैच्यू ऑफ़ यूनिटी',
          'द मदरलैंड कॉल्स',
        ],
        explanationHi: 'स्टैच्यू ऑफ़ लिबर्टी अमेरिका के न्यूयॉर्क में है। फ़्रांस ने इसे 1886 में अमेरिका को उपहार में दिया था।',
      ),
      PicturePuzzle(
        key: 'colosseum',
        credit: 'Photo: Diliff, CC BY-SA 2.5, Wikimedia Commons',
        question: 'Which famous landmark is this?',
        options: [
          'Colosseum',
          'Parthenon',
          'Leaning Tower of Pisa',
          'Acropolis',
        ],
        explanation: 'The Colosseum in Rome, Italy, is a huge ancient arena where crowds watched games and contests.',
        questionHi: 'यह कौन-सी प्रसिद्ध जगह है?',
        optionsHi: ['कोलोसियम', 'पार्थेनन', 'पीसा की झुकी मीनार', 'एक्रोपोलिस'],
        explanationHi: 'इटली के रोम का कोलोसियम एक विशाल प्राचीन अखाड़ा है, जहाँ भीड़ खेल और मुक़ाबले देखती थी।',
      ),
    ],
  ),
];
