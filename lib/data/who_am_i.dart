import 'dart:math' as math;

import '../l10n/language.dart';

/// One language's words for a "Who am I?" puzzle.
class WhoAmIText {
  const WhoAmIText({
    required this.clues,
    required this.answer,
    required this.wrong,
    required this.fact,
  });

  /// Hardest clue first, easiest last.
  final List<String> clues;
  final String answer;

  /// Three wrong answers shown with the right one.
  final List<String> wrong;

  /// A bonus fact Boojho tells after the answer.
  final String fact;
}

/// 🕵️ A "Who am I?" puzzle: clues are shown one at a time, and the fewer
/// clues you need, the more points you get.
class WhoAmI {
  const WhoAmI({
    required this.id,
    required this.emoji,
    required this.subject,
    required this.en,
    required this.hi,
  });

  final String id;
  final String emoji;

  /// History, Geography, Politics, Science, Economy or Sports.
  final String subject;
  final WhoAmIText en;
  final WhoAmIText hi;

  /// The words in the app's language.
  WhoAmIText get text => Language.isHindi ? hi : en;
}

/// Points for a right answer after [cluesSeen] clues: 40, 30, 20, 10.
int whoAmIPoints(int cluesSeen) => (5 - cluesSeen).clamp(1, 4) * 10;

/// How many puzzles in one round.
const int whoAmIRoundSize = 10;

/// A new mix of puzzles for one round.
List<WhoAmI> whoAmIRound([math.Random? random]) {
  final all = [...whoAmIPuzzles]..shuffle(random ?? math.Random());
  return all.take(whoAmIRoundSize).toList();
}

/// Written for JaKnow in our own words.
const List<WhoAmI> whoAmIPuzzles = [
  WhoAmI(
    id: 'gandhi',
    emoji: '👓',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'I worked as a lawyer in South Africa for about 20 years.',
        'I lived in ashrams at Sabarmati and Sevagram.',
        'In 1930 I walked to Dandi to make salt from the sea.',
        'People call me Bapu, the Father of the Nation.',
      ],
      answer: 'Mahatma Gandhi',
      wrong: [
        'Jawaharlal Nehru',
        'Bal Gangadhar Tilak',
        'Gopal Krishna Gokhale',
      ],
      fact: 'Gandhi’s birthday, 2 October, is also the International Day of Non-Violence.',
    ),
    hi: WhoAmIText(
      clues: [
        'मैंने लगभग 20 साल दक्षिण अफ़्रीका में वकील के रूप में काम किया।',
        'मैं साबरमती और सेवाग्राम के आश्रमों में रहा।',
        '1930 में मैं समुद्र से नमक बनाने दांडी तक पैदल गया।',
        'लोग मुझे बापू, राष्ट्रपिता कहते हैं।',
      ],
      answer: 'महात्मा गांधी',
      wrong: ['जवाहरलाल नेहरू', 'बाल गंगाधर तिलक', 'गोपाल कृष्ण गोखले'],
      fact: 'गांधी जी का जन्मदिन, 2 अक्टूबर, अंतरराष्ट्रीय अहिंसा दिवस भी है।',
    ),
  ),
  WhoAmI(
    id: 'taj_mahal',
    emoji: '🕌',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'About 20,000 workers took around 20 years to build me.',
        'I stand on the bank of the Yamuna river in Agra.',
        'I am made of white marble with precious stones set into it.',
        'Shah Jahan built me in memory of his wife Mumtaz Mahal.',
      ],
      answer: 'Taj Mahal',
      wrong: ['Red Fort', 'Humayun’s Tomb', 'Qutub Minar'],
      fact: 'The Taj Mahal became a UNESCO World Heritage Site in 1983.',
    ),
    hi: WhoAmIText(
      clues: [
        'मुझे बनाने में लगभग 20,000 कारीगरों को करीब 20 साल लगे।',
        'मैं आगरा में यमुना नदी के किनारे खड़ा हूँ।',
        'मैं सफ़ेद संगमरमर से बना हूँ, जिसमें क़ीमती पत्थर जड़े हैं।',
        'शाहजहाँ ने मुझे अपनी पत्नी मुमताज़ महल की याद में बनवाया।',
      ],
      answer: 'ताजमहल',
      wrong: ['लाल क़िला', 'हुमायूँ का मक़बरा', 'क़ुतुब मीनार'],
      fact: 'ताजमहल 1983 में यूनेस्को विश्व धरोहर स्थल बना।',
    ),
  ),
  WhoAmI(
    id: 'ambedkar',
    emoji: '📘',
    subject: 'Politics',
    en: WhoAmIText(
      clues: [
        'I was born in Mhow, in today’s Madhya Pradesh, in 1891.',
        'I earned doctorates from Columbia University and the London School of Economics.',
        'I was independent India’s first Law Minister.',
        'I chaired the Drafting Committee of the Constitution.',
      ],
      answer: 'Dr B. R. Ambedkar',
      wrong: ['Dr Rajendra Prasad', 'Sardar Vallabhbhai Patel', 'B. N. Rau'],
      fact: 'His birthday, 14 April, is celebrated as Ambedkar Jayanti.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरा जन्म 1891 में महू में हुआ, जो आज मध्य प्रदेश में है।',
        'मैंने कोलंबिया विश्वविद्यालय और लंदन स्कूल ऑफ़ इकोनॉमिक्स से डॉक्टरेट की।',
        'मैं आज़ाद भारत का पहला क़ानून मंत्री था।',
        'मैं संविधान की प्रारूप समिति का अध्यक्ष था।',
      ],
      answer: 'डॉ. बी. आर. आंबेडकर',
      wrong: ['डॉ. राजेंद्र प्रसाद', 'सरदार वल्लभभाई पटेल', 'बी. एन. राव'],
      fact: 'उनका जन्मदिन, 14 अप्रैल, आंबेडकर जयंती के रूप में मनाया जाता है।',
    ),
  ),
  WhoAmI(
    id: 'ganga',
    emoji: '🌊',
    subject: 'Geography',
    en: WhoAmIText(
      clues: [
        'I begin at the Gangotri glacier, where I am called Bhagirathi.',
        'I meet the Alaknanda river at Devprayag.',
        'Varanasi and Patna stand on my banks.',
        'I am India’s national river.',
      ],
      answer: 'Ganga',
      wrong: ['Yamuna', 'Brahmaputra', 'Godavari'],
      fact: 'The Ganga was declared India’s national river in 2008.',
    ),
    hi: WhoAmIText(
      clues: [
        'मैं गंगोत्री हिमनद से निकलती हूँ, जहाँ मुझे भागीरथी कहते हैं।',
        'देवप्रयाग में मुझसे अलकनंदा नदी मिलती है।',
        'वाराणसी और पटना मेरे किनारे बसे हैं।',
        'मैं भारत की राष्ट्रीय नदी हूँ।',
      ],
      answer: 'गंगा',
      wrong: ['यमुना', 'ब्रह्मपुत्र', 'गोदावरी'],
      fact: 'गंगा को 2008 में भारत की राष्ट्रीय नदी घोषित किया गया।',
    ),
  ),
  WhoAmI(
    id: 'kalpana_chawla',
    emoji: '🚀',
    subject: 'Science',
    en: WhoAmIText(
      clues: [
        'I was born in Karnal, Haryana.',
        'I studied aerospace engineering and moved to the USA.',
        'In 1997 I flew on the space shuttle Columbia.',
        'I was the first woman of Indian origin to go to space.',
      ],
      answer: 'Kalpana Chawla',
      wrong: ['Sunita Williams', 'Tessy Thomas', 'Ritu Karidhal'],
      fact: 'She died in 2003 when Columbia broke apart while coming back to Earth.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरा जन्म करनाल, हरियाणा में हुआ।',
        'मैंने एयरोस्पेस इंजीनियरिंग पढ़ी और अमेरिका चली गई।',
        '1997 में मैंने अंतरिक्ष यान कोलंबिया में उड़ान भरी।',
        'मैं अंतरिक्ष जाने वाली भारतीय मूल की पहली महिला थी।',
      ],
      answer: 'कल्पना चावला',
      wrong: ['सुनीता विलियम्स', 'टेसी थॉमस', 'रितु करिधाल'],
      fact: '2003 में धरती पर लौटते समय कोलंबिया यान टूट गया और उनकी मृत्यु हो गई।',
    ),
  ),
  WhoAmI(
    id: 'ashoka',
    emoji: '🦁',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'My grandfather founded the Maurya Empire.',
        'I fought a bloody war in Kalinga.',
        'After that war I followed the Buddha’s path of peace.',
        'The lions on India’s national emblem come from my pillar at Sarnath.',
      ],
      answer: 'Ashoka',
      wrong: ['Chandragupta Maurya', 'Bindusara', 'Harshavardhana'],
      fact: 'The wheel on India’s flag also comes from his lion pillar at Sarnath.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरे दादा ने मौर्य साम्राज्य की स्थापना की।',
        'मैंने कलिंग में एक भयानक युद्ध लड़ा।',
        'उस युद्ध के बाद मैंने बुद्ध का शांति का रास्ता अपनाया।',
        'भारत के राष्ट्रीय प्रतीक के शेर सारनाथ के मेरे स्तंभ से लिए गए हैं।',
      ],
      answer: 'अशोक',
      wrong: ['चंद्रगुप्त मौर्य', 'बिंदुसार', 'हर्षवर्धन'],
      fact: 'हमारे तिरंगे का चक्र भी सारनाथ के उनके सिंह स्तंभ से आया है।',
    ),
  ),
  WhoAmI(
    id: 'lakshmibai',
    emoji: '⚔️',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'I was born in Varanasi and named Manikarnika.',
        'I married the Raja of Jhansi.',
        'The British refused to accept my adopted son as the next ruler.',
        'I fought the British bravely in the revolt of 1857.',
      ],
      answer: 'Rani Lakshmibai',
      wrong: ['Begum Hazrat Mahal', 'Rani Durgavati', 'Rani Chennamma'],
      fact: 'She died fighting near Gwalior in 1858.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरा जन्म वाराणसी में हुआ और नाम मणिकर्णिका रखा गया।',
        'मेरा विवाह झाँसी के राजा से हुआ।',
        'अंग्रेज़ों ने मेरे गोद लिए बेटे को अगला राजा मानने से इनकार किया।',
        'मैंने 1857 के विद्रोह में अंग्रेज़ों से बहादुरी से लड़ाई की।',
      ],
      answer: 'रानी लक्ष्मीबाई',
      wrong: ['बेगम हज़रत महल', 'रानी दुर्गावती', 'रानी चेन्नम्मा'],
      fact: '1858 में ग्वालियर के पास लड़ते हुए वे शहीद हुईं।',
    ),
  ),
  WhoAmI(
    id: 'patel',
    emoji: '🗿',
    subject: 'Politics',
    en: WhoAmIText(
      clues: [
        'I led the Bardoli Satyagraha of farmers in 1928.',
        'I was India’s first Deputy Prime Minister and Home Minister.',
        'I brought more than 500 princely states into India.',
        'My 182-metre Statue of Unity stands in Gujarat.',
      ],
      answer: 'Sardar Vallabhbhai Patel',
      wrong: [
        'Jawaharlal Nehru',
        'C. Rajagopalachari',
        'Maulana Abul Kalam Azad',
      ],
      fact: 'His birthday, 31 October, is National Unity Day (Rashtriya Ekta Diwas).',
    ),
    hi: WhoAmIText(
      clues: [
        '1928 में मैंने किसानों के बारडोली सत्याग्रह का नेतृत्व किया।',
        'मैं भारत का पहला उप-प्रधानमंत्री और गृह मंत्री था।',
        'मैंने 500 से ज़्यादा रियासतों को भारत में मिलाया।',
        'गुजरात में मेरी 182 मीटर ऊँची स्टैच्यू ऑफ़ यूनिटी खड़ी है।',
      ],
      answer: 'सरदार वल्लभभाई पटेल',
      wrong: ['जवाहरलाल नेहरू', 'सी. राजगोपालाचारी', 'मौलाना अबुल कलाम आज़ाद'],
      fact: 'उनका जन्मदिन, 31 अक्टूबर, राष्ट्रीय एकता दिवस है।',
    ),
  ),
  WhoAmI(
    id: 'kerala',
    emoji: '🛶',
    subject: 'Geography',
    en: WhoAmIText(
      clues: [
        'Kathakali, a dance-drama with painted faces, is my classical art.',
        'The monsoon usually reaches India through me first, around 1 June.',
        'I am famous for backwaters and houseboats.',
        'I am called “God’s Own Country”.',
      ],
      answer: 'Kerala',
      wrong: ['Goa', 'Karnataka', 'Tamil Nadu'],
      fact:
          'Kerala is known for having the highest literacy rate among states.',
    ),
    hi: WhoAmIText(
      clues: [
        'कथकली, रंगे हुए चेहरों वाला नृत्य-नाटक, मेरी शास्त्रीय कला है।',
        'मानसून आम तौर पर 1 जून के आसपास सबसे पहले मुझसे भारत में आता है।',
        'मैं बैकवाटर और हाउसबोट के लिए प्रसिद्ध हूँ।',
        'मुझे “ईश्वर का अपना देश” कहते हैं।',
      ],
      answer: 'केरल',
      wrong: ['गोवा', 'कर्नाटक', 'तमिलनाडु'],
      fact: 'केरल राज्यों में सबसे ऊँची साक्षरता दर के लिए जाना जाता है।',
    ),
  ),
  WhoAmI(
    id: 'kalam',
    emoji: '🛰️',
    subject: 'Science',
    en: WhoAmIText(
      clues: [
        'I was born in Rameswaram, Tamil Nadu, in 1931.',
        'I led the team that built India’s first satellite launch vehicle, SLV-3.',
        'People call me the Missile Man of India.',
        'I was India’s 11th President.',
      ],
      answer: 'Dr A. P. J. Abdul Kalam',
      wrong: ['Vikram Sarabhai', 'Homi J. Bhabha', 'C. V. Raman'],
      fact: 'He was given the Bharat Ratna in 1997.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरा जन्म 1931 में रामेश्वरम, तमिलनाडु में हुआ।',
        'मैंने भारत का पहला उपग्रह प्रक्षेपण यान, SLV-3, बनाने वाली टीम का नेतृत्व किया।',
        'लोग मुझे भारत का मिसाइल मैन कहते हैं।',
        'मैं भारत का 11वाँ राष्ट्रपति था।',
      ],
      answer: 'डॉ. ए. पी. जे. अब्दुल कलाम',
      wrong: ['विक्रम साराभाई', 'होमी जे. भाभा', 'सी. वी. रमन'],
      fact: 'उन्हें 1997 में भारत रत्न दिया गया।',
    ),
  ),
  WhoAmI(
    id: 'red_fort',
    emoji: '🏰',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'I was built when Shah Jahan moved his capital to Delhi.',
        'My thick walls are made of red sandstone.',
        'In Hindi my name is Lal Qila.',
        'The Prime Minister hoists the flag on my walls every Independence Day.',
      ],
      answer: 'Red Fort',
      wrong: ['Agra Fort', 'Purana Qila', 'Golconda Fort'],
      fact: 'The Red Fort became a UNESCO World Heritage Site in 2007.',
    ),
    hi: WhoAmIText(
      clues: [
        'मुझे तब बनाया गया जब शाहजहाँ अपनी राजधानी दिल्ली ले आया।',
        'मेरी मोटी दीवारें लाल बलुआ पत्थर की हैं।',
        'अंग्रेज़ी में मुझे Red Fort कहते हैं।',
        'हर स्वतंत्रता दिवस पर प्रधानमंत्री मेरी दीवार पर झंडा फहराते हैं।',
      ],
      answer: 'लाल क़िला',
      wrong: ['आगरा का क़िला', 'पुराना क़िला', 'गोलकुंडा क़िला'],
      fact: 'लाल क़िला 2007 में यूनेस्को विश्व धरोहर स्थल बना।',
    ),
  ),
  WhoAmI(
    id: 'tagore',
    emoji: '✍️',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'I started a school at Santiniketan that grew into Visva-Bharati.',
        'I painted pictures and wrote more than 2,000 songs.',
        'In 1913 I became the first Asian to win a Nobel Prize.',
        'I wrote Jana Gana Mana, India’s national anthem.',
      ],
      answer: 'Rabindranath Tagore',
      wrong: [
        'Bankim Chandra Chattopadhyay',
        'Sarojini Naidu',
        'Munshi Premchand',
      ],
      fact: 'He also wrote Amar Shonar Bangla, the national anthem of Bangladesh.',
    ),
    hi: WhoAmIText(
      clues: [
        'मैंने शांतिनिकेतन में एक स्कूल शुरू किया, जो आगे चलकर विश्व-भारती बना।',
        'मैंने चित्र बनाए और 2,000 से ज़्यादा गीत लिखे।',
        '1913 में मैं नोबेल पुरस्कार जीतने वाला पहला एशियाई बना।',
        'मैंने भारत का राष्ट्रगान जन गण मन लिखा।',
      ],
      answer: 'रवींद्रनाथ टैगोर',
      wrong: ['बंकिम चंद्र चट्टोपाध्याय', 'सरोजिनी नायडू', 'मुंशी प्रेमचंद'],
      fact: 'उन्होंने बांग्लादेश का राष्ट्रगान आमार शोनार बांग्ला भी लिखा।',
    ),
  ),
  WhoAmI(
    id: 'chandrayaan3',
    emoji: '🌙',
    subject: 'Science',
    en: WhoAmIText(
      clues: [
        'I was launched from Sriharikota in July 2023.',
        'My lander is called Vikram and my rover is called Pragyan.',
        'I landed near the Moon’s south pole.',
        'I made India the fourth country to land softly on the Moon.',
      ],
      answer: 'Chandrayaan-3',
      wrong: ['Mangalyaan', 'Aditya-L1', 'Chandrayaan-2'],
      fact: '23 August, the day it landed, is now India’s National Space Day.',
    ),
    hi: WhoAmIText(
      clues: [
        'मुझे जुलाई 2023 में श्रीहरिकोटा से छोड़ा गया।',
        'मेरे लैंडर का नाम विक्रम और रोवर का नाम प्रज्ञान है।',
        'मैं चंद्रमा के दक्षिणी ध्रुव के पास उतरा।',
        'मेरी वजह से भारत चंद्रमा पर धीरे से उतरने वाला चौथा देश बना।',
      ],
      answer: 'चंद्रयान-3',
      wrong: ['मंगलयान', 'आदित्य-L1', 'चंद्रयान-2'],
      fact: '23 अगस्त, जिस दिन यह उतरा, अब भारत का राष्ट्रीय अंतरिक्ष दिवस है।',
    ),
  ),
  WhoAmI(
    id: 'bhagat_singh',
    emoji: '✊',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'I was born in 1907 in Punjab, in a village now in Pakistan.',
        'I made “Inquilab Zindabad” a famous slogan.',
        'In 1929 I threw harmless bombs in the Central Legislative Assembly.',
        'I was hanged with Rajguru and Sukhdev in 1931.',
      ],
      answer: 'Bhagat Singh',
      wrong: ['Chandrashekhar Azad', 'Ram Prasad Bismil', 'Udham Singh'],
      fact:
          '23 March, the day of their hanging, is remembered as Shaheed Diwas.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरा जन्म 1907 में पंजाब के एक गाँव में हुआ, जो अब पाकिस्तान में है।',
        'मैंने “इंक़लाब ज़िंदाबाद” को मशहूर नारा बनाया।',
        '1929 में मैंने केंद्रीय विधान सभा में बिना नुक़सान वाले बम फेंके।',
        '1931 में मुझे राजगुरु और सुखदेव के साथ फाँसी दी गई।',
      ],
      answer: 'भगत सिंह',
      wrong: ['चंद्रशेखर आज़ाद', 'राम प्रसाद बिस्मिल', 'उधम सिंह'],
      fact:
          '23 मार्च, उनकी फाँसी का दिन, शहीद दिवस के रूप में याद किया जाता है।',
    ),
  ),
  WhoAmI(
    id: 'himalayas',
    emoji: '🏔️',
    subject: 'Geography',
    en: WhoAmIText(
      clues: [
        'I was formed when the Indian plate pushed into the Eurasian plate.',
        'I have three ranges side by side: Himadri, Himachal and Shiwaliks.',
        'The Ganga and Yamuna begin in my glaciers.',
        'Mount Everest is my highest peak.',
      ],
      answer: 'The Himalayas',
      wrong: ['The Aravalli Range', 'The Western Ghats', 'The Vindhya Range'],
      fact: 'The Himalayas are still rising by a few millimetres every year.',
    ),
    hi: WhoAmIText(
      clues: [
        'मैं तब बना जब भारतीय प्लेट यूरेशियाई प्लेट से टकराई।',
        'मेरी तीन श्रेणियाँ साथ-साथ हैं: हिमाद्रि, हिमाचल और शिवालिक।',
        'गंगा और यमुना मेरे हिमनदों से निकलती हैं।',
        'माउंट एवरेस्ट मेरी सबसे ऊँची चोटी है।',
      ],
      answer: 'हिमालय',
      wrong: ['अरावली पर्वतमाला', 'पश्चिमी घाट', 'विंध्य पर्वतमाला'],
      fact: 'हिमालय आज भी हर साल कुछ मिलीमीटर ऊँचा हो रहा है।',
    ),
  ),
  WhoAmI(
    id: 'akbar',
    emoji: '👑',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'I became emperor at 13, after my father Humayun died.',
        'My army won the Second Battle of Panipat in 1556.',
        'I built the city of Fatehpur Sikri.',
        'Birbal and Tansen were among the “nine jewels” of my court.',
      ],
      answer: 'Akbar',
      wrong: ['Babur', 'Shah Jahan', 'Aurangzeb'],
      fact: 'In 1564 he removed the jizya tax on non-Muslims.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरे पिता हुमायूँ की मृत्यु के बाद मैं 13 साल की उम्र में बादशाह बना।',
        'मेरी सेना ने 1556 में पानीपत की दूसरी लड़ाई जीती।',
        'मैंने फ़तेहपुर सीकरी शहर बसाया।',
        'बीरबल और तानसेन मेरे दरबार के “नवरत्नों” में थे।',
      ],
      answer: 'अकबर',
      wrong: ['बाबर', 'शाहजहाँ', 'औरंगज़ेब'],
      fact: '1564 में उन्होंने ग़ैर-मुसलमानों पर लगने वाला जज़िया कर हटा दिया।',
    ),
  ),
  WhoAmI(
    id: 'qutub_minar',
    emoji: '🗼',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'Qutb-ud-din Aibak started building me around 1199.',
        'Iltutmish added more storeys to me.',
        'I stand in Mehrauli, Delhi, near an iron pillar that does not rust.',
        'I am a tower about 73 metres tall, made of red sandstone and marble.',
      ],
      answer: 'Qutub Minar',
      wrong: ['Charminar', 'Vijay Stambh', 'Gol Gumbaz'],
      fact: 'The Qutub Minar became a UNESCO World Heritage Site in 1993.',
    ),
    hi: WhoAmIText(
      clues: [
        'क़ुतुबुद्दीन ऐबक ने लगभग 1199 में मुझे बनवाना शुरू किया।',
        'इल्तुतमिश ने मुझमें और मंज़िलें जोड़ीं।',
        'मैं दिल्ली के महरौली में, कभी जंग न लगने वाले लौह स्तंभ के पास खड़ी हूँ।',
        'मैं लाल बलुआ पत्थर और संगमरमर की लगभग 73 मीटर ऊँची मीनार हूँ।',
      ],
      answer: 'क़ुतुब मीनार',
      wrong: ['चारमीनार', 'विजय स्तंभ', 'गोल गुंबद'],
      fact: 'क़ुतुब मीनार 1993 में यूनेस्को विश्व धरोहर स्थल बनी।',
    ),
  ),
  WhoAmI(
    id: 'pv_sindhu',
    emoji: '🏸',
    subject: 'Sports',
    en: WhoAmIText(
      clues: [
        'I was born in Hyderabad in 1995; both my parents played volleyball.',
        'I became world champion in 2019.',
        'I won Olympic silver at Rio 2016 and bronze at Tokyo 2020.',
        'My sport is badminton.',
      ],
      answer: 'P. V. Sindhu',
      wrong: ['Saina Nehwal', 'Mary Kom', 'Mirabai Chanu'],
      fact: 'She was the first Indian woman to win two individual Olympic medals.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरा जन्म 1995 में हैदराबाद में हुआ; मेरे माता-पिता दोनों वॉलीबॉल खेलते थे।',
        'मैं 2019 में विश्व चैंपियन बनी।',
        'मैंने रियो 2016 में ओलंपिक रजत और टोक्यो 2020 में कांस्य जीता।',
        'मेरा खेल बैडमिंटन है।',
      ],
      answer: 'पी. वी. सिंधु',
      wrong: ['साइना नेहवाल', 'मैरी कॉम', 'मीराबाई चानू'],
      fact: 'वे दो व्यक्तिगत ओलंपिक पदक जीतने वाली पहली भारतीय महिला बनीं।',
    ),
  ),
  WhoAmI(
    id: 'constitution',
    emoji: '📜',
    subject: 'Politics',
    en: WhoAmIText(
      clues: [
        'A Constituent Assembly took nearly three years to make me.',
        'I was written by hand, in English and in Hindi.',
        'My Preamble begins with “We, the people of India”.',
        'I came into force on 26 January 1950.',
      ],
      answer: 'The Constitution of India',
      wrong: [
        'The Government of India Act, 1935',
        'The Objectives Resolution',
        'The Indian Independence Act',
      ],
      fact: '26 November, the day it was adopted in 1949, is Constitution Day.',
    ),
    hi: WhoAmIText(
      clues: [
        'संविधान सभा को मुझे बनाने में लगभग तीन साल लगे।',
        'मुझे हाथ से, अंग्रेज़ी और हिन्दी में लिखा गया।',
        'मेरी प्रस्तावना “हम, भारत के लोग” से शुरू होती है।',
        'मैं 26 जनवरी 1950 को लागू हुआ।',
      ],
      answer: 'भारत का संविधान',
      wrong: [
        'भारत सरकार अधिनियम, 1935',
        'उद्देश्य प्रस्ताव',
        'भारतीय स्वतंत्रता अधिनियम',
      ],
      fact: '26 नवंबर, जिस दिन 1949 में इसे अपनाया गया, संविधान दिवस है।',
    ),
  ),
  WhoAmI(
    id: 'shivaji',
    emoji: '🐎',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'I was born at Shivneri fort in 1630.',
        'My mother Jijabai told me stories of brave heroes.',
        'I built a strong navy and many sea forts.',
        'I was crowned Chhatrapati at Raigad in 1674.',
      ],
      answer: 'Chhatrapati Shivaji Maharaj',
      wrong: ['Sambhaji', 'Peshwa Baji Rao I', 'Maharana Pratap'],
      fact: 'In 2025, twelve forts of the Maratha military landscape became a UNESCO World Heritage Site.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरा जन्म 1630 में शिवनेरी क़िले में हुआ।',
        'मेरी माँ जीजाबाई मुझे वीरों की कहानियाँ सुनाती थीं।',
        'मैंने एक मज़बूत नौसेना और कई समुद्री क़िले बनाए।',
        '1674 में रायगढ़ में मेरा छत्रपति के रूप में राज्याभिषेक हुआ।',
      ],
      answer: 'छत्रपति शिवाजी महाराज',
      wrong: ['संभाजी', 'पेशवा बाजीराव प्रथम', 'महाराणा प्रताप'],
      fact: '2025 में मराठा सैन्य परिदृश्य के बारह क़िले यूनेस्को विश्व धरोहर स्थल बने।',
    ),
  ),
  WhoAmI(
    id: 'sachin',
    emoji: '🏏',
    subject: 'Sports',
    en: WhoAmIText(
      clues: [
        'I played my first Test for India at 16, in Pakistan in 1989.',
        'In 2010 I scored the first double century in men’s ODI cricket.',
        'I scored 100 international centuries.',
        'Fans call me the Master Blaster.',
      ],
      answer: 'Sachin Tendulkar',
      wrong: ['Sunil Gavaskar', 'Virat Kohli', 'Rahul Dravid'],
      fact: 'In 2014 he became the first sportsperson to get the Bharat Ratna.',
    ),
    hi: WhoAmIText(
      clues: [
        'मैंने 16 साल की उम्र में, 1989 में पाकिस्तान में, भारत के लिए पहला टेस्ट खेला।',
        '2010 में मैंने पुरुषों के वनडे क्रिकेट का पहला दोहरा शतक लगाया।',
        'मैंने 100 अंतरराष्ट्रीय शतक लगाए।',
        'प्रशंसक मुझे मास्टर ब्लास्टर कहते हैं।',
      ],
      answer: 'सचिन तेंदुलकर',
      wrong: ['सुनील गावस्कर', 'विराट कोहली', 'राहुल द्रविड़'],
      fact: '2014 में वे भारत रत्न पाने वाले पहले खिलाड़ी बने।',
    ),
  ),
  WhoAmI(
    id: 'rbi',
    emoji: '🏦',
    subject: 'Economy',
    en: WhoAmIText(
      clues: [
        'I was set up on 1 April 1935.',
        'My headquarters is in Mumbai.',
        'I issue India’s currency notes, except the one-rupee note.',
        'I am India’s central bank.',
      ],
      answer: 'Reserve Bank of India',
      wrong: ['State Bank of India', 'SEBI', 'NITI Aayog'],
      fact: 'The Reserve Bank of India was nationalised in 1949.',
    ),
    hi: WhoAmIText(
      clues: [
        'मेरी स्थापना 1 अप्रैल 1935 को हुई।',
        'मेरा मुख्यालय मुंबई में है।',
        'एक रुपये के नोट को छोड़कर भारत के सारे नोट मैं जारी करता हूँ।',
        'मैं भारत का केंद्रीय बैंक हूँ।',
      ],
      answer: 'भारतीय रिज़र्व बैंक',
      wrong: ['भारतीय स्टेट बैंक', 'सेबी', 'नीति आयोग'],
      fact: 'भारतीय रिज़र्व बैंक का 1949 में राष्ट्रीयकरण हुआ।',
    ),
  ),
  WhoAmI(
    id: 'thar',
    emoji: '🐪',
    subject: 'Geography',
    en: WhoAmIText(
      clues: [
        'Camels are the best way to travel across me.',
        'The Indira Gandhi Canal brings water to my dry land.',
        'Jaisalmer, the Golden City, stands on my sands.',
        'I am the Great Indian Desert, mostly in Rajasthan.',
      ],
      answer: 'Thar Desert',
      wrong: ['Rann of Kutch', 'Deccan Plateau', 'Cold desert of Ladakh'],
      fact: 'The Thar also spreads across the border into Pakistan.',
    ),
    hi: WhoAmIText(
      clues: [
        'मुझे पार करने का सबसे अच्छा तरीक़ा ऊँट है।',
        'इंदिरा गांधी नहर मेरी सूखी ज़मीन तक पानी लाती है।',
        'सोने का शहर जैसलमेर मेरी रेत पर बसा है।',
        'मैं महान भारतीय मरुस्थल हूँ, ज़्यादातर राजस्थान में।',
      ],
      answer: 'थार मरुस्थल',
      wrong: ['कच्छ का रण', 'दक्कन का पठार', 'लद्दाख का ठंडा मरुस्थल'],
      fact: 'थार सीमा पार पाकिस्तान तक भी फैला है।',
    ),
  ),
  WhoAmI(
    id: 'vivekananda',
    emoji: '🧡',
    subject: 'History',
    en: WhoAmIText(
      clues: [
        'Before I became a monk, my name was Narendranath Datta.',
        'My guru was Ramakrishna Paramahansa.',
        'In Chicago in 1893 I began a speech with “Sisters and Brothers of America”.',
        'My birthday, 12 January, is National Youth Day.',
      ],
      answer: 'Swami Vivekananda',
      wrong: [
        'Swami Dayananda Saraswati',
        'Raja Ram Mohan Roy',
        'Sri Aurobindo',
      ],
      fact: 'He founded the Ramakrishna Mission in 1897.',
    ),
    hi: WhoAmIText(
      clues: [
        'संन्यासी बनने से पहले मेरा नाम नरेंद्रनाथ दत्त था।',
        'मेरे गुरु रामकृष्ण परमहंस थे।',
        '1893 में शिकागो में मैंने भाषण “अमेरिका के बहनो और भाइयो” से शुरू किया।',
        'मेरा जन्मदिन, 12 जनवरी, राष्ट्रीय युवा दिवस है।',
      ],
      answer: 'स्वामी विवेकानंद',
      wrong: ['स्वामी दयानंद सरस्वती', 'राजा राममोहन राय', 'श्री अरबिंदो'],
      fact: 'उन्होंने 1897 में रामकृष्ण मिशन की स्थापना की।',
    ),
  ),
];
