import '../l10n/language.dart';
import 'lessons.dart';

/// One slide of a story: a big emoji and a few lines.
class StorySlide {
  const StorySlide(this.emoji, this.text);

  final String emoji;
  final String text;
}

/// 📖 A "You were there" story: short slides you tap through, like the
/// stories on social apps. Linked to the lesson that teaches more.
class Story {
  const Story({
    required this.id,
    required this.emoji,
    required this.titleEn,
    required this.titleHi,
    required this.lessonId,
    required this.colour,
    required this.en,
    required this.hi,
  });

  final String id;
  final String emoji;
  final String titleEn;
  final String titleHi;

  /// The lesson its last slide opens.
  final String lessonId;

  /// Which background (0–4, see `storyBackgrounds`).
  final int colour;
  final List<StorySlide> en;
  final List<StorySlide> hi;

  String get title => Language.isHindi ? titleHi : titleEn;
  List<StorySlide> get slides => Language.isHindi ? hi : en;
}

/// Any lesson as a story: its title, each key point, then "Remember".
List<StorySlide> storyFromLesson(Lesson lesson) {
  const emojis = ['💡', '🔎', '📌', '🧭', '⭐', '🗝️', '🎯', '📍'];
  return [
    StorySlide('📖', lesson.title),
    for (var i = 0; i < lesson.keyPoints.length; i++)
      StorySlide(emojis[i % emojis.length], lesson.keyPoints[i]),
    StorySlide('🧠', '${tr('Remember:')} ${lesson.remember}'),
  ];
}

/// Written for JaKnow in our own words.
const List<Story> stories = [
  Story(
    id: 'mohenjo_daro',
    emoji: '🏺',
    titleEn: 'A day in Mohenjo-daro',
    titleHi: 'मोहनजोदड़ो में एक दिन',
    lessonId: 'ancient-india-2',
    colour: 0,
    en: [
      StorySlide(
        '🌅',
        'It is about 4,500 years ago. You wake up in Mohenjo-daro, one of the biggest cities in the world.',
      ),
      StorySlide(
        '🧱',
        'Your street is straight and wide. The houses are built of baked bricks, all of the same size.',
      ),
      StorySlide(
        '💧',
        'Dirty water from your house flows into covered drains along the street. Very few cities anywhere had this then.',
      ),
      StorySlide(
        '🛁',
        'Nearby is the Great Bath, a large brick tank made watertight with a layer of natural tar.',
      ),
      StorySlide(
        '🐂',
        'Traders press square seals with animals, like a bull, into clay to mark their goods. Nobody can read their script even today!',
      ),
      StorySlide(
        '🏺',
        'You are living in the Harappan civilisation, also called the Indus Valley Civilisation.',
      ),
    ],
    hi: [
      StorySlide(
        '🌅',
        'लगभग 4,500 साल पहले की बात है। तुम मोहनजोदड़ो में जागते हो, जो दुनिया के सबसे बड़े शहरों में से एक है।',
      ),
      StorySlide(
        '🧱',
        'तुम्हारी गली सीधी और चौड़ी है। घर पकी हुई ईंटों से बने हैं, और सारी ईंटें एक ही नाप की हैं।',
      ),
      StorySlide(
        '💧',
        'तुम्हारे घर का गंदा पानी गली के किनारे ढकी हुई नालियों में बहता है। उस समय बहुत कम शहरों में ऐसा था।',
      ),
      StorySlide(
        '🛁',
        'पास में महान स्नानागार है, ईंटों का एक बड़ा कुंड जिसे प्राकृतिक तारकोल की परत से पानी-रोधी बनाया गया है।',
      ),
      StorySlide(
        '🐂',
        'व्यापारी अपने सामान पर निशान लगाने के लिए बैल जैसे जानवरों वाली चौकोर मुहरें मिट्टी पर दबाते हैं। उनकी लिपि आज तक कोई नहीं पढ़ पाया!',
      ),
      StorySlide(
        '🏺',
        'तुम हड़प्पा सभ्यता में रह रहे हो, जिसे सिंधु घाटी सभ्यता भी कहते हैं।',
      ),
    ],
  ),
  Story(
    id: 'kalinga',
    emoji: '🦁',
    titleEn: 'After the battle of Kalinga',
    titleHi: 'कलिंग युद्ध के बाद',
    lessonId: 'ancient-india-5',
    colour: 1,
    en: [
      StorySlide(
        '⚔️',
        'It is 261 BCE. Emperor Ashoka’s army has just won a great war in Kalinga, in today’s Odisha.',
      ),
      StorySlide(
        '😢',
        'You walk across the battlefield. It is full of the dead and the wounded.',
      ),
      StorySlide(
        '👑',
        'Ashoka sees the same sight. He is filled with deep sorrow at the suffering his war has caused.',
      ),
      StorySlide(
        '☸️',
        'He makes a promise: no more wars to win land. He will follow dhamma, a path of kindness and respect for all.',
      ),
      StorySlide(
        '🪨',
        'He has his messages carved on rocks and pillars across his empire, so that people everywhere can read them.',
      ),
      StorySlide(
        '🦁',
        'The lions on his pillar at Sarnath are now India’s national emblem.',
      ),
    ],
    hi: [
      StorySlide(
        '⚔️',
        '261 ईसा पूर्व का समय है। सम्राट अशोक की सेना ने अभी-अभी कलिंग में, जो आज ओडिशा में है, एक बड़ा युद्ध जीता है।',
      ),
      StorySlide(
        '😢',
        'तुम युद्ध के मैदान से गुज़रते हो। वह मृतकों और घायलों से भरा है।',
      ),
      StorySlide(
        '👑',
        'अशोक भी यही दृश्य देखते हैं। अपने युद्ध से हुई पीड़ा देखकर वे गहरे दुख से भर जाते हैं।',
      ),
      StorySlide(
        '☸️',
        'वे वचन लेते हैं: ज़मीन जीतने के लिए अब कोई युद्ध नहीं। वे धम्म का, यानी सबके प्रति दया और सम्मान का, रास्ता अपनाएँगे।',
      ),
      StorySlide(
        '🪨',
        'वे अपने संदेश पूरे साम्राज्य में चट्टानों और स्तंभों पर खुदवाते हैं, ताकि हर जगह लोग उन्हें पढ़ सकें।',
      ),
      StorySlide(
        '🦁',
        'सारनाथ के उनके स्तंभ के शेर आज भारत का राष्ट्रीय प्रतीक हैं।',
      ),
    ],
  ),
  Story(
    id: 'vijayanagara',
    emoji: '💎',
    titleEn: 'The market of Vijayanagara',
    titleHi: 'विजयनगर का बाज़ार',
    lessonId: 'gk-medieval-4',
    colour: 2,
    en: [
      StorySlide(
        '🐎',
        'It is the early 1500s. You are a traveller arriving in Vijayanagara, capital of a great empire in the south.',
      ),
      StorySlide(
        '👑',
        'Its king is Krishnadevaraya, a strong ruler who also writes poetry.',
      ),
      StorySlide(
        '💎',
        'In the bazaar, traders sell spices, cotton cloth, horses and even heaps of precious stones.',
      ),
      StorySlide(
        '🧭',
        'A traveller from Portugal wrote that the city looked as large as Rome.',
      ),
      StorySlide(
        '🛕',
        'Great temples, like the Virupaksha temple, rise beside the Tungabhadra river.',
      ),
      StorySlide(
        '🏛️',
        'Today its ruins at Hampi, in Karnataka, are a UNESCO World Heritage Site.',
      ),
    ],
    hi: [
      StorySlide(
        '🐎',
        '1500 के दशक की शुरुआत है। तुम एक यात्री हो जो दक्षिण के एक महान साम्राज्य की राजधानी विजयनगर पहुँचे हो।',
      ),
      StorySlide(
        '👑',
        'इसके राजा कृष्णदेवराय हैं, एक शक्तिशाली शासक जो कविता भी लिखते हैं।',
      ),
      StorySlide(
        '💎',
        'बाज़ार में व्यापारी मसाले, सूती कपड़ा, घोड़े और क़ीमती पत्थरों के ढेर तक बेचते हैं।',
      ),
      StorySlide(
        '🧭',
        'पुर्तगाल के एक यात्री ने लिखा कि यह शहर रोम जितना बड़ा दिखता था।',
      ),
      StorySlide(
        '🛕',
        'तुंगभद्रा नदी के किनारे विरुपाक्ष मंदिर जैसे विशाल मंदिर खड़े हैं।',
      ),
      StorySlide(
        '🏛️',
        'आज कर्नाटक के हम्पी में इसके खंडहर यूनेस्को विश्व धरोहर स्थल हैं।',
      ),
    ],
  ),
  Story(
    id: 'revolt_1857',
    emoji: '🔥',
    titleEn: 'Meerut, May 1857',
    titleHi: 'मेरठ, मई 1857',
    lessonId: 'gk-modern-3',
    colour: 3,
    en: [
      StorySlide(
        '🪖',
        'It is May 1857. You are an Indian soldier, a sepoy, in the British army at Meerut.',
      ),
      StorySlide(
        '🗣️',
        'A rumour spreads: the cartridges for the new rifle are greased with cow and pig fat.',
      ),
      StorySlide(
        '⛓️',
        'Soldiers who refuse to use them are punished and put in chains.',
      ),
      StorySlide(
        '🔥',
        'On 10 May the sepoys rise up, free their comrades and march to Delhi.',
      ),
      StorySlide(
        '👑',
        'They declare the old Mughal ruler, Bahadur Shah Zafar, their emperor.',
      ),
      StorySlide(
        '🗺️',
        'The revolt spreads to Kanpur, Lucknow, Jhansi and beyond. Many call it India’s First War of Independence.',
      ),
    ],
    hi: [
      StorySlide(
        '🪖',
        'मई 1857 है। तुम मेरठ में अंग्रेज़ी सेना के एक भारतीय सिपाही हो।',
      ),
      StorySlide(
        '🗣️',
        'एक अफ़वाह फैलती है: नई राइफ़ल के कारतूसों पर गाय और सुअर की चर्बी लगी है।',
      ),
      StorySlide(
        '⛓️',
        'जो सिपाही इन्हें इस्तेमाल करने से मना करते हैं, उन्हें सज़ा देकर ज़ंजीरों में बाँध दिया जाता है।',
      ),
      StorySlide(
        '🔥',
        '10 मई को सिपाही विद्रोह कर देते हैं, अपने साथियों को छुड़ाते हैं और दिल्ली की ओर कूच करते हैं।',
      ),
      StorySlide(
        '👑',
        'वे बूढ़े मुग़ल शासक बहादुर शाह ज़फ़र को अपना बादशाह घोषित करते हैं।',
      ),
      StorySlide(
        '🗺️',
        'विद्रोह कानपुर, लखनऊ, झाँसी और आगे तक फैल जाता है। कई लोग इसे भारत का पहला स्वतंत्रता संग्राम कहते हैं।',
      ),
    ],
  ),
  Story(
    id: 'salt_march',
    emoji: '🧂',
    titleEn: 'Walking to Dandi',
    titleHi: 'दांडी की ओर',
    lessonId: 'gk-modern-8',
    colour: 4,
    en: [
      StorySlide(
        '🚶',
        'It is 12 March 1930. You join Gandhi and 78 followers as they set out from Sabarmati Ashram.',
      ),
      StorySlide(
        '⚖️',
        'Why? A British law says Indians cannot make their own salt, and must pay a tax on it.',
      ),
      StorySlide(
        '🛤️',
        'You walk for 24 days, about 385 km. In every village, crowds come to watch and to join.',
      ),
      StorySlide(
        '🌊',
        'On 6 April at Dandi, Gandhi picks up salt from the shore. The law is broken!',
      ),
      StorySlide(
        '✊',
        'Soon thousands across India make salt. The Civil Disobedience Movement has begun.',
      ),
      StorySlide('🧂', 'A pinch of salt has become a symbol of freedom.'),
    ],
    hi: [
      StorySlide(
        '🚶',
        '12 मार्च 1930 है। तुम गांधी जी और उनके 78 साथियों के साथ साबरमती आश्रम से निकल पड़ते हो।',
      ),
      StorySlide(
        '⚖️',
        'क्यों? अंग्रेज़ों का एक क़ानून कहता है कि भारतीय अपना नमक ख़ुद नहीं बना सकते, और उन्हें उस पर कर देना होगा।',
      ),
      StorySlide(
        '🛤️',
        'तुम 24 दिन, लगभग 385 किलोमीटर चलते हो। हर गाँव में भीड़ देखने और साथ जुड़ने आती है।',
      ),
      StorySlide(
        '🌊',
        '6 अप्रैल को दांडी में गांधी जी समुद्र तट से नमक उठाते हैं। क़ानून टूट गया!',
      ),
      StorySlide(
        '✊',
        'जल्द ही पूरे भारत में हज़ारों लोग नमक बनाते हैं। सविनय अवज्ञा आंदोलन शुरू हो गया है।',
      ),
      StorySlide('🧂', 'एक चुटकी नमक आज़ादी का प्रतीक बन गया है।'),
    ],
  ),
  Story(
    id: 'constitution',
    emoji: '📜',
    titleEn: 'Writing the Constitution',
    titleHi: 'संविधान का लेखन',
    lessonId: 'gk-polity-1',
    colour: 0,
    en: [
      StorySlide(
        '🏛️',
        'It is 9 December 1946. You are in a hall in Delhi as the Constituent Assembly meets for the first time.',
      ),
      StorySlide(
        '📝',
        'Its members have one huge job: to write the rules for a free India.',
      ),
      StorySlide(
        '🗣️',
        'Dr B. R. Ambedkar leads the Drafting Committee. Members debate and vote on every part.',
      ),
      StorySlide(
        '⏳',
        'It takes nearly three years. The Constitution is adopted on 26 November 1949.',
      ),
      StorySlide(
        '🖋️',
        'The final copy is written by hand in beautiful lettering, and the members sign it on 24 January 1950.',
      ),
      StorySlide(
        '🇮🇳',
        'On 26 January 1950 it comes into force, and India becomes a republic.',
      ),
    ],
    hi: [
      StorySlide(
        '🏛️',
        '9 दिसंबर 1946 है। तुम दिल्ली के एक सभागार में हो, जहाँ संविधान सभा पहली बार मिल रही है।',
      ),
      StorySlide(
        '📝',
        'इसके सदस्यों के पास एक बहुत बड़ा काम है: आज़ाद भारत के लिए नियम लिखना।',
      ),
      StorySlide(
        '🗣️',
        'डॉ. बी. आर. आंबेडकर प्रारूप समिति का नेतृत्व करते हैं। सदस्य हर हिस्से पर बहस करते हैं और वोट देते हैं।',
      ),
      StorySlide(
        '⏳',
        'इसमें लगभग तीन साल लगते हैं। 26 नवंबर 1949 को संविधान अपनाया जाता है।',
      ),
      StorySlide(
        '🖋️',
        'अंतिम प्रति सुंदर अक्षरों में हाथ से लिखी जाती है, और सदस्य 24 जनवरी 1950 को उस पर हस्ताक्षर करते हैं।',
      ),
      StorySlide(
        '🇮🇳',
        '26 जनवरी 1950 को यह लागू होता है, और भारत गणतंत्र बन जाता है।',
      ),
    ],
  ),
  Story(
    id: 'midnight_1947',
    emoji: '🇮🇳',
    titleEn: 'The midnight of freedom',
    titleHi: 'आज़ादी की आधी रात',
    lessonId: 'gk-modern-10',
    colour: 1,
    en: [
      StorySlide(
        '📻',
        'It is the night of 14 August 1947. You sit by the radio as the clock nears midnight.',
      ),
      StorySlide(
        '🎙️',
        'In the Constituent Assembly, Jawaharlal Nehru gives his famous speech, “Tryst with Destiny”.',
      ),
      StorySlide(
        '🕛',
        'At the stroke of midnight, India becomes free after nearly two hundred years of British rule.',
      ),
      StorySlide(
        '🎉',
        'In the morning, people fill the streets with flags, songs and sweets.',
      ),
      StorySlide(
        '💔',
        'But there is sorrow too: the country has been divided, and Pakistan has been created.',
      ),
      StorySlide(
        '🧳',
        'Millions must leave their homes in the Partition. Freedom has come with great pain.',
      ),
    ],
    hi: [
      StorySlide(
        '📻',
        '14 अगस्त 1947 की रात है। घड़ी आधी रात के क़रीब है और तुम रेडियो के पास बैठे हो।',
      ),
      StorySlide(
        '🎙️',
        'संविधान सभा में जवाहरलाल नेहरू अपना प्रसिद्ध भाषण “नियति से साक्षात्कार” देते हैं।',
      ),
      StorySlide(
        '🕛',
        'ठीक आधी रात को, लगभग दो सौ साल के अंग्रेज़ी राज के बाद, भारत आज़ाद हो जाता है।',
      ),
      StorySlide(
        '🎉',
        'सुबह लोग झंडों, गीतों और मिठाइयों के साथ सड़कों पर उमड़ पड़ते हैं।',
      ),
      StorySlide(
        '💔',
        'पर दुख भी है: देश का बँटवारा हो गया है, और पाकिस्तान बन गया है।',
      ),
      StorySlide(
        '🧳',
        'विभाजन में लाखों लोगों को अपने घर छोड़ने पड़ते हैं। आज़ादी बहुत दर्द के साथ आई है।',
      ),
    ],
  ),
  Story(
    id: 'chandrayaan3',
    emoji: '🌙',
    titleEn: 'Landing on the Moon',
    titleHi: 'चंद्रमा पर उतरना',
    lessonId: 'bkj-science-5',
    colour: 2,
    en: [
      StorySlide(
        '📺',
        'It is the evening of 23 August 2023. You are watching ISRO’s control room on TV with millions of Indians.',
      ),
      StorySlide(
        '🛸',
        'Chandrayaan-3’s lander, Vikram, is slowly coming down towards the Moon.',
      ),
      StorySlide(
        '😬',
        'The last minutes are the hardest. The lander must slow down and land all by itself.',
      ),
      StorySlide(
        '🎉',
        'At 6:04 pm it touches down near the Moon’s south pole! The control room bursts into cheers.',
      ),
      StorySlide(
        '🥇',
        'India is the first country to land near the south pole, and the fourth to land softly on the Moon.',
      ),
      StorySlide(
        '🤖',
        'Then the rover, Pragyan, rolls out and studies the Moon’s soil.',
      ),
    ],
    hi: [
      StorySlide(
        '📺',
        '23 अगस्त 2023 की शाम है। तुम करोड़ों भारतीयों के साथ टीवी पर इसरो का नियंत्रण कक्ष देख रहे हो।',
      ),
      StorySlide(
        '🛸',
        'चंद्रयान-3 का लैंडर, विक्रम, धीरे-धीरे चंद्रमा की ओर उतर रहा है।',
      ),
      StorySlide(
        '😬',
        'आख़िरी मिनट सबसे कठिन हैं। लैंडर को ख़ुद ही रफ़्तार कम करके उतरना है।',
      ),
      StorySlide(
        '🎉',
        'शाम 6:04 बजे वह चंद्रमा के दक्षिणी ध्रुव के पास उतर जाता है! नियंत्रण कक्ष तालियों से गूँज उठता है।',
      ),
      StorySlide(
        '🥇',
        'भारत दक्षिणी ध्रुव के पास उतरने वाला पहला देश, और चंद्रमा पर धीरे से उतरने वाला चौथा देश बन जाता है।',
      ),
      StorySlide(
        '🤖',
        'फिर रोवर, प्रज्ञान, बाहर निकलकर चंद्रमा की मिट्टी की जाँच करता है।',
      ),
    ],
  ),
  Story(
    id: 'monsoon',
    emoji: '🌧️',
    titleEn: 'The monsoon arrives',
    titleHi: 'मानसून आ गया',
    lessonId: 'gk-geography-6',
    colour: 3,
    en: [
      StorySlide(
        '👩‍🌾',
        'It is early June. You are a farmer in Kerala, looking up at the sky.',
      ),
      StorySlide(
        '☀️',
        'For months it has been hot and dry. Your fields are waiting for water.',
      ),
      StorySlide(
        '🌬️',
        'Winds are blowing in from the sea, carrying moisture from the Indian Ocean.',
      ),
      StorySlide(
        '🌧️',
        'Dark clouds gather and the first heavy rain pours down. The monsoon has arrived!',
      ),
      StorySlide(
        '🗺️',
        'Over the next weeks it moves north, bringing rain to almost the whole country.',
      ),
      StorySlide(
        '🌾',
        'Most of India’s rain falls in these few months, so farmers everywhere wait for it.',
      ),
    ],
    hi: [
      StorySlide(
        '👩‍🌾',
        'जून की शुरुआत है। तुम केरल के एक किसान हो और आसमान की ओर देख रहे हो।',
      ),
      StorySlide(
        '☀️',
        'महीनों से गर्मी और सूखा है। तुम्हारे खेत पानी का इंतज़ार कर रहे हैं।',
      ),
      StorySlide(
        '🌬️',
        'समुद्र से हवाएँ आ रही हैं, जो हिंद महासागर की नमी अपने साथ ला रही हैं।',
      ),
      StorySlide(
        '🌧️',
        'काले बादल घिर आते हैं और पहली ज़ोरदार बारिश होती है। मानसून आ गया!',
      ),
      StorySlide(
        '🗺️',
        'अगले कुछ हफ़्तों में यह उत्तर की ओर बढ़ता है और लगभग पूरे देश में बारिश लाता है।',
      ),
      StorySlide(
        '🌾',
        'भारत की ज़्यादातर बारिश इन्हीं कुछ महीनों में होती है, इसलिए हर जगह के किसान इसका इंतज़ार करते हैं।',
      ),
    ],
  ),
  Story(
    id: 'neeraj_gold',
    emoji: '🥇',
    titleEn: 'Gold in Tokyo',
    titleHi: 'टोक्यो में सोना',
    lessonId: 'bkj-sports-7',
    colour: 4,
    en: [
      StorySlide(
        '🏟️',
        'It is 7 August 2021, at the Tokyo Olympics. You are in the stadium.',
      ),
      StorySlide(
        '🏃',
        'Neeraj Chopra, a young soldier from Haryana, runs up and throws his javelin.',
      ),
      StorySlide(
        '📏',
        'His second throw flies 87.58 metres. Nobody can beat it.',
      ),
      StorySlide(
        '🥇',
        'He wins the gold medal! India’s national anthem plays in the stadium.',
      ),
      StorySlide(
        '🇮🇳',
        'It is India’s first Olympic gold medal in athletics.',
      ),
      StorySlide(
        '🎯',
        'Now 7 August is celebrated in India as National Javelin Day.',
      ),
    ],
    hi: [
      StorySlide('🏟️', '7 अगस्त 2021 है, टोक्यो ओलंपिक। तुम स्टेडियम में हो।'),
      StorySlide(
        '🏃',
        'हरियाणा के एक युवा सैनिक, नीरज चोपड़ा, दौड़कर अपना भाला फेंकते हैं।',
      ),
      StorySlide(
        '📏',
        'उनका दूसरा थ्रो 87.58 मीटर दूर जाता है। कोई इसे पार नहीं कर पाता।',
      ),
      StorySlide(
        '🥇',
        'वे स्वर्ण पदक जीतते हैं! स्टेडियम में भारत का राष्ट्रगान बजता है।',
      ),
      StorySlide('🇮🇳', 'यह एथलेटिक्स में भारत का पहला ओलंपिक स्वर्ण पदक है।'),
      StorySlide(
        '🎯',
        'अब भारत में 7 अगस्त राष्ट्रीय भाला फेंक दिवस के रूप में मनाया जाता है।',
      ),
    ],
  ),
];
