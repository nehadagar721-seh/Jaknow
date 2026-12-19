import 'dart:math' as math;

import '../l10n/language.dart';
import 'daily_quiz.dart';

/// One language's words for a paheli (riddle).
class PaheliText {
  const PaheliText({
    required this.riddle,
    required this.hint,
    required this.answer,
    required this.wrong,
    required this.fact,
  });

  /// The rhyming riddle (lines split by \n).
  final String riddle;
  final String hint;
  final String answer;

  /// Three wrong answers shown with the right one.
  final List<String> wrong;

  /// A real fact Boojho tells after the answer.
  final String fact;
}

/// 🧩 A paheli: a rhyming riddle with 4 answers to pick from.
/// The riddle is shown in Hindi (with the English meaning under it), or in
/// English when the app is in English and there's no Hindi wanted.
class Paheli {
  const Paheli({
    required this.id,
    required this.emoji,
    required this.en,
    required this.hi,
  });

  final String id;
  final String emoji;
  final PaheliText en;
  final PaheliText hi;

  /// The words in the app's language.
  PaheliText get text => Language.isHindi ? hi : en;
}

/// Points: 20 for a right answer, 10 if the hint was used, 0 if wrong.
int paheliPoints({required bool right, required bool usedHint}) =>
    !right ? 0 : (usedHint ? 10 : 20);

/// How many GK pahelis come first, and how many more after "More pahelis".
const int paheliGkCount = 3;
const int paheliMoreCount = 7;

int _dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// Picks [count] pahelis for one India day from [pool]: the same all day,
/// walking through a fixed mixed-up order so none repeats until all are shown.
List<Paheli> _forDay(List<Paheli> pool, int count, int seed, DateTime? day) {
  final date = day ?? indiaToday();
  final order = [for (var i = 0; i < pool.length; i++) i]
    ..shuffle(math.Random(seed));
  final start = _dayNumber(date) * count;
  return [
    for (var i = 0; i < count; i++) pool[order[(start + i) % pool.length]],
  ];
}

/// Today's 3 GK pahelis (India day).
List<Paheli> gkPahelisFor([DateTime? day]) =>
    _forDay(gkPahelis, paheliGkCount, 20261219, day);

/// Today's 7 everyday pahelis for "More pahelis".
List<Paheli> morePahelisFor([DateTime? day]) =>
    _forDay(everydayPahelis, paheliMoreCount, 19122026, day);

/// [count] random everyday pahelis, leaving out the ids in [exclude]
/// (when too few are left, it starts again from the whole pool).
List<Paheli> randomEverydayPahelis({
  int count = paheliMoreCount,
  Set<String> exclude = const {},
  math.Random? random,
}) {
  var pool = everydayPahelis.where((p) => !exclude.contains(p.id)).toList();
  if (pool.length < count) pool = [...everydayPahelis];
  pool.shuffle(random ?? math.Random());
  return pool.take(count).toList();
}

/// GK pahelis: the answers are things from our lessons (symbols, places,
/// people, science). Written for JaKnow in our own words.
const List<Paheli> gkPahelis = [
  Paheli(
    id: 'flag',
    emoji: '🇮🇳',
    en: PaheliText(
      riddle: 'Saffron, white and green I wear,\na blue wheel in the middle there.\nI fly up high with pride and grace,\nwhat is my name? Say it, ace!',
      hint: 'My wheel has 24 spokes.',
      answer: 'The Tiranga (national flag)',
      wrong: ['The Ashoka Pillar', 'India Gate', 'Parliament House'],
      fact: 'The blue Ashoka Chakra has 24 spokes, and the flag was adopted on 22 July 1947.',
    ),
    hi: PaheliText(
      riddle: 'केसरिया, सफ़ेद और हरा,\nबीच में नीला चक्र जड़ा।\nआसमान में शान से लहराऊँ,\nबताओ मैं कौन कहलाऊँ?',
      hint: 'मेरे चक्र में 24 तीलियाँ हैं।',
      answer: 'तिरंगा',
      wrong: ['अशोक स्तंभ', 'इंडिया गेट', 'संसद भवन'],
      fact: 'नीले अशोक चक्र में 24 तीलियाँ हैं, और तिरंगा 22 जुलाई 1947 को अपनाया गया।',
    ),
  ),
  Paheli(
    id: 'peacock',
    emoji: '🦚',
    en: PaheliText(
      riddle: 'A crown on my head, my feathers bright,\nI dance when clouds roar with all my might.\nThe country’s bird, that’s what I am,\nnow tell me quick, who am I, ma’am?',
      hint: 'My feathers have “eyes” on them.',
      answer: 'The peacock',
      wrong: ['The parrot', 'The pigeon', 'The swan'],
      fact: 'The peacock became India’s national bird in 1963.',
    ),
    hi: PaheliText(
      riddle: 'सिर पर कलगी, पंखों में रंग,\nबादल गरजें तो नाचूँ संग।\nदेश का पक्षी मुझे कहें,\nबोलो मेरा नाम झटपट!',
      hint: 'मेरे पंखों पर "आँखें" बनी होती हैं।',
      answer: 'मोर',
      wrong: ['तोता', 'कबूतर', 'हंस'],
      fact: 'मोर 1963 में भारत का राष्ट्रीय पक्षी बना।',
    ),
  ),
  Paheli(
    id: 'ganga',
    emoji: '🌊',
    en: PaheliText(
      riddle: 'I have no feet, yet on I go,\nto meet the sea I gently flow.\nFrom Gangotri I start my way,\nwho am I? Come on, say!',
      hint: 'Varanasi stands on my bank.',
      answer: 'The Ganga',
      wrong: ['The Yamuna', 'The Narmada', 'The Godavari'],
      fact: 'The Ganga is India’s longest river and flows into the Bay of Bengal.',
    ),
    hi: PaheliText(
      riddle: 'बिना पैरों के चलती हूँ,\nसागर में जाकर मिलती हूँ।\nगंगोत्री से निकली हूँ मैं,\nबोलो कौन हूँ मैं?',
      hint: 'मेरे किनारे पर वाराणसी बसा है।',
      answer: 'गंगा',
      wrong: ['यमुना', 'नर्मदा', 'गोदावरी'],
      fact: 'गंगा भारत की सबसे लंबी नदी है और बंगाल की खाड़ी में मिलती है।',
    ),
  ),
  Paheli(
    id: 'chandrayaan3',
    emoji: '🌙',
    en: PaheliText(
      riddle: 'I flew to Uncle Moon’s home,\nnear his south pole I chose to roam.\nIn 2023 I made history,\nwhat’s my name? Solve the mystery!',
      hint: 'My lander was called Vikram.',
      answer: 'Chandrayaan-3',
      wrong: ['Mangalyaan', 'Aditya-L1', 'Gaganyaan'],
      fact: 'Chandrayaan-3 landed near the Moon’s south pole on 23 August 2023. That day is now National Space Day.',
    ),
    hi: PaheliText(
      riddle: 'चंदा मामा के घर गया,\nदक्षिणी ध्रुव पर उतर गया।\n2023 में इतिहास रचा,\nबोलो मेरा नाम क्या?',
      hint: 'मेरे लैंडर का नाम विक्रम था।',
      answer: 'चंद्रयान-3',
      wrong: ['मंगलयान', 'आदित्य-L1', 'गगनयान'],
      fact: 'चंद्रयान-3 23 अगस्त 2023 को चाँद के दक्षिणी ध्रुव के पास उतरा। अब यह दिन राष्ट्रीय अंतरिक्ष दिवस है।',
    ),
  ),
  Paheli(
    id: 'tiger',
    emoji: '🐅',
    en: PaheliText(
      riddle: 'A yellow coat with stripes of black,\nthe forest knows when I am back.\nThe nation’s animal, that is me,\nwhat is my name? Let’s see!',
      hint: 'A project to save me began in 1973.',
      answer: 'The tiger',
      wrong: ['The lion', 'The elephant', 'The cheetah'],
      fact: 'The tiger is India’s national animal. About three-quarters of the world’s wild tigers live in India.',
    ),
    hi: PaheliText(
      riddle: 'पीली देह पर काली धारी,\nजंगल में मेरी धाक है भारी।\nदेश का पशु कहलाता हूँ,\nबोलो किस नाम से जाना जाता हूँ?',
      hint: 'मुझे बचाने के लिए 1973 में एक प्रोजेक्ट शुरू हुआ।',
      answer: 'बाघ',
      wrong: ['शेर', 'हाथी', 'चीता'],
      fact: 'बाघ भारत का राष्ट्रीय पशु है। दुनिया के लगभग तीन-चौथाई जंगली बाघ भारत में रहते हैं।',
    ),
  ),
  Paheli(
    id: 'lotus',
    emoji: '🪷',
    en: PaheliText(
      riddle: 'I bloom in mud, yet I stay clean,\nthe prettiest flower you have seen.\nThe nation’s flower, that is me,\nsay my name correctly!',
      hint: 'I bloom in ponds.',
      answer: 'The lotus',
      wrong: ['The rose', 'The marigold', 'The sunflower'],
      fact: 'The lotus is India’s national flower. Water rolls off its leaves instead of soaking in.',
    ),
    hi: PaheliText(
      riddle: 'कीचड़ में खिलता हूँ मैं,\nफिर भी रहता साफ़ हूँ मैं।\nदेश का फूल मुझे कहें,\nबोलो मेरा नाम सही-सही!',
      hint: 'मैं तालाब में खिलता हूँ।',
      answer: 'कमल',
      wrong: ['गुलाब', 'गेंदा', 'सूरजमुखी'],
      fact: 'कमल भारत का राष्ट्रीय फूल है। इसकी पत्तियों पर पानी टिकता नहीं, फिसल जाता है।',
    ),
  ),
  Paheli(
    id: 'taj',
    emoji: '🕌',
    en: PaheliText(
      riddle: 'A crown of marble, pure and white,\nby the Yamuna I shine so bright.\nShah Jahan built me with love and care,\nwho am I, standing there?',
      hint: 'I am in Agra.',
      answer: 'The Taj Mahal',
      wrong: ['The Red Fort', 'The Qutub Minar', 'Humayun’s Tomb'],
      fact: 'Shah Jahan built the Taj Mahal in memory of Mumtaz Mahal. It is one of the New Seven Wonders of the World.',
    ),
    hi: PaheliText(
      riddle: 'सफ़ेद संगमरमर का मैं ताज,\nयमुना किनारे मेरा राज।\nशाहजहाँ ने याद में बनवाया,\nबोलो किसका नाम आया?',
      hint: 'मैं आगरा में हूँ।',
      answer: 'ताजमहल',
      wrong: ['लाल क़िला', 'क़ुतुब मीनार', 'हुमायूँ का मक़बरा'],
      fact: 'शाहजहाँ ने ताजमहल मुमताज़ महल की याद में बनवाया। यह विश्व के नए सात अजूबों में से एक है।',
    ),
  ),
  Paheli(
    id: 'constitution',
    emoji: '📜',
    en: PaheliText(
      riddle: 'The longest written book of rules,\nI guide the country, courts and schools.\nOn 26 January 1950 I came alive,\nwhat am I? Take a dive!',
      hint: 'Dr B.R. Ambedkar played a big part in writing me.',
      answer: 'The Constitution of India',
      wrong: ['The national anthem', 'Parliament', 'The Supreme Court'],
      fact: 'India’s Constitution is the longest written constitution in the world.',
    ),
    hi: PaheliText(
      riddle: 'सबसे लंबा लिखा दस्तावेज़,\nदेश चलाऊँ मैं हर रोज़।\n26 जनवरी 1950 को लागू हुआ,\nबोलो मेरा नाम क्या हुआ?',
      hint: 'डॉ. बी.आर. आंबेडकर ने मुझे बनाने में बड़ी भूमिका निभाई।',
      answer: 'भारत का संविधान',
      wrong: ['राष्ट्रगान', 'संसद', 'सुप्रीम कोर्ट'],
      fact: 'भारत का संविधान दुनिया का सबसे लंबा लिखित संविधान है।',
    ),
  ),
  Paheli(
    id: 'anthem',
    emoji: '🎶',
    en: PaheliText(
      riddle: 'In 52 seconds I am sung,\neveryone stands, old and young.\nFrom Tagore’s pen I came to be,\nwhich song am I? Tell me!',
      hint: 'My words were written in Bangla.',
      answer: 'Jana Gana Mana',
      wrong: [
        'Vande Mataram',
        'Saare Jahan Se Achha',
        'Aye Mere Watan Ke Logon',
      ],
      fact: 'Jana Gana Mana was adopted as the national anthem on 24 January 1950.',
    ),
    hi: PaheliText(
      riddle: '52 सेकंड में गाया जाऊँ,\nसबको सावधान खड़ा करवाऊँ।\nटैगोर की कलम से आया,\nबोलो कौन-सा गीत कहलाया?',
      hint: 'मेरे शब्द बांग्ला में लिखे गए थे।',
      answer: 'जन गण मन',
      wrong: ['वंदे मातरम्', 'सारे जहाँ से अच्छा', 'ऐ मेरे वतन के लोगों'],
      fact: 'जन गण मन 24 जनवरी 1950 को राष्ट्रगान के रूप में अपनाया गया।',
    ),
  ),
  Paheli(
    id: 'himalaya',
    emoji: '🏔️',
    en: PaheliText(
      riddle: 'A crown of snow upon my head,\nI guard the north, it is often said.\nThe tallest peak is mine to keep,\nwho am I, so high and steep?',
      hint: 'Mount Everest is part of me.',
      answer: 'The Himalayas',
      wrong: ['The Aravallis', 'The Vindhyas', 'The Western Ghats'],
      fact: 'The Himalayas have the world’s highest peak, Mount Everest (8,849 m).',
    ),
    hi: PaheliText(
      riddle: 'सिर पर बर्फ़ का मुकुट सजाऊँ,\nउत्तर में पहरा मैं लगाऊँ।\nसबसे ऊँची चोटी मेरी,\nबोलो कौन हूँ मैं प्रहरी?',
      hint: 'माउंट एवरेस्ट मेरा हिस्सा है।',
      answer: 'हिमालय',
      wrong: ['अरावली', 'विंध्य', 'पश्चिमी घाट'],
      fact:
          'हिमालय में दुनिया की सबसे ऊँची चोटी माउंट एवरेस्ट (8,849 मीटर) है।',
    ),
  ),
  Paheli(
    id: 'monsoon',
    emoji: '🌧️',
    en: PaheliText(
      riddle: 'In June I come and soak the land,\nthe farmers smile and clap their hands.\nFrom Kerala my journey starts,\nwhat am I? Use your smarts!',
      hint: 'I reach Kerala around 1 June.',
      answer: 'The monsoon',
      wrong: ['A dust storm', 'The loo (hot wind)', 'Fog'],
      fact: 'The south-west monsoon brings about three-quarters of India’s rain in a year.',
    ),
    hi: PaheliText(
      riddle: 'जून में आऊँ, खेत भिगाऊँ,\nकिसानों के चेहरे खिलाऊँ।\nकेरल से मेरा सफ़र शुरू,\nबोलो मैं हूँ कौन, गुरु?',
      hint: 'मैं लगभग 1 जून को केरल पहुँचता हूँ।',
      answer: 'मानसून',
      wrong: ['आँधी', 'लू', 'कोहरा'],
      fact: 'दक्षिण-पश्चिम मानसून भारत की साल भर की लगभग तीन-चौथाई बारिश लाता है।',
    ),
  ),
  Paheli(
    id: 'parliament',
    emoji: '🏛️',
    en: PaheliText(
      riddle: 'Two houses together make me whole,\nLok Sabha and Rajya Sabha play their role.\nThe country’s laws are made in me,\nwhat am I? Can you see?',
      hint: 'My new building opened in 2023.',
      answer: 'Parliament',
      wrong: [
        'The Supreme Court',
        'Rashtrapati Bhavan',
        'The Election Commission',
      ],
      fact: 'The new Parliament building opened on 28 May 2023.',
    ),
    hi: PaheliText(
      riddle: 'दो सदन मिलकर मुझे बनाएँ,\nलोकसभा, राज्यसभा कहलाएँ।\nदेश के क़ानून यहाँ बनते,\nबोलो मुझको क्या हैं कहते?',
      hint: 'मेरी नई इमारत 2023 में खुली।',
      answer: 'संसद',
      wrong: ['सुप्रीम कोर्ट', 'राष्ट्रपति भवन', 'चुनाव आयोग'],
      fact: 'संसद की नई इमारत 28 मई 2023 को खुली।',
    ),
  ),
  Paheli(
    id: 'evm',
    emoji: '🗳️',
    en: PaheliText(
      riddle: 'Press my button, I go “beep”,\nyour vote is counted, safe to keep.\nI made the paper slips old news,\nwhat am I? Here’s your cue!',
      hint: 'You find me at a polling booth.',
      answer: 'The EVM (voting machine)',
      wrong: ['A calculator', 'An ATM', 'A ballot box'],
      fact: 'EVMs were first used in Kerala in 1982, and in every Lok Sabha seat since 2004.',
    ),
    hi: PaheliText(
      riddle: 'बटन दबाओ, "बीप" सुनाऊँ,\nतुम्हारा वोट गिनती में लाऊँ।\nकाग़ज़ की पर्ची को किया पुराना,\nबोलो मुझे क्या है बुलाना?',
      hint: 'चुनाव में बूथ पर मिलती हूँ।',
      answer: 'EVM (वोटिंग मशीन)',
      wrong: ['कैलकुलेटर', 'ATM', 'मतपेटी'],
      fact: 'EVM पहली बार 1982 में केरल में इस्तेमाल हुई, और 2004 से लोकसभा की सभी सीटों पर।',
    ),
  ),
  Paheli(
    id: 'gandhi',
    emoji: '👓',
    en: PaheliText(
      riddle: 'A stick, round glasses, a simple dhoti,\ntruth and non-violence, that was me.\nTo Dandi I walked to make some salt,\nwho was I? Don’t halt!',
      hint: 'People call me Bapu.',
      answer: 'Mahatma Gandhi',
      wrong: ['Jawaharlal Nehru', 'Subhas Chandra Bose', 'Bhagat Singh'],
      fact: 'Gandhi’s birthday, 2 October, is also the International Day of Non-Violence.',
    ),
    hi: PaheliText(
      riddle: 'लाठी, चश्मा, धोती प्यारी,\nसत्य-अहिंसा की बात न्यारी।\nनमक के लिए दांडी चला,\nबोलो कौन था वह भला?',
      hint: 'लोग मुझे बापू कहते हैं।',
      answer: 'महात्मा गांधी',
      wrong: ['जवाहरलाल नेहरू', 'सुभाष चंद्र बोस', 'भगत सिंह'],
      fact: 'गांधीजी का जन्मदिन, 2 अक्टूबर, अंतरराष्ट्रीय अहिंसा दिवस भी है।',
    ),
  ),
  Paheli(
    id: 'emblem',
    emoji: '🦁',
    en: PaheliText(
      riddle: 'Four lions sit back to back,\nfrom Sarnath they brought me back.\nOn every government seal I stand,\nwhat am I in this land?',
      hint: '“Satyameva Jayate” is written below me.',
      answer: 'The national emblem (Ashoka’s lion capital)',
      wrong: ['The Tiranga', 'The Bharat Ratna', 'The national bird'],
      fact: 'The national emblem was adopted on 26 January 1950. “Satyameva Jayate” comes from the Mundaka Upanishad.',
    ),
    hi: PaheliText(
      riddle: 'चार शेर पीठ से पीठ मिलाए,\nसारनाथ से मुझे लाए।\nसरकारी मुहर पर मैं छाया,\nबोलो क्या है मेरी काया?',
      hint: 'मेरे नीचे लिखा है "सत्यमेव जयते"।',
      answer: 'राष्ट्रीय प्रतीक (अशोक का सिंह शीर्ष)',
      wrong: ['तिरंगा', 'भारत रत्न', 'राष्ट्रीय पक्षी'],
      fact: 'राष्ट्रीय प्रतीक 26 जनवरी 1950 को अपनाया गया। "सत्यमेव जयते" मुंडक उपनिषद से लिया गया है।',
    ),
  ),
  Paheli(
    id: 'kalam',
    emoji: '🚀',
    en: PaheliText(
      riddle: 'They called me the Missile Man,\nI loved children, every one I can.\nIn Rameswaram I was born,\nas President I was sworn.',
      hint: 'I was India’s 11th President.',
      answer: 'A.P.J. Abdul Kalam',
      wrong: ['Rajendra Prasad', 'C.V. Raman', 'Homi Bhabha'],
      fact: 'Dr Kalam was India’s President from 2002 to 2007.',
    ),
    hi: PaheliText(
      riddle: 'मिसाइल मैन मुझे सब कहते,\nबच्चों के दिल में हम रहते।\nरामेश्वरम में जन्म लिया,\nफिर देश का राष्ट्रपति बना।',
      hint: 'मैं भारत का 11वाँ राष्ट्रपति था।',
      answer: 'ए.पी.जे. अब्दुल कलाम',
      wrong: ['राजेंद्र प्रसाद', 'सी.वी. रमन', 'होमी भाभा'],
      fact: 'डॉ. कलाम 2002 से 2007 तक भारत के राष्ट्रपति रहे।',
    ),
  ),
  Paheli(
    id: 'neeraj',
    emoji: '🥇',
    en: PaheliText(
      riddle: 'I threw a spear and won the gold,\nin Tokyo a new story was told.\nA son of Haryana, that is me,\nwho am I? Can you see?',
      hint: 'I won Olympic gold in 2021.',
      answer: 'Neeraj Chopra',
      wrong: ['Abhinav Bindra', 'Milkha Singh', 'P.V. Sindhu'],
      fact: 'Neeraj Chopra won India’s first Olympic gold in athletics at the Tokyo Olympics.',
    ),
    hi: PaheliText(
      riddle: 'भाला फेंका, सोना जीता,\nटोक्यो में इतिहास लिखा।\nहरियाणा का मैं हूँ लाल,\nबोलो किसने किया कमाल?',
      hint: 'मैंने 2021 में ओलंपिक गोल्ड जीता।',
      answer: 'नीरज चोपड़ा',
      wrong: ['अभिनव बिंद्रा', 'मिल्खा सिंह', 'पी.वी. सिंधु'],
      fact: 'नीरज चोपड़ा ने टोक्यो ओलंपिक में एथलेटिक्स में भारत का पहला गोल्ड जीता।',
    ),
  ),
  Paheli(
    id: 'aditya',
    emoji: '☀️',
    en: PaheliText(
      riddle: 'I watch the Sun from far away,\nand send my notes back every day.\nAt point L1 I make my home,\nwhat’s my name? Don’t roam!',
      hint: 'I was sent up in 2023.',
      answer: 'Aditya-L1',
      wrong: ['Chandrayaan-3', 'Mangalyaan', 'Gaganyaan'],
      fact: 'Aditya-L1 was launched in September 2023 and reached the L1 point, about 15 lakh km from Earth, in January 2024.',
    ),
    hi: PaheliText(
      riddle: 'सूरज को जो पास से देखे,\nधरती से दूर बैठकर लेखे।\nL1 बिंदु पर मेरा डेरा,\nबोलो क्या नाम है मेरा?',
      hint: 'मुझे 2023 में भेजा गया।',
      answer: 'आदित्य-L1',
      wrong: ['चंद्रयान-3', 'मंगलयान', 'गगनयान'],
      fact: 'आदित्य-L1 सितंबर 2023 में छोड़ा गया और जनवरी 2024 में धरती से लगभग 15 लाख किलोमीटर दूर L1 बिंदु पर पहुँचा।',
    ),
  ),
  Paheli(
    id: 'red_fort',
    emoji: '🏰',
    en: PaheliText(
      riddle: 'A fort of red stone, that is me,\nin Delhi’s heart for all to see.\nOn 15 August the flag goes high,\nthe Prime Minister speaks nearby.',
      hint: 'Shah Jahan built me.',
      answer: 'The Red Fort',
      wrong: ['Agra Fort', 'India Gate', 'Jantar Mantar'],
      fact: 'The Red Fort became a UNESCO World Heritage Site in 2007.',
    ),
    hi: PaheliText(
      riddle: 'लाल पत्थर का मैं क़िला,\nदिल्ली में मेरा दिल खिला।\n15 अगस्त को झंडा फहराए,\nप्रधानमंत्री भाषण सुनाए।',
      hint: 'शाहजहाँ ने मुझे बनवाया।',
      answer: 'लाल क़िला',
      wrong: ['आगरा का क़िला', 'इंडिया गेट', 'जंतर मंतर'],
      fact: 'लाल क़िला 2007 में यूनेस्को विश्व धरोहर स्थल बना।',
    ),
  ),
  Paheli(
    id: 'rupee',
    emoji: '₹',
    en: PaheliText(
      riddle: 'I live in pockets, sleep in purses,\nspend me and I leave, of course!\nMy sign is “₹”, neat and new,\nwhat am I to you?',
      hint: 'The Reserve Bank prints my notes.',
      answer: 'The Indian rupee',
      wrong: ['The dollar', 'The taka', 'The euro'],
      fact:
          'The ₹ sign was adopted in 2010. It was designed by D. Udaya Kumar.',
    ),
    hi: PaheliText(
      riddle: 'जेब में रहूँ, बटुए में सोऊँ,\nख़र्च करो तो तुमसे खोऊँ।\nमेरा निशान "₹" है प्यारा,\nबोलो कौन हूँ मैं तुम्हारा?',
      hint: 'मेरे नोट रिज़र्व बैंक छापता है।',
      answer: 'भारतीय रुपया',
      wrong: ['डॉलर', 'टका', 'यूरो'],
      fact: 'रुपये का निशान ₹ 2010 में अपनाया गया। इसे डी. उदय कुमार ने बनाया था।',
    ),
  ),
  Paheli(
    id: 'thar',
    emoji: '🐪',
    en: PaheliText(
      riddle: 'Sand and sand and camel rides,\nthe sun is hot on all my sides.\nAcross Rajasthan I spread,\nwhich desert am I? Use your head!',
      hint: 'Jaisalmer is in the middle of me.',
      answer: 'The Thar Desert',
      wrong: ['The Sahara', 'The Rann of Kutch', 'The Gobi'],
      fact: 'The Thar is also called the Great Indian Desert. Part of it is in Pakistan.',
    ),
    hi: PaheliText(
      riddle: 'रेत ही रेत, ऊँट की सवारी,\nधूप यहाँ की बड़ी करारी।\nराजस्थान में फैला हूँ,\nबोलो कौन-सा मरुस्थल हूँ?',
      hint: 'जैसलमेर मेरे बीच में है।',
      answer: 'थार मरुस्थल',
      wrong: ['सहारा', 'कच्छ का रण', 'गोबी'],
      fact: 'थार को महान भारतीय मरुस्थल भी कहते हैं। इसका कुछ हिस्सा पाकिस्तान में है।',
    ),
  ),
  Paheli(
    id: 'sundarbans',
    emoji: '🌿',
    en: PaheliText(
      riddle: 'My roots and trees stand in the water,\nmy tigers swim, not one bit bothered.\nWhere the Ganga meets the sea I lie,\nwhich forest am I? Try!',
      hint: 'I am in West Bengal.',
      answer: 'The Sundarbans',
      wrong: ['Kaziranga', 'Jim Corbett', 'Gir'],
      fact: 'The Sundarbans is the largest mangrove forest in the world. Part of it is in Bangladesh.',
    ),
    hi: PaheliText(
      riddle: 'पानी में जड़ें, पानी में पेड़,\nबाघ यहाँ तैरें बिना खेद।\nगंगा के मुहाने पर फैला,\nबोलो कौन-सा वन अलबेला?',
      hint: 'मैं पश्चिम बंगाल में हूँ।',
      answer: 'सुंदरबन',
      wrong: ['काज़ीरंगा', 'जिम कॉर्बेट', 'गिर'],
      fact: 'सुंदरबन दुनिया का सबसे बड़ा मैंग्रोव वन है। इसका हिस्सा बांग्लादेश में भी है।',
    ),
  ),
  Paheli(
    id: 'kaziranga',
    emoji: '🦏',
    en: PaheliText(
      riddle: 'Where one-horned rhinos roam and graze,\nby the Brahmaputra’s grassy ways.\nThe pride of Assam, that is me,\nwhich park am I? Let’s see!',
      hint: 'I am in Assam.',
      answer: 'Kaziranga National Park',
      wrong: ['The Sundarbans', 'Gir', 'Ranthambore'],
      fact: 'About two-thirds of the world’s one-horned rhinos live in Kaziranga.',
    ),
    hi: PaheliText(
      riddle: 'एक सींग वाला गैंडा जहाँ घूमे,\nब्रह्मपुत्र किनारे घास को चूमे।\nअसम का मैं गौरव भारी,\nबोलो कौन-सा पार्क हूँ, प्यारी?',
      hint: 'मैं असम में हूँ।',
      answer: 'काज़ीरंगा राष्ट्रीय उद्यान',
      wrong: ['सुंदरबन', 'गिर', 'रणथंभौर'],
      fact:
          'दुनिया के लगभग दो-तिहाई एक सींग वाले गैंडे काज़ीरंगा में रहते हैं।',
    ),
  ),
  Paheli(
    id: 'gir',
    emoji: '🦁',
    en: PaheliText(
      riddle: 'The only wild home of Asia’s lion,\nin Gujarat, that is where I am.\nHear the roar across my land,\nwhich park am I? Understand?',
      hint: 'I am in Gujarat.',
      answer: 'Gir National Park',
      wrong: ['The Sundarbans', 'Ranthambore', 'Kaziranga'],
      fact: 'Gir is the only wild home of Asiatic lions in the world.',
    ),
    hi: PaheliText(
      riddle: 'एशियाई शेर का अकेला घर,\nगुजरात में है मेरा नगर।\nजंगल में दहाड़ गूँजे भारी,\nबोलो कौन हूँ मैं, सवारी?',
      hint: 'मैं गुजरात में हूँ।',
      answer: 'गिर राष्ट्रीय उद्यान',
      wrong: ['सुंदरबन', 'रणथंभौर', 'काज़ीरंगा'],
      fact: 'गिर दुनिया में एशियाई शेरों का अकेला जंगली घर है।',
    ),
  ),
  Paheli(
    id: 'republic_day',
    emoji: '🎖️',
    en: PaheliText(
      riddle: 'Every January I come by,\nwith a parade on Kartavya Path, flags high.\nThe day the Constitution came to be,\nwhat day am I? Tell me!',
      hint: 'I come on 26 January.',
      answer: 'Republic Day',
      wrong: ['Independence Day', 'Gandhi Jayanti', 'Children’s Day'],
      fact: 'On 26 January 1950 the Constitution came into force and India became a republic.',
    ),
    hi: PaheliText(
      riddle: 'हर साल जनवरी में आऊँ,\nकर्तव्य पथ पर परेड कराऊँ।\nजिस दिन संविधान लागू हुआ,\nबोलो वह दिन क्या कहलाया?',
      hint: 'मैं 26 जनवरी को आता हूँ।',
      answer: 'गणतंत्र दिवस',
      wrong: ['स्वतंत्रता दिवस', 'गांधी जयंती', 'बाल दिवस'],
      fact: '26 जनवरी 1950 को संविधान लागू हुआ और भारत गणतंत्र बना।',
    ),
  ),
  Paheli(
    id: 'ambedkar',
    emoji: '⚖️',
    en: PaheliText(
      riddle: 'I drew the plan of our Constitution,\nequal rights was my solution.\nThey call me Babasaheb, dear,\nwho am I? Make it clear!',
      hint: 'I chaired the Drafting Committee.',
      answer: 'Dr B.R. Ambedkar',
      wrong: ['Sardar Patel', 'Jawaharlal Nehru', 'Rajendra Prasad'],
      fact: 'Dr Ambedkar was born on 14 April 1891. That day is celebrated as Ambedkar Jayanti.',
    ),
    hi: PaheliText(
      riddle: 'संविधान का नक़्शा बनाया,\nसबको बराबरी का हक़ दिलाया।\nबाबासाहेब नाम है प्यारा,\nबोलो कौन हूँ मैं तुम्हारा?',
      hint: 'मैं प्रारूप समिति का अध्यक्ष था।',
      answer: 'डॉ. बी.आर. आंबेडकर',
      wrong: ['सरदार पटेल', 'जवाहरलाल नेहरू', 'राजेंद्र प्रसाद'],
      fact: 'डॉ. आंबेडकर का जन्म 14 अप्रैल 1891 को हुआ था। इस दिन आंबेडकर जयंती मनाई जाती है।',
    ),
  ),
  Paheli(
    id: 'statue_unity',
    emoji: '🗿',
    en: PaheliText(
      riddle: 'By the Narmada I proudly stand,\nthe tallest statue in any land.\nI remind you of Sardar Patel,\nwhat am I? Can you tell?',
      hint: 'I am 182 metres tall.',
      answer: 'The Statue of Unity',
      wrong: [
        'The Statue of Liberty',
        'The Gateway of India',
        'The Qutub Minar',
      ],
      fact: 'The Statue of Unity is 182 m tall and was finished in 2018. It is the tallest statue in the world.',
    ),
    hi: PaheliText(
      riddle: 'नर्मदा किनारे शान से खड़ी,\nदुनिया में सबसे ऊँची, बड़ी।\nसरदार पटेल की याद दिलाऊँ,\nबोलो मैं क्या कहलाऊँ?',
      hint: 'मैं 182 मीटर ऊँची हूँ।',
      answer: 'स्टैच्यू ऑफ़ यूनिटी',
      wrong: ['स्टैच्यू ऑफ़ लिबर्टी', 'गेटवे ऑफ़ इंडिया', 'क़ुतुब मीनार'],
      fact: 'स्टैच्यू ऑफ़ यूनिटी 182 मीटर ऊँची है और 2018 में बनी। यह दुनिया की सबसे ऊँची मूर्ति है।',
    ),
  ),
  Paheli(
    id: 'qutub',
    emoji: '🗼',
    en: PaheliText(
      riddle: 'A tall tower of brick and stone,\nin Delhi for centuries I have grown.\nQutbuddin laid my first stone,\nwhat am I, standing alone?',
      hint: 'I am in Mehrauli, Delhi.',
      answer: 'The Qutub Minar',
      wrong: ['The Charminar', 'The Red Fort', 'India Gate'],
      fact: 'The Qutub Minar is about 73 m tall and became a UNESCO World Heritage Site in 1993.',
    ),
    hi: PaheliText(
      riddle: 'ईंट-पत्थर की ऊँची मीनार,\nदिल्ली में खड़ी सदियों पार।\nक़ुतुबुद्दीन ने नींव धराई,\nबोलो किसकी है यह ऊँचाई?',
      hint: 'मैं दिल्ली के महरौली में हूँ।',
      answer: 'क़ुतुब मीनार',
      wrong: ['चारमीनार', 'लाल क़िला', 'इंडिया गेट'],
      fact: 'क़ुतुब मीनार लगभग 73 मीटर ऊँची है और 1993 में यूनेस्को विश्व धरोहर स्थल बनी।',
    ),
  ),
  Paheli(
    id: 'yoga',
    emoji: '🧘',
    en: PaheliText(
      riddle: 'Early morning I bend and stretch,\nand bring the mind a peaceful rest.\nOn 21 June the whole world joins,\nwhat am I? Let’s hear your voice!',
      hint: 'My day is on 21 June.',
      answer: 'Yoga',
      wrong: ['Karate', 'Kabaddi', 'Wrestling'],
      fact: 'The UN declared the International Day of Yoga in 2014. The first one was held on 21 June 2015.',
    ),
    hi: PaheliText(
      riddle: 'सुबह-सुबह जो तन को मोड़े,\nमन को शांति से जोड़े।\n21 जून को दुनिया मनाए,\nबोलो मुझको क्या बुलाए?',
      hint: 'मेरा दिन 21 जून को होता है।',
      answer: 'योग',
      wrong: ['कराटे', 'कबड्डी', 'कुश्ती'],
      fact: 'संयुक्त राष्ट्र ने 2014 में अंतरराष्ट्रीय योग दिवस घोषित किया। पहला योग दिवस 21 जून 2015 को मना।',
    ),
  ),
  Paheli(
    id: 'railways',
    emoji: '🚂',
    en: PaheliText(
      riddle: 'I run on tracks and blow my whistle,\nI take millions home, a long-distance missile!\nIn 1853 I made my start,\nwhat am I? Be smart!',
      hint: 'My first train ran from Bombay to Thane.',
      answer: 'Indian Railways',
      wrong: ['The Metro', 'The bus', 'The aeroplane'],
      fact: 'India’s first passenger train ran from Bombay to Thane on 16 April 1853.',
    ),
    hi: PaheliText(
      riddle: 'पटरी पर दौड़ूँ, सीटी बजाऊँ,\nलाखों को रोज़ घर पहुँचाऊँ।\n1853 में पहली बार चली,\nबोलो कौन हूँ मैं भली?',
      hint: 'मेरी पहली गाड़ी बंबई से ठाणे चली।',
      answer: 'भारतीय रेल',
      wrong: ['मेट्रो', 'बस', 'हवाई जहाज़'],
      fact:
          'भारत की पहली यात्री रेलगाड़ी 16 अप्रैल 1853 को बंबई से ठाणे तक चली।',
    ),
  ),
];

/// Everyday pahelis: home, food, nature and the body. Our own words
/// (some are well-known folk riddles, retold).
const List<Paheli> everydayPahelis = [
  Paheli(
    id: 'shadow',
    emoji: '👤',
    en: PaheliText(
      riddle: 'I walk with you but you can’t catch me,\nin sunlight you see me, in the dark you can’t see.',
      hint: 'I am shortest at noon.',
      answer: 'Your shadow',
      wrong: ['The wind', 'A sound', 'A dream'],
      fact:
          'At noon the Sun is high overhead, so shadows are at their shortest.',
    ),
    hi: PaheliText(
      riddle: 'साथ चलूँ पर पकड़ न पाओ,\nधूप में देखो, अँधेरे में गँवाओ।',
      hint: 'दोपहर में मैं सबसे छोटी होती हूँ।',
      answer: 'परछाईं',
      wrong: ['हवा', 'आवाज़', 'सपना'],
      fact:
          'दोपहर में सूरज सिर के ऊपर होता है, इसलिए परछाईं सबसे छोटी होती है।',
    ),
  ),
  Paheli(
    id: 'egg',
    emoji: '🥚',
    en: PaheliText(
      riddle:
          'No door, no window anywhere,\nyet a little life is sleeping there.',
      hint: 'A hen gives me.',
      answer: 'An egg',
      wrong: ['A coconut', 'A balloon', 'A potato'],
      fact: 'The ostrich lays the biggest egg of any bird.',
    ),
    hi: PaheliText(
      riddle: 'न दरवाज़ा, न खिड़की कोई,\nफिर भी अंदर एक जान है सोई।',
      hint: 'मुर्ग़ी मुझे देती है।',
      answer: 'अंडा',
      wrong: ['नारियल', 'गुब्बारा', 'आलू'],
      fact: 'चिड़ियों में सबसे बड़ा अंडा शुतुरमुर्ग का होता है।',
    ),
  ),
  Paheli(
    id: 'coconut',
    emoji: '🥥',
    en: PaheliText(
      riddle:
          'Hairy outside, water within,\nbreak me open, there’s cream to win.',
      hint: 'I grow on a tall tree.',
      answer: 'A coconut',
      wrong: ['A watermelon', 'A mango', 'A pineapple'],
      fact: 'Kerala’s name is often linked to “kera”, the coconut tree.',
    ),
    hi: PaheliText(
      riddle: 'बाहर बाल, भीतर पानी,\nतोड़ो तो मिले मलाई सुहानी।',
      hint: 'मैं ऊँचे पेड़ पर लगता हूँ।',
      answer: 'नारियल',
      wrong: ['तरबूज़', 'आम', 'अनानास'],
      fact: 'कहते हैं केरल का नाम "केर" यानी नारियल के पेड़ से जुड़ा है।',
    ),
  ),
  Paheli(
    id: 'umbrella',
    emoji: '☂️',
    en: PaheliText(
      riddle: 'I open in rain and in the sun,\nI fold in a corner when work is done.',
      hint: 'You take me out when it rains.',
      answer: 'An umbrella',
      wrong: ['A cap', 'A raincoat', 'A fan'],
      fact: 'Long ago, umbrellas were used in India, China and Egypt for shade from the sun.',
    ),
    hi: PaheliText(
      riddle: 'बारिश में खुलूँ, धूप में तनूँ,\nकाम ख़त्म तो कोने में सिमटूँ।',
      hint: 'बारिश में मुझे साथ ले जाते हैं।',
      answer: 'छाता',
      wrong: ['टोपी', 'रेनकोट', 'पंखा'],
      fact: 'पुराने समय में भारत, चीन और मिस्र में छाते धूप से बचने के लिए इस्तेमाल होते थे।',
    ),
  ),
  Paheli(
    id: 'candle',
    emoji: '🕯️',
    en: PaheliText(
      riddle: 'The more I burn, the shorter I grow,\nI give you light, then off I go.',
      hint: 'I am made of wax.',
      answer: 'A candle',
      wrong: ['A bulb', 'A torch', 'A matchbox'],
      fact: 'A candle’s wick pulls the melted wax up so it can burn.',
    ),
    hi: PaheliText(
      riddle: 'जितना जलूँ, उतना घटूँ,\nरोशनी देकर ख़ुद मिटूँ।',
      hint: 'मैं मोम से बनती हूँ।',
      answer: 'मोमबत्ती',
      wrong: ['बल्ब', 'टॉर्च', 'माचिस'],
      fact: 'मोमबत्ती का धागा (बत्ती) पिघले मोम को ऊपर खींचकर जलाता है।',
    ),
  ),
  Paheli(
    id: 'clock',
    emoji: '⏰',
    en: PaheliText(
      riddle: 'I have a face and hands, but no feet,\nI keep on going and never take a seat.',
      hint: 'I go tick-tock.',
      answer: 'A clock',
      wrong: ['A calendar', 'A compass', 'A fan'],
      fact: 'A clock’s short hand goes all the way round twice a day.',
    ),
    hi: PaheliText(
      riddle: 'मुँह है, हाथ हैं, पैर नहीं,\nचलती रहूँ, थकूँ कहीं नहीं।',
      hint: 'मैं टिक-टिक करती हूँ।',
      answer: 'घड़ी',
      wrong: ['कैलेंडर', 'कंपास', 'पंखा'],
      fact: 'घड़ी की छोटी सुई एक दिन में दो पूरे चक्कर लगाती है।',
    ),
  ),
  Paheli(
    id: 'scissors',
    emoji: '✂️',
    en: PaheliText(
      riddle:
          'Two legs joined in one place,\nI cut cloth and paper with grace.',
      hint: 'A tailor uses me every day.',
      answer: 'Scissors',
      wrong: ['A knife', 'A needle', 'Tongs'],
      fact: 'The two blades of scissors cut by sliding past each other.',
    ),
    hi: PaheliText(
      riddle: 'दो टाँगें, एक जोड़,\nकपड़ा-काग़ज़ दूँ मैं तोड़।',
      hint: 'दर्ज़ी मुझे रोज़ इस्तेमाल करता है।',
      answer: 'कैंची',
      wrong: ['चाकू', 'सुई', 'चिमटा'],
      fact: 'कैंची की दोनों धारें एक-दूसरे के पास से गुज़रकर काटती हैं।',
    ),
  ),
  Paheli(
    id: 'onion',
    emoji: '🧅',
    en: PaheliText(
      riddle: 'Layer on layer, that’s my dress,\ncut me and your eyes will be a mess.',
      hint: 'I go into the tadka.',
      answer: 'An onion',
      wrong: ['Garlic', 'A potato', 'A cauliflower'],
      fact: 'Cutting an onion lets out a gas that stings your eyes.',
    ),
    hi: PaheliText(
      riddle: 'परत पर परत मेरी पोशाक,\nकाटो तो आँसू, निकले नाक।',
      hint: 'मैं सब्ज़ी में तड़के के लिए डलता हूँ।',
      answer: 'प्याज़',
      wrong: ['लहसुन', 'आलू', 'गोभी'],
      fact: 'प्याज़ काटने पर एक गैस निकलती है जो आँखों को चुभती है।',
    ),
  ),
  Paheli(
    id: 'mirror',
    emoji: '🪞',
    en: PaheliText(
      riddle: 'When you smile, I smile too,\nwhen you sulk, I sulk like you.',
      hint: 'You see your face in me.',
      answer: 'A mirror',
      wrong: ['A photo', 'A window', 'Water'],
      fact: 'In a mirror, your right hand looks like your left.',
    ),
    hi: PaheliText(
      riddle: 'तुम हँसो तो मैं भी हँसूँ,\nतुम रूठो तो मैं भी रूठूँ।',
      hint: 'मुझमें तुम अपना चेहरा देखते हो।',
      answer: 'आईना',
      wrong: ['तस्वीर', 'खिड़की', 'पानी'],
      fact: 'आईने में दायाँ हाथ बायाँ दिखता है।',
    ),
  ),
  Paheli(
    id: 'needle',
    emoji: '🪡',
    en: PaheliText(
      riddle: 'I have one eye but cannot see,\nI join up clothes with thread through me.',
      hint: 'Thread goes through my eye.',
      answer: 'A needle',
      wrong: ['Scissors', 'A button', 'A pin'],
      fact: 'The hole in a needle is called its “eye”.',
    ),
    hi: PaheliText(
      riddle: 'एक आँख, पर देख न पाऊँ,\nधागे से कपड़े जुड़वाऊँ।',
      hint: 'धागा मेरी आँख में जाता है।',
      answer: 'सुई',
      wrong: ['कैंची', 'बटन', 'पिन'],
      fact: 'सुई के छेद को "सुई की आँख" कहते हैं।',
    ),
  ),
  Paheli(
    id: 'chilli',
    emoji: '🌶️',
    en: PaheliText(
      riddle: 'I am green and I turn red,\neat me and your tongue burns, it’s said!',
      hint: 'I go into pickles too.',
      answer: 'A chilli',
      wrong: ['A tomato', 'A bitter gourd', 'Coriander'],
      fact: 'Chillies came from the Americas; the Portuguese brought them to India in the 16th century.',
    ),
    hi: PaheliText(
      riddle: 'हरी हूँ, लाल भी हो जाती,\nखाओ तो जीभ को जलाती।',
      hint: 'अचार में भी डलती हूँ।',
      answer: 'मिर्च',
      wrong: ['टमाटर', 'करेला', 'धनिया'],
      fact: 'मिर्च अमेरिका से आई; पुर्तगाली इसे 16वीं सदी में भारत लाए।',
    ),
  ),
  Paheli(
    id: 'lock',
    emoji: '🔒',
    en: PaheliText(
      riddle:
          'I have a tiny little friend,\nwithout her I won’t open, the end!',
      hint: 'My friend is a key.',
      answer: 'A lock',
      wrong: ['A door', 'A trunk', 'A window'],
      fact: 'Aligarh is famous for its locks.',
    ),
    hi: PaheliText(
      riddle: 'मेरी एक सहेली छोटी-सी,\nवह न आए तो मैं न खुलूँ ज़रा-सी।',
      hint: 'मेरी सहेली चाबी है।',
      answer: 'ताला',
      wrong: ['दरवाज़ा', 'संदूक', 'खिड़की'],
      fact: 'अलीगढ़ अपने तालों के लिए मशहूर है।',
    ),
  ),
  Paheli(
    id: 'road',
    emoji: '🛣️',
    en: PaheliText(
      riddle: 'I never walk, yet I take you there,\nfrom town to village, everywhere.',
      hint: 'Cars run on me.',
      answer: 'A road',
      wrong: ['A river', 'A train', 'A bridge'],
      fact: 'India has one of the largest road networks in the world.',
    ),
    hi: PaheliText(
      riddle: 'चलती नहीं, फिर भी पहुँचाती,\nशहर से गाँव तक ले जाती।',
      hint: 'गाड़ियाँ मुझ पर दौड़ती हैं।',
      answer: 'सड़क',
      wrong: ['नदी', 'रेलगाड़ी', 'पुल'],
      fact: 'भारत का सड़क जाल दुनिया के सबसे बड़े सड़क जालों में से एक है।',
    ),
  ),
  Paheli(
    id: 'book',
    emoji: '📖',
    en: PaheliText(
      riddle: 'I have leaves but I’m not a tree,\nI never talk, yet you learn from me.',
      hint: 'You read me.',
      answer: 'A book',
      wrong: ['A tree', 'A calendar', 'A poster'],
      fact: 'Old universities like Nalanda had huge libraries.',
    ),
    hi: PaheliText(
      riddle: 'पत्ते हैं पर पेड़ नहीं,\nबोलूँ नहीं, पर ज्ञान दूँ सही।',
      hint: 'मुझे पढ़ा जाता है।',
      answer: 'किताब',
      wrong: ['पेड़', 'कैलेंडर', 'पोस्टर'],
      fact: 'नालंदा जैसे पुराने विश्वविद्यालयों में बड़े-बड़े पुस्तकालय थे।',
    ),
  ),
  Paheli(
    id: 'sun',
    emoji: '🌞',
    en: PaheliText(
      riddle:
          'I come at dawn and leave at night,\nall day long I give you light.',
      hint: 'I rise in the east.',
      answer: 'The Sun',
      wrong: ['The Moon', 'A star', 'A bulb'],
      fact: 'Sunlight takes about 8 minutes to reach the Earth.',
    ),
    hi: PaheliText(
      riddle: 'सुबह आऊँ, शाम को जाऊँ,\nदिन भर सबको रोशनी दिखाऊँ।',
      hint: 'मैं पूरब से निकलता हूँ।',
      answer: 'सूरज',
      wrong: ['चाँद', 'तारा', 'बल्ब'],
      fact: 'सूरज की रोशनी धरती तक लगभग 8 मिनट में पहुँचती है।',
    ),
  ),
  Paheli(
    id: 'moon',
    emoji: '🌙',
    en: PaheliText(
      riddle: 'Sometimes full, sometimes half,\nsometimes gone, it makes you laugh.\nI decorate the sky at night,\nwho am I, so silver-bright?',
      hint: 'Children call me Mama (uncle).',
      answer: 'The Moon',
      wrong: ['The Sun', 'A cloud', 'A star'],
      fact: 'The Moon’s phases repeat about every 29.5 days.',
    ),
    hi: PaheliText(
      riddle: 'कभी पूरा, कभी आधा,\nकभी ग़ायब, यह मेरा वादा।\nरात को आसमान सजाऊँ,\nबोलो मैं कौन कहलाऊँ?',
      hint: 'बच्चे मुझे मामा कहते हैं।',
      answer: 'चाँद',
      wrong: ['सूरज', 'बादल', 'तारा'],
      fact: 'चाँद की कलाएँ लगभग हर 29.5 दिन में दोहराती हैं।',
    ),
  ),
  Paheli(
    id: 'cloud',
    emoji: '☁️',
    en: PaheliText(
      riddle: 'I fly with no wings, I cry with no eyes,\nI pour down rain from the skies.',
      hint: 'I float in the sky.',
      answer: 'A cloud',
      wrong: ['A kite', 'Smoke', 'A bird'],
      fact: 'Clouds are made of very tiny drops of water.',
    ),
    hi: PaheliText(
      riddle: 'बिन पंख उड़ूँ, बिन आँख रोऊँ,\nबरसकर फिर हल्का होऊँ।',
      hint: 'मैं आसमान में तैरता हूँ।',
      answer: 'बादल',
      wrong: ['पतंग', 'धुआँ', 'चिड़िया'],
      fact: 'बादल पानी की बहुत छोटी-छोटी बूँदों से बनते हैं।',
    ),
  ),
  Paheli(
    id: 'letter',
    emoji: '✉️',
    en: PaheliText(
      riddle: 'I don’t speak, I don’t walk,\nyet I carry news from far to talk.\nThe postman brings me to your door,\nwhat am I? Guess some more!',
      hint: 'A stamp goes on me.',
      answer: 'A letter',
      wrong: ['A clock', 'A calendar', 'A map'],
      fact: 'India started PIN codes in 1972 so letters reach the right place.',
    ),
    hi: PaheliText(
      riddle: 'न बोलूँ, न चलूँ,\nफिर भी दूर-दूर की ख़बर पहुँचाऊँ।\nडाकिया मुझे घर लाए,\nबोलो कौन मुझे पाए?',
      hint: 'मुझ पर टिकट लगता है।',
      answer: 'चिट्ठी',
      wrong: ['घड़ी', 'कैलेंडर', 'नक़्शा'],
      fact:
          'भारत में पिन कोड 1972 में शुरू हुआ, ताकि चिट्ठियाँ सही जगह पहुँचें।',
    ),
  ),
  Paheli(
    id: 'salt',
    emoji: '🧂',
    en: PaheliText(
      riddle: 'Leave me out and food tastes plain,\nadd too much and you’ll complain.',
      hint: 'I can be made from sea water.',
      answer: 'Salt',
      wrong: ['Sugar', 'Chilli', 'Turmeric'],
      fact: 'In 1930 Gandhi broke the salt law by making salt at Dandi.',
    ),
    hi: PaheliText(
      riddle: 'खाने में न डालो तो फीका,\nज़्यादा डालो तो खारा तीखा।',
      hint: 'समुद्र के पानी से भी मुझे बनाते हैं।',
      answer: 'नमक',
      wrong: ['चीनी', 'मिर्च', 'हल्दी'],
      fact: '1930 में गांधीजी ने दांडी में नमक बनाकर नमक क़ानून तोड़ा।',
    ),
  ),
  Paheli(
    id: 'teeth',
    emoji: '🦷',
    en: PaheliText(
      riddle: 'Thirty-two soldiers, one queen,\nshe sits in the middle, bossy and keen.',
      hint: 'The queen is the tongue.',
      answer: 'Teeth',
      wrong: ['Fingers', 'Hair', 'Nails'],
      fact: 'Adults usually have 32 teeth.',
    ),
    hi: PaheliText(
      riddle: 'बत्तीस सिपाही, एक रानी,\nबीच में बैठी करे मनमानी।',
      hint: 'रानी है जीभ।',
      answer: 'दाँत',
      wrong: ['उँगलियाँ', 'बाल', 'नाख़ून'],
      fact: 'बड़ों के मुँह में आमतौर पर 32 दाँत होते हैं।',
    ),
  ),
  Paheli(
    id: 'eyes',
    emoji: '👀',
    en: PaheliText(
      riddle: 'Two brothers living side by side,\nwho never see each other, though they try.\nBehind their lids they hide away,\nwho are they who show you the day?',
      hint: 'They make tears when you cry.',
      answer: 'Eyes',
      wrong: ['Lips', 'Hands', 'Cheeks'],
      fact: 'We blink about 15 to 20 times a minute.',
    ),
    hi: PaheliText(
      riddle: 'दो भाई पास-पास रहते,\nपर एक-दूसरे को देख न सकते।\nपलकों के पीछे छुप जाते,\nबोलो कौन हैं, जो सब दिखाते?',
      hint: 'रोते समय हम पानी बहाते हैं।',
      answer: 'आँखें',
      wrong: ['होंठ', 'हाथ', 'गाल'],
      fact: 'हम एक मिनट में लगभग 15 से 20 बार पलकें झपकाते हैं।',
    ),
  ),
  Paheli(
    id: 'watermelon',
    emoji: '🍉',
    en: PaheliText(
      riddle: 'Green outside and red within,\nblack seeds and summer’s grin.',
      hint: 'I am a summer fruit.',
      answer: 'A watermelon',
      wrong: ['A papaya', 'A mango', 'A cucumber'],
      fact: 'A watermelon is more than 90% water.',
    ),
    hi: PaheliText(
      riddle: 'बाहर हरा, अंदर लाल,\nबीज काले, गर्मी का कमाल।',
      hint: 'मैं गर्मियों का फल हूँ।',
      answer: 'तरबूज़',
      wrong: ['पपीता', 'आम', 'खीरा'],
      fact: 'तरबूज़ में 90% से ज़्यादा पानी होता है।',
    ),
  ),
  Paheli(
    id: 'banana',
    emoji: '🍌',
    en: PaheliText(
      riddle: 'A yellow coat, a heart of white,\npeel and eat me for strength and might.',
      hint: 'Monkeys love me.',
      answer: 'A banana',
      wrong: ['A mango', 'A papaya', 'A pineapple'],
      fact: 'India grows more bananas than any other country.',
    ),
    hi: PaheliText(
      riddle: 'पीला कुर्ता, सफ़ेद है मन,\nछीलकर खाओ, ताक़त दे तन।',
      hint: 'बंदर मुझे बहुत पसंद करते हैं।',
      answer: 'केला',
      wrong: ['आम', 'पपीता', 'अनानास'],
      fact: 'दुनिया में सबसे ज़्यादा केले भारत में उगते हैं।',
    ),
  ),
  Paheli(
    id: 'kite',
    emoji: '🪁',
    en: PaheliText(
      riddle: 'Tied to a string, I fly so high,\nlet the string out and I touch the sky.',
      hint: 'I fly a lot on Makar Sankranti.',
      answer: 'A kite',
      wrong: ['A bird', 'A balloon', 'A cloud'],
      fact: 'Gujarat holds a big kite festival at Uttarayan (Makar Sankranti).',
    ),
    hi: PaheliText(
      riddle: 'डोर से बँधी, हवा में उड़ूँ,\nढील दो तो ऊपर मुड़ूँ।',
      hint: 'मकर संक्रांति पर मैं ख़ूब उड़ती हूँ।',
      answer: 'पतंग',
      wrong: ['चिड़िया', 'गुब्बारा', 'बादल'],
      fact: 'गुजरात में उत्तरायण (मकर संक्रांति) पर पतंग उत्सव होता है।',
    ),
  ),
  Paheli(
    id: 'broom',
    emoji: '🧹',
    en: PaheliText(
      riddle: 'I dance all day through house and yard,\nI clean each corner, it isn’t hard.',
      hint: 'I do a big job in Swachh Bharat.',
      answer: 'A broom',
      wrong: ['A mop', 'A fan', 'A bucket'],
      fact: 'The Swachh Bharat Mission began on 2 October 2014.',
    ),
    hi: PaheliText(
      riddle: 'दिन भर नाचूँ घर-आँगन में,\nकोने-कोने साफ़ करूँ पल में।',
      hint: 'स्वच्छ भारत में मेरा बड़ा काम है।',
      answer: 'झाड़ू',
      wrong: ['पोंछा', 'पंखा', 'बाल्टी'],
      fact: 'स्वच्छ भारत मिशन 2 अक्टूबर 2014 को शुरू हुआ।',
    ),
  ),
  Paheli(
    id: 'pen',
    emoji: '🖊️',
    en: PaheliText(
      riddle: 'When I move I write, when I stop I’m still,\nink is my life, and I write at will.',
      hint: 'Without ink I’m useless.',
      answer: 'A pen',
      wrong: ['A pencil', 'A brush', 'An eraser'],
      fact: 'People say “the pen is mightier than the sword”.',
    ),
    hi: PaheliText(
      riddle: 'चलूँ तो लिखूँ, रुकूँ तो चुप,\nस्याही मेरी जान, समझो ख़ूब।',
      hint: 'स्याही ख़त्म तो मैं बेकार।',
      answer: 'क़लम',
      wrong: ['पेंसिल', 'ब्रश', 'रबड़'],
      fact: 'कहते हैं "क़लम तलवार से ज़्यादा ताक़तवर है"।',
    ),
  ),
  Paheli(
    id: 'slippers',
    emoji: '🩴',
    en: PaheliText(
      riddle: 'We live in pairs beneath your feet,\nwherever you go, we follow the beat.',
      hint: 'You take us off when you come inside.',
      answer: 'Slippers',
      wrong: ['Socks', 'Gloves', 'A shadow'],
      fact: 'India’s Kolhapuri chappals are handmade and very famous.',
    ),
    hi: PaheliText(
      riddle: 'जोड़ी में रहें, पैरों के नीचे,\nजहाँ जाओ, चलें पीछे-पीछे।',
      hint: 'घर के अंदर आते ही हमें उतारते हैं।',
      answer: 'चप्पल',
      wrong: ['मोज़े', 'दस्ताने', 'परछाईं'],
      fact: 'भारत की कोल्हापुरी चप्पलें हाथ से बनती हैं और बहुत मशहूर हैं।',
    ),
  ),
  Paheli(
    id: 'ice',
    emoji: '🧊',
    en: PaheliText(
      riddle: 'Made of water, in water I die,\nI freeze in the cold, in the heat I cry.',
      hint: 'You freeze me in a fridge.',
      answer: 'Ice',
      wrong: ['A stone', 'Glass', 'A pearl'],
      fact: 'Water freezes into ice at 0 °C.',
    ),
    hi: PaheliText(
      riddle: 'पानी से बनी, पानी में मरी,\nठंड में जमी, गर्मी में डरी।',
      hint: 'फ़्रिज में मुझे जमाते हैं।',
      answer: 'बर्फ़',
      wrong: ['पत्थर', 'काँच', 'मोती'],
      fact: 'पानी 0 डिग्री सेल्सियस पर जमकर बर्फ़ बनता है।',
    ),
  ),
  Paheli(
    id: 'hair',
    emoji: '💇',
    en: PaheliText(
      riddle: 'Cut me, no pain, I grow back again,\nI live on your head, combed now and then.',
      hint: 'A barber cuts me.',
      answer: 'Hair',
      wrong: ['Nails', 'Teeth', 'Grass'],
      fact: 'Hair on your head grows about 1 cm a month.',
    ),
    hi: PaheliText(
      riddle: 'काटो तो दर्द न हो, फिर उग आऊँ,\nसिर पर रहूँ, कंघी से सज जाऊँ।',
      hint: 'नाई मुझे काटता है।',
      answer: 'बाल',
      wrong: ['नाख़ून', 'दाँत', 'घास'],
      fact: 'सिर के बाल एक महीने में लगभग एक सेंटीमीटर बढ़ते हैं।',
    ),
  ),
  Paheli(
    id: 'matchbox',
    emoji: '🔥',
    en: PaheliText(
      riddle: 'A tiny box with soldiers inside,\nrub their heads and fire comes alive.',
      hint: 'My soldiers are sticks.',
      answer: 'A matchbox',
      wrong: ['A candle', 'A lighter', 'A diya'],
      fact:
          'A matchstick’s head has a mix that catches fire when it is rubbed.',
    ),
    hi: PaheliText(
      riddle: 'छोटी-सी डिब्बी, सिपाही अंदर,\nसिर रगड़ो तो आग का मंज़र।',
      hint: 'मेरे सिपाही तीलियाँ हैं।',
      answer: 'माचिस',
      wrong: ['मोमबत्ती', 'लाइटर', 'दीया'],
      fact:
          'माचिस की तीली के सिर पर ऐसा मसाला होता है जो रगड़ने से जल उठता है।',
    ),
  ),
  Paheli(
    id: 'water',
    emoji: '💧',
    en: PaheliText(
      riddle: 'Hold me in your hand, I slip away,\nI end your thirst but have no colour to display.',
      hint: 'No one can live without me.',
      answer: 'Water',
      wrong: ['Milk', 'Air', 'Oil'],
      fact: 'About 71% of the Earth is covered with water.',
    ),
    hi: PaheliText(
      riddle: 'हाथ से पकड़ो, फिसल जाऊँ,\nप्यास बुझाऊँ, रंग न पाऊँ।',
      hint: 'मेरे बिना कोई जी नहीं सकता।',
      answer: 'पानी',
      wrong: ['दूध', 'हवा', 'तेल'],
      fact: 'धरती का लगभग 71% हिस्सा पानी से ढका है।',
    ),
  ),
  Paheli(
    id: 'heart',
    emoji: '❤️',
    en: PaheliText(
      riddle: 'Day and night I go thump-thump,\nI send blood round with every pump.',
      hint: 'I am on the left side of your chest.',
      answer: 'The heart',
      wrong: ['The lungs', 'The brain', 'A clock'],
      fact: 'The heart beats about one lakh times a day.',
    ),
    hi: PaheliText(
      riddle: 'रात-दिन मैं धक-धक करूँ,\nपूरे तन में ख़ून भरूँ।',
      hint: 'मैं सीने के बाईं ओर हूँ।',
      answer: 'दिल',
      wrong: ['फेफड़े', 'दिमाग़', 'घड़ी'],
      fact: 'दिल एक दिन में लगभग एक लाख बार धड़कता है।',
    ),
  ),
  Paheli(
    id: 'rainbow',
    emoji: '🌈',
    en: PaheliText(
      riddle: 'A necklace of seven colours, see,\nthe sun after rain brings out me.',
      hint: 'I look like a bow in the sky.',
      answer: 'A rainbow',
      wrong: ['A butterfly', 'A kite', 'A flower'],
      fact: 'To see a rainbow, the Sun must be behind you.',
    ),
    hi: PaheliText(
      riddle: 'सात रंग की मेरी माला,\nबारिश के बाद धूप ने निकाला।',
      hint: 'मैं आसमान में धनुष जैसा दिखता हूँ।',
      answer: 'इंद्रधनुष',
      wrong: ['तितली', 'पतंग', 'फूल'],
      fact: 'इंद्रधनुष देखने के लिए सूरज आपकी पीठ के पीछे होना चाहिए।',
    ),
  ),
  Paheli(
    id: 'bee',
    emoji: '🐝',
    en: PaheliText(
      riddle: 'I take sweet juice from flowers bright,\nand make a treasure, golden light.\nI buzz and fly from place to place,\nwho am I? Name my race!',
      hint: 'I make honey.',
      answer: 'A honeybee',
      wrong: ['A butterfly', 'An ant', 'A mosquito'],
      fact: 'Bees carry pollen between flowers, which helps crops grow.',
    ),
    hi: PaheliText(
      riddle: 'फूलों से रस चुराती हूँ,\nमीठा ख़ज़ाना बनाती हूँ।\nभिन-भिन करती उड़ती जाऊँ,\nबोलो मैं क्या कहलाऊँ?',
      hint: 'मैं शहद बनाती हूँ।',
      answer: 'मधुमक्खी',
      wrong: ['तितली', 'चींटी', 'मच्छर'],
      fact:
          'मधुमक्खियाँ फूलों का पराग फैलाकर फ़सलों को बढ़ने में मदद करती हैं।',
    ),
  ),
  Paheli(
    id: 'ant',
    emoji: '🐜',
    en: PaheliText(
      riddle: 'Tiny but such a hard worker,\nI lift loads far heavier than me.\nI walk in lines and never tire,\nwho am I? Let’s see!',
      hint: 'I find sugar very fast.',
      answer: 'An ant',
      wrong: ['A fly', 'A mosquito', 'A spider'],
      fact: 'An ant can lift things many times heavier than itself.',
    ),
    hi: PaheliText(
      riddle: 'छोटी-सी पर बड़ी मेहनती,\nअपने से भारी बोझ उठाती।\nक़तार में चलती, कभी न थकती,\nबोलो कौन है जो इतना करती?',
      hint: 'मैं चीनी के पास जल्दी पहुँच जाती हूँ।',
      answer: 'चींटी',
      wrong: ['मक्खी', 'मच्छर', 'मकड़ी'],
      fact: 'चींटी अपने वज़न से कई गुना भारी चीज़ उठा सकती है।',
    ),
  ),
];
