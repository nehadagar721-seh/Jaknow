import '../l10n/language.dart';
import 'chat_stories_2.dart';

/// What kind of line a chat story has.
enum ChatKind {
  /// A small grey date in the middle ("Saturday, 9 May 1857").
  day,

  /// A message from the person in the story.
  them,

  /// You pick one of two replies; they answer that reply.
  choice,

  /// Boojho drops in with a "Real fact" card.
  fact,
}

/// One reply you can tap, and what the person says back to it.
class ChatOption {
  const ChatOption(this.ask, this.reply);

  final String ask;
  final String reply;
}

class ChatLine {
  const ChatLine.day(this.text) : kind = ChatKind.day, options = const [];
  const ChatLine.them(this.text) : kind = ChatKind.them, options = const [];
  const ChatLine.fact(this.text) : kind = ChatKind.fact, options = const [];
  const ChatLine.choice(this.options) : kind = ChatKind.choice, text = '';

  final ChatKind kind;
  final String text;
  final List<ChatOption> options;
}

/// 💬 A "You were there" chat story: someone from history texts you,
/// like on WhatsApp. The people are made up; what happens is real.
/// Written for JaKnow in our own words.
class ChatStory {
  const ChatStory({
    required this.id,
    required this.emoji,
    required this.avatar,
    required this.titleEn,
    required this.titleHi,
    required this.nameEn,
    required this.nameHi,
    required this.placeEn,
    required this.placeHi,
    required this.lessonId,
    required this.colour,
    required this.en,
    required this.hi,
  });

  final String id;

  /// Shown in the round story circle on Home.
  final String emoji;

  /// The person's picture in the chat.
  final String avatar;
  final String titleEn;
  final String titleHi;
  final String nameEn;
  final String nameHi;
  final String placeEn;
  final String placeHi;

  /// The lesson "Read the lesson →" opens at the end.
  final String lessonId;

  /// The chat's top-bar colour (see `chatColours`).
  final int colour;
  final List<ChatLine> en;
  final List<ChatLine> hi;

  String get title => Language.isHindi ? titleHi : titleEn;
  String get name => Language.isHindi ? nameHi : nameEn;
  String get place => Language.isHindi ? placeHi : placeEn;
  List<ChatLine> get lines => Language.isHindi ? hi : en;
}

/// The stories in batches. A batch shows up on Home by itself once every
/// story in the batches before it has been read. New batches go at the END.
const List<List<ChatStory>> chatStoryBatches = [
  chatStoriesBatch1,
  chatStoriesBatch2,
];

/// Every story, in every batch.
final List<ChatStory> chatStories = [
  for (final batch in chatStoryBatches) ...batch,
];

/// The stories the user can see now, given the ids they have [seen]:
/// the first batch, plus ONE more story (in order, from the next batches)
/// for every story read to the end (the user's choice: reading 3 stories
/// should bring 3 new ones, not wait for the whole batch). So about 10
/// unread stories are always on show until all of them are used up.
/// [newest] = the stories shown from the later batches (Home gives the
/// unread ones a "NEW" tag).
({List<ChatStory> stories, List<ChatStory> newest}) unlockedStories(
  Set<String> seen,
) {
  final firstBatch = chatStoryBatches.first;
  final read = chatStories.where((s) => seen.contains(s.id)).length;
  final count = firstBatch.length + read;
  final stories = chatStories.take(count).toList();
  return (stories: stories, newest: stories.skip(firstBatch.length).toList());
}

/// Batch 1: the first 10 stories.
const List<ChatStory> chatStoriesBatch1 = [
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'revolt_1857',
    emoji: '🔥',
    avatar: '🪖',
    titleEn: 'Meerut, May 1857',
    titleHi: 'मेरठ, मई 1857',
    nameEn: 'Ram Singh, sepoy',
    nameHi: 'राम सिंह, सिपाही',
    placeEn: 'Meerut · May 1857',
    placeHi: 'मेरठ · मई 1857',
    lessonId: 'gk-modern-3',
    colour: 0,
    en: [
      ChatLine.day('Saturday, 9 May 1857'),
      ChatLine.them('Bhai, did you hear? 😟'),
      ChatLine.them(
        'They say the cartridges for our new Enfield rifle are greased with cow and pig fat.',
      ),
      ChatLine.them('And we have to bite them open with our teeth!'),
      ChatLine.choice([
        ChatOption(
          'Is it really true?',
          'Nobody knows for sure. But everyone believes it, and everyone is angry.',
        ),
        ChatOption(
          'What did the soldiers do?',
          'Many of them refused to touch the cartridges.',
        ),
      ]),
      ChatLine.them(
        'Today 85 soldiers who said no were put in chains, in front of the whole army ⛓️',
      ),
      ChatLine.fact(
        'This really happened in Meerut on 9 May 1857. A few weeks earlier, a sepoy named Mangal Pandey had already attacked his officers at Barrackpore.',
      ),
      ChatLine.day('Sunday, 10 May 1857'),
      ChatLine.them('🔥🔥 It has started! The sepoys have risen up!'),
      ChatLine.choice([
        ChatOption(
          'What about the 85 in chains?',
          'Freed! We broke open the jail.',
        ),
        ChatOption(
          'Where are you going now?',
          'To Delhi, tonight! It is about 70 km away.',
        ),
      ]),
      ChatLine.them(
        'We will ask the old Mughal emperor, Bahadur Shah Zafar, to lead us 👑',
      ),
      ChatLine.fact(
        'The sepoys reached Delhi on 11 May. Soon the revolt spread to Kanpur (Nana Saheb), Lucknow (Begum Hazrat Mahal), Jhansi (Rani Lakshmibai) and Bihar (Kunwar Singh).',
      ),
      ChatLine.them('Bhai, pray for us. This is for our land 🙏'),
      ChatLine.fact(
        'The British won in the end, but in 1858 the East India Company lost its power and the British Crown ruled India directly. Many call 1857 India’s First War of Independence.',
      ),
    ],
    hi: [
      ChatLine.day('शनिवार, 9 मई 1857'),
      ChatLine.them('भाई, सुना तुमने? 😟'),
      ChatLine.them(
        'कहते हैं हमारी नई एनफ़ील्ड राइफ़ल के कारतूसों पर गाय और सुअर की चर्बी लगी है।',
      ),
      ChatLine.them('और उन्हें दाँतों से काटकर खोलना पड़ता है!'),
      ChatLine.choice([
        ChatOption(
          'क्या यह सच है?',
          'पक्का कोई नहीं जानता। पर सब इसे मानते हैं, और सब नाराज़ हैं।',
        ),
        ChatOption(
          'सिपाहियों ने क्या किया?',
          'बहुतों ने कारतूस छूने से मना कर दिया।',
        ),
      ]),
      ChatLine.them(
        'आज मना करने वाले 85 सिपाहियों को पूरी सेना के सामने ज़ंजीरों में बाँधा गया ⛓️',
      ),
      ChatLine.fact(
        'यह सच में 9 मई 1857 को मेरठ में हुआ था। कुछ हफ़्ते पहले बैरकपुर में मंगल पांडे नाम के सिपाही ने अपने अफ़सरों पर हमला कर दिया था।',
      ),
      ChatLine.day('रविवार, 10 मई 1857'),
      ChatLine.them('🔥🔥 शुरू हो गया! सिपाहियों ने विद्रोह कर दिया!'),
      ChatLine.choice([
        ChatOption(
          'ज़ंजीरों वाले 85 का क्या हुआ?',
          'छुड़ा लिया! हमने जेल तोड़ दी।',
        ),
        ChatOption(
          'अब तुम कहाँ जा रहे हो?',
          'आज रात दिल्ली! लगभग 70 किलोमीटर दूर है।',
        ),
      ]),
      ChatLine.them(
        'हम बूढ़े मुग़ल बादशाह बहादुर शाह ज़फ़र से हमारा नेतृत्व करने को कहेंगे 👑',
      ),
      ChatLine.fact(
        'सिपाही 11 मई को दिल्ली पहुँचे। जल्द ही विद्रोह कानपुर (नाना साहब), लखनऊ (बेगम हज़रत महल), झाँसी (रानी लक्ष्मीबाई) और बिहार (कुँवर सिंह) तक फैल गया।',
      ),
      ChatLine.them('भाई, हमारे लिए दुआ करना। यह हमारी धरती के लिए है 🙏'),
      ChatLine.fact(
        'अंत में अंग्रेज़ जीते, पर 1858 में ईस्ट इंडिया कंपनी की ताक़त ख़त्म हुई और ब्रिटिश ताज ने सीधे भारत पर राज किया। कई लोग 1857 को भारत का पहला स्वतंत्रता संग्राम कहते हैं।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'mohenjo_daro',
    emoji: '🏺',
    avatar: '📿',
    titleEn: 'A day in Mohenjo-daro',
    titleHi: 'मोहनजोदड़ो में एक दिन',
    nameEn: 'Sindhu, bead maker',
    nameHi: 'सिंधु, मनके बनाने वाली',
    placeEn: 'Mohenjo-daro · about 2500 BCE',
    placeHi: 'मोहनजोदड़ो · लगभग 2500 ईसा पूर्व',
    lessonId: 'ancient-india-2',
    colour: 1,
    en: [
      ChatLine.day('About 4,500 years ago'),
      ChatLine.them('Hello, traveller! Welcome to our city 😊'),
      ChatLine.them(
        'I make beads from shiny red carnelian stone. Come to my shop on the main street!',
      ),
      ChatLine.choice([
        ChatOption(
          'How will I find the main street?',
          'Easy! Our streets are straight and cross each other neatly, like lines on a board.',
        ),
        ChatOption(
          'What are the houses made of?',
          'Baked bricks! And all bricks are made to the same size and shape.',
        ),
      ]),
      ChatLine.them(
        'And see the covered drains along the street? Dirty water from every house flows into them 💧',
      ),
      ChatLine.fact(
        'Very few cities in the world had such a drainage system then. The planned streets and same-size bricks are famous signs of the Harappan cities.',
      ),
      ChatLine.them('Today there is a festival at the Great Bath 🛁'),
      ChatLine.choice([
        ChatOption(
          'What is the Great Bath?',
          'A big brick pool. A layer of natural tar keeps the water from leaking out.',
        ),
        ChatOption(
          'Can I come too?',
          'Of course! People go there to bathe on special days.',
        ),
      ]),
      ChatLine.them(
        'Before that, I must stamp my bead packets with my seal. It has a unicorn-like animal on it 🐂',
      ),
      ChatLine.fact(
        'Thousands of these small square seals have been found. They carry animals and a script that nobody has been able to read, even today!',
      ),
      ChatLine.them(
        'My beads even go by boat to faraway lands in the west, across the sea ⛵',
      ),
      ChatLine.fact(
        'This was the Harappan or Indus Valley Civilisation. Harappan goods have been found in Mesopotamia (today’s Iraq). Mohenjo-daro is now in Sindh, Pakistan.',
      ),
    ],
    hi: [
      ChatLine.day('लगभग 4,500 साल पहले'),
      ChatLine.them('नमस्ते, यात्री! हमारे शहर में स्वागत है 😊'),
      ChatLine.them(
        'मैं चमकीले लाल कार्नेलियन पत्थर से मनके बनाती हूँ। मुख्य सड़क पर मेरी दुकान पर आओ!',
      ),
      ChatLine.choice([
        ChatOption(
          'मुख्य सड़क कैसे मिलेगी?',
          'आसान है! हमारी सड़कें सीधी हैं और एक-दूसरे को ठीक से काटती हैं, जैसे किसी तख़्ते पर लकीरें।',
        ),
        ChatOption(
          'घर किससे बने हैं?',
          'पकी हुई ईंटों से! और सारी ईंटें एक ही नाप और आकार की बनती हैं।',
        ),
      ]),
      ChatLine.them(
        'और सड़क के किनारे ढकी नालियाँ देखीं? हर घर का गंदा पानी उनमें बहता है 💧',
      ),
      ChatLine.fact(
        'उस समय दुनिया के बहुत कम शहरों में ऐसी नाली व्यवस्था थी। योजना से बनी सड़कें और एक नाप की ईंटें हड़प्पा शहरों की प्रसिद्ध पहचान हैं।',
      ),
      ChatLine.them('आज महान स्नानागार में उत्सव है 🛁'),
      ChatLine.choice([
        ChatOption(
          'महान स्नानागार क्या है?',
          'ईंटों का एक बड़ा कुंड। प्राकृतिक तारकोल की परत पानी को रिसने नहीं देती।',
        ),
        ChatOption(
          'क्या मैं भी आ सकता हूँ?',
          'बिल्कुल! ख़ास दिनों पर लोग वहाँ नहाने जाते हैं।',
        ),
      ]),
      ChatLine.them(
        'उससे पहले मुझे अपने मनकों की पोटलियों पर अपनी मुहर लगानी है। उस पर एक-सींग वाले जानवर जैसा चित्र है 🐂',
      ),
      ChatLine.fact(
        'ऐसी हज़ारों छोटी चौकोर मुहरें मिली हैं। उन पर जानवर और एक लिपि है जिसे आज तक कोई नहीं पढ़ पाया!',
      ),
      ChatLine.them(
        'मेरे मनके तो नाव से समुद्र पार पश्चिम के दूर देशों तक जाते हैं ⛵',
      ),
      ChatLine.fact(
        'यह हड़प्पा या सिंधु घाटी सभ्यता थी। हड़प्पा का सामान मेसोपोटामिया (आज का इराक़) में मिला है। मोहनजोदड़ो अब पाकिस्तान के सिंध में है।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'kalinga',
    emoji: '🦁',
    avatar: '📜',
    titleEn: 'After the battle of Kalinga',
    titleHi: 'कलिंग युद्ध के बाद',
    nameEn: 'Devadatta, Ashoka’s scribe',
    nameHi: 'देवदत्त, अशोक के लेखक',
    placeEn: 'Kalinga · about 261 BCE',
    placeHi: 'कलिंग · लगभग 261 ईसा पूर्व',
    lessonId: 'ancient-india-5',
    colour: 2,
    en: [
      ChatLine.day('About 261 BCE'),
      ChatLine.them('Friend, the war in Kalinga is over. We have won ⚔️'),
      ChatLine.them('But I have never seen the emperor like this.'),
      ChatLine.choice([
        ChatOption(
          'Isn’t Ashoka happy?',
          'No. He walked across the battlefield and saw the dead and the wounded. He is full of sorrow 😢',
        ),
        ChatOption(
          'Where is Kalinga?',
          'On the eastern coast, by the sea. Today people call it Odisha.',
        ),
      ]),
      ChatLine.them(
        'He says so many people were killed, hurt or taken away from their homes. All for land.',
      ),
      ChatLine.fact(
        'Ashoka himself later wrote that about 1,00,000 people were killed and 1,50,000 were taken away in this war.',
      ),
      ChatLine.them('Today he called me and said: “Write this down.” ✍️'),
      ChatLine.choice([
        ChatOption(
          'What did he say?',
          '“No more wars to win land. I will follow dhamma: kindness, truth and respect for all.”',
        ),
        ChatOption(
          'What will you write on?',
          'On rocks and tall stone pillars, all across the empire! 🪨',
        ),
      ]),
      ChatLine.them(
        'His messages will be carved so that people everywhere can read them or hear them read aloud.',
      ),
      ChatLine.fact(
        'These are Ashoka’s edicts. Most are in Prakrit, written in the Brahmi script. In them he calls himself “Devanampiya Piyadasi”: beloved of the gods.',
      ),
      ChatLine.them(
        'He is also sending monks to faraway lands to spread the Buddha’s message ☸️',
      ),
      ChatLine.fact(
        'The four lions on Ashoka’s pillar at Sarnath are now India’s national emblem, and the wheel (chakra) is on our national flag 🇮🇳',
      ),
    ],
    hi: [
      ChatLine.day('लगभग 261 ईसा पूर्व'),
      ChatLine.them('मित्र, कलिंग का युद्ध ख़त्म हो गया। हम जीत गए ⚔️'),
      ChatLine.them('पर मैंने सम्राट को कभी ऐसा नहीं देखा।'),
      ChatLine.choice([
        ChatOption(
          'क्या अशोक ख़ुश नहीं हैं?',
          'नहीं। वे युद्ध के मैदान से गुज़रे और मृतकों व घायलों को देखा। वे दुख से भरे हैं 😢',
        ),
        ChatOption(
          'कलिंग कहाँ है?',
          'पूर्वी तट पर, समुद्र के पास। आज लोग इसे ओडिशा कहते हैं।',
        ),
      ]),
      ChatLine.them(
        'वे कहते हैं कि इतने सारे लोग मारे गए, घायल हुए या अपने घरों से ले जाए गए। सब ज़मीन के लिए।',
      ),
      ChatLine.fact(
        'अशोक ने ख़ुद बाद में लिखा कि इस युद्ध में लगभग 1,00,000 लोग मारे गए और 1,50,000 लोग ले जाए गए।',
      ),
      ChatLine.them('आज उन्होंने मुझे बुलाया और कहा: “इसे लिखो।” ✍️'),
      ChatLine.choice([
        ChatOption(
          'उन्होंने क्या कहा?',
          '“ज़मीन जीतने के लिए अब कोई युद्ध नहीं। मैं धम्म अपनाऊँगा: दया, सच और सबका सम्मान।”',
        ),
        ChatOption(
          'तुम किस पर लिखोगे?',
          'चट्टानों और ऊँचे पत्थर के स्तंभों पर, पूरे साम्राज्य में! 🪨',
        ),
      ]),
      ChatLine.them(
        'उनके संदेश खुदवाए जाएँगे, ताकि हर जगह लोग उन्हें पढ़ सकें या पढ़कर सुनाए जाने पर सुन सकें।',
      ),
      ChatLine.fact(
        'ये अशोक के अभिलेख हैं। ज़्यादातर प्राकृत भाषा में, ब्राह्मी लिपि में लिखे हैं। उनमें वे ख़ुद को “देवानांपिय पियदसि” कहते हैं: देवताओं के प्रिय।',
      ),
      ChatLine.them(
        'वे बुद्ध का संदेश फैलाने के लिए दूर देशों में भिक्षु भी भेज रहे हैं ☸️',
      ),
      ChatLine.fact(
        'सारनाथ में अशोक के स्तंभ के चार शेर आज भारत का राष्ट्रीय प्रतीक हैं, और चक्र हमारे राष्ट्रीय ध्वज पर है 🇮🇳',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'vijayanagara',
    emoji: '💎',
    avatar: '🐎',
    titleEn: 'The market of Vijayanagara',
    titleHi: 'विजयनगर का बाज़ार',
    nameEn: 'Ravi, horse trader',
    nameHi: 'रवि, घोड़ों का व्यापारी',
    placeEn: 'Vijayanagara · about 1520',
    placeHi: 'विजयनगर · लगभग 1520',
    lessonId: 'gk-medieval-4',
    colour: 3,
    en: [
      ChatLine.day('About 1520'),
      ChatLine.them(
        'Namaskara! You have reached the capital of the Vijayanagara empire 🏰',
      ),
      ChatLine.them(
        'I sell horses. The king’s army always needs more of them!',
      ),
      ChatLine.choice([
        ChatOption(
          'Where do the horses come from?',
          'Across the sea! Arab and Portuguese traders bring them by ship to the western ports 🚢',
        ),
        ChatOption(
          'Who is the king?',
          'Krishnadevaraya, the greatest of our kings. He even writes poetry in Telugu!',
        ),
      ]),
      ChatLine.them('Come, walk with me through the bazaar 🛍️'),
      ChatLine.them(
        'Spices, cotton cloth… and look! Heaps of pearls and precious stones, sold right in the street 💎',
      ),
      ChatLine.fact(
        'Foreign travellers wrote with wonder about the city’s markets. A Portuguese visitor, Domingo Paes, said the city looked as large as Rome.',
      ),
      ChatLine.choice([
        ChatOption(
          'What is that big temple?',
          'The Virupaksha temple, beside the Tungabhadra river 🛕',
        ),
        ChatOption(
          'When was this city founded?',
          'About two hundred years ago, by two brothers, Harihara and Bukka.',
        ),
      ]),
      ChatLine.fact(
        'The empire was founded in 1336. Krishnadevaraya ruled from 1509 to 1529 and wrote the Telugu poem Amuktamalyada.',
      ),
      ChatLine.them('May our city shine for a thousand years! 🌟'),
      ChatLine.fact(
        'Sadly, the city was defeated and ruined after the Battle of Talikota in 1565. Its ruins at Hampi, in Karnataka, are now a UNESCO World Heritage Site.',
      ),
    ],
    hi: [
      ChatLine.day('लगभग 1520'),
      ChatLine.them('नमस्कार! तुम विजयनगर साम्राज्य की राजधानी पहुँच गए हो 🏰'),
      ChatLine.them(
        'मैं घोड़े बेचता हूँ। राजा की सेना को हमेशा और घोड़े चाहिए!',
      ),
      ChatLine.choice([
        ChatOption(
          'घोड़े कहाँ से आते हैं?',
          'समुद्र पार से! अरब और पुर्तगाली व्यापारी उन्हें जहाज़ों से पश्चिमी बंदरगाहों पर लाते हैं 🚢',
        ),
        ChatOption(
          'राजा कौन हैं?',
          'कृष्णदेवराय, हमारे सबसे महान राजा। वे तेलुगु में कविता भी लिखते हैं!',
        ),
      ]),
      ChatLine.them('आओ, मेरे साथ बाज़ार में घूमो 🛍️'),
      ChatLine.them(
        'मसाले, सूती कपड़ा… और देखो! मोतियों और क़ीमती पत्थरों के ढेर, सीधे गली में बिकते हैं 💎',
      ),
      ChatLine.fact(
        'विदेशी यात्रियों ने शहर के बाज़ारों के बारे में हैरानी से लिखा। पुर्तगाली यात्री डोमिंगो पेस ने कहा कि शहर रोम जितना बड़ा दिखता था।',
      ),
      ChatLine.choice([
        ChatOption(
          'वह बड़ा मंदिर कौन-सा है?',
          'विरुपाक्ष मंदिर, तुंगभद्रा नदी के किनारे 🛕',
        ),
        ChatOption(
          'यह शहर कब बसा?',
          'लगभग दो सौ साल पहले, दो भाइयों, हरिहर और बुक्का ने बसाया।',
        ),
      ]),
      ChatLine.fact(
        'साम्राज्य की स्थापना 1336 में हुई। कृष्णदेवराय ने 1509 से 1529 तक राज किया और तेलुगु काव्य आमुक्तमाल्यदा लिखा।',
      ),
      ChatLine.them('हमारा शहर हज़ार साल तक चमकता रहे! 🌟'),
      ChatLine.fact(
        'दुख की बात है कि 1565 में तालीकोटा के युद्ध के बाद शहर हार गया और उजड़ गया। कर्नाटक के हम्पी में इसके खंडहर आज यूनेस्को विश्व धरोहर स्थल हैं।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'salt_march',
    emoji: '🧂',
    avatar: '🚶',
    titleEn: 'Walking to Dandi',
    titleHi: 'दांडी की ओर',
    nameEn: 'Hari, a young marcher',
    nameHi: 'हरि, एक युवा यात्री',
    placeEn: 'Gujarat · March 1930',
    placeHi: 'गुजरात · मार्च 1930',
    lessonId: 'gk-modern-8',
    colour: 4,
    en: [
      ChatLine.day('Wednesday, 12 March 1930'),
      ChatLine.them(
        'We are leaving Sabarmati Ashram this morning with Gandhiji! 🚶🚶🚶',
      ),
      ChatLine.them('There are 78 of us walking with him.'),
      ChatLine.choice([
        ChatOption(
          'Where are you going?',
          'To Dandi, a village by the sea. It is about 385 km away!',
        ),
        ChatOption(
          'Why are you walking?',
          'Because of salt! The British say Indians cannot make their own salt, and we must pay a tax on it.',
        ),
      ]),
      ChatLine.them(
        'Salt is needed by everyone, rich or poor. So everyone understands why this law is unfair 🧂',
      ),
      ChatLine.fact(
        'This was Gandhiji’s clever idea: a protest about something every Indian uses every day.',
      ),
      ChatLine.day('A few weeks later'),
      ChatLine.them('My feet hurt, but my heart is happy 😄'),
      ChatLine.choice([
        ChatOption(
          'Are people joining you?',
          'In every village, crowds come out to cheer. Many join the march!',
        ),
        ChatOption(
          'How long have you walked?',
          '24 days! Newspapers all over the world are writing about us 📰',
        ),
      ]),
      ChatLine.day('Sunday, 6 April 1930'),
      ChatLine.them(
        'We are at Dandi. Gandhiji just picked up a handful of salt from the shore 🌊',
      ),
      ChatLine.them('The law is broken! ✊'),
      ChatLine.fact(
        'This began the Civil Disobedience Movement. Soon thousands of people across India made salt, and many were arrested, Gandhiji too, in May 1930.',
      ),
    ],
    hi: [
      ChatLine.day('बुधवार, 12 मार्च 1930'),
      ChatLine.them(
        'आज सुबह हम गांधी जी के साथ साबरमती आश्रम से निकल रहे हैं! 🚶🚶🚶',
      ),
      ChatLine.them('उनके साथ हम 78 लोग चल रहे हैं।'),
      ChatLine.choice([
        ChatOption(
          'तुम कहाँ जा रहे हो?',
          'दांडी, समुद्र किनारे का एक गाँव। लगभग 385 किलोमीटर दूर है!',
        ),
        ChatOption(
          'तुम पैदल क्यों चल रहे हो?',
          'नमक के लिए! अंग्रेज़ कहते हैं कि भारतीय अपना नमक ख़ुद नहीं बना सकते, और हमें उस पर कर देना होगा।',
        ),
      ]),
      ChatLine.them(
        'नमक हर किसी को चाहिए, अमीर हो या ग़रीब। इसलिए हर कोई समझता है कि यह क़ानून ग़लत है 🧂',
      ),
      ChatLine.fact(
        'यह गांधी जी का होशियार विचार था: ऐसी चीज़ पर विरोध जो हर भारतीय रोज़ इस्तेमाल करता है।',
      ),
      ChatLine.day('कुछ हफ़्ते बाद'),
      ChatLine.them('मेरे पैर दुख रहे हैं, पर दिल ख़ुश है 😄'),
      ChatLine.choice([
        ChatOption(
          'क्या लोग तुम्हारे साथ जुड़ रहे हैं?',
          'हर गाँव में भीड़ हौसला बढ़ाने आती है। बहुत लोग यात्रा में जुड़ जाते हैं!',
        ),
        ChatOption(
          'कितने दिन से चल रहे हो?',
          '24 दिन! पूरी दुनिया के अख़बार हमारे बारे में लिख रहे हैं 📰',
        ),
      ]),
      ChatLine.day('रविवार, 6 अप्रैल 1930'),
      ChatLine.them(
        'हम दांडी पहुँच गए। गांधी जी ने अभी तट से मुट्ठी भर नमक उठाया 🌊',
      ),
      ChatLine.them('क़ानून टूट गया! ✊'),
      ChatLine.fact(
        'इससे सविनय अवज्ञा आंदोलन शुरू हुआ। जल्द ही पूरे भारत में हज़ारों लोगों ने नमक बनाया, और बहुत लोग गिरफ़्तार हुए, मई 1930 में गांधी जी भी।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'constitution',
    emoji: '📜',
    avatar: '📝',
    titleEn: 'Writing the Constitution',
    titleHi: 'संविधान का लेखन',
    nameEn: 'Meera, reporter',
    nameHi: 'मीरा, पत्रकार',
    placeEn: 'New Delhi · 1946–1950',
    placeHi: 'नई दिल्ली · 1946–1950',
    lessonId: 'gk-polity-1',
    colour: 0,
    en: [
      ChatLine.day('Monday, 9 December 1946'),
      ChatLine.them(
        'I’m in the press gallery! The Constituent Assembly is meeting for the very first time 🏛️',
      ),
      ChatLine.choice([
        ChatOption(
          'What is the Constituent Assembly?',
          'A group of leaders chosen to write the rules for a free India: our Constitution!',
        ),
        ChatOption(
          'Who is there?',
          'Leaders from all over India. There are even 15 women members!',
        ),
      ]),
      ChatLine.fact(
        'Dr Rajendra Prasad became the Assembly’s President. Later he became India’s first President.',
      ),
      ChatLine.day('1947'),
      ChatLine.them(
        'Big news: Dr B. R. Ambedkar will lead the Drafting Committee, which writes the first draft ✍️',
      ),
      ChatLine.them(
        'The members argue about every single line. It’s long work, but so important!',
      ),
      ChatLine.day('Saturday, 26 November 1949'),
      ChatLine.them('It’s done! The Assembly has adopted the Constitution 🎉'),
      ChatLine.choice([
        ChatOption(
          'How long did it take?',
          'Almost three years: 2 years, 11 months and 18 days!',
        ),
        ChatOption(
          'What happens now?',
          'It will come into force on 26 January 1950.',
        ),
      ]),
      ChatLine.fact(
        '26 November is now celebrated as Constitution Day (Samvidhan Diwas). The final copy was written by hand, and members signed it on 24 January 1950.',
      ),
      ChatLine.day('Thursday, 26 January 1950'),
      ChatLine.them('From today, India is a Republic! 🇮🇳'),
      ChatLine.fact(
        'That is why we celebrate Republic Day on 26 January. India’s Constitution is the longest written constitution of any country.',
      ),
    ],
    hi: [
      ChatLine.day('सोमवार, 9 दिसंबर 1946'),
      ChatLine.them(
        'मैं प्रेस गैलरी में हूँ! संविधान सभा पहली बार बैठ रही है 🏛️',
      ),
      ChatLine.choice([
        ChatOption(
          'संविधान सभा क्या है?',
          'नेताओं का एक समूह जिसे आज़ाद भारत के नियम लिखने के लिए चुना गया है: हमारा संविधान!',
        ),
        ChatOption(
          'वहाँ कौन-कौन है?',
          'पूरे भारत के नेता। 15 महिला सदस्य भी हैं!',
        ),
      ]),
      ChatLine.fact(
        'डॉ. राजेंद्र प्रसाद सभा के अध्यक्ष बने। बाद में वे भारत के पहले राष्ट्रपति बने।',
      ),
      ChatLine.day('1947'),
      ChatLine.them(
        'बड़ी ख़बर: डॉ. बी. आर. आंबेडकर प्रारूप समिति का नेतृत्व करेंगे, जो पहला मसौदा लिखती है ✍️',
      ),
      ChatLine.them(
        'सदस्य हर एक पंक्ति पर बहस करते हैं। लंबा काम है, पर बहुत ज़रूरी!',
      ),
      ChatLine.day('शनिवार, 26 नवंबर 1949'),
      ChatLine.them('हो गया! सभा ने संविधान अपना लिया 🎉'),
      ChatLine.choice([
        ChatOption(
          'कितना समय लगा?',
          'लगभग तीन साल: 2 साल, 11 महीने और 18 दिन!',
        ),
        ChatOption('अब क्या होगा?', 'यह 26 जनवरी 1950 को लागू होगा।'),
      ]),
      ChatLine.fact(
        '26 नवंबर अब संविधान दिवस के रूप में मनाया जाता है। अंतिम प्रति हाथ से लिखी गई थी, और सदस्यों ने 24 जनवरी 1950 को उस पर हस्ताक्षर किए।',
      ),
      ChatLine.day('गुरुवार, 26 जनवरी 1950'),
      ChatLine.them('आज से भारत एक गणतंत्र है! 🇮🇳'),
      ChatLine.fact(
        'इसीलिए हम 26 जनवरी को गणतंत्र दिवस मनाते हैं। भारत का संविधान किसी भी देश का सबसे लंबा लिखित संविधान है।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'midnight_1947',
    emoji: '🇮🇳',
    avatar: '📻',
    titleEn: 'The midnight of freedom',
    titleHi: 'आज़ादी की आधी रात',
    nameEn: 'Arjun, in Delhi',
    nameHi: 'अर्जुन, दिल्ली से',
    placeEn: 'Delhi · August 1947',
    placeHi: 'दिल्ली · अगस्त 1947',
    lessonId: 'gk-modern-10',
    colour: 1,
    en: [
      ChatLine.day('Thursday, 14 August 1947 · 11:50 pm'),
      ChatLine.them(
        'Are you awake?? The whole family is sitting around the radio 📻',
      ),
      ChatLine.choice([
        ChatOption(
          'What’s on the radio?',
          'Pandit Nehru is speaking in the Constituent Assembly!',
        ),
        ChatOption(
          'Why is everyone awake?',
          'Because at midnight, India becomes free! 🇮🇳',
        ),
      ]),
      ChatLine.them(
        'He just said: “At the stroke of the midnight hour, when the world sleeps, India will awake to life and freedom.” 😭',
      ),
      ChatLine.fact(
        'This famous speech is called “Tryst with Destiny”. India became free after nearly two hundred years of British rule.',
      ),
      ChatLine.day('Friday, 15 August 1947'),
      ChatLine.them(
        'Good morning, free India!! 🎉 The streets are full of flags, songs and sweets!',
      ),
      ChatLine.choice([
        ChatOption(
          'Who is the Prime Minister?',
          'Jawaharlal Nehru, our first Prime Minister!',
        ),
        ChatOption(
          'Is everyone celebrating?',
          'Not everyone… there is sadness too 💔',
        ),
      ]),
      ChatLine.them(
        'The country has been divided. A new country, Pakistan, has been made.',
      ),
      ChatLine.them(
        'Trains are full of families leaving their homes, crossing the new border.',
      ),
      ChatLine.fact(
        'In the Partition, millions of people had to move and many lost their lives. Freedom came with great pain. Gandhiji was in Kolkata that day, working for peace.',
      ),
      ChatLine.fact(
        'Since 1947, the Prime Minister raises the national flag at the Red Fort every Independence Day.',
      ),
    ],
    hi: [
      ChatLine.day('गुरुवार, 14 अगस्त 1947 · रात 11:50'),
      ChatLine.them('जाग रहे हो?? पूरा परिवार रेडियो के पास बैठा है 📻'),
      ChatLine.choice([
        ChatOption(
          'रेडियो पर क्या आ रहा है?',
          'पंडित नेहरू संविधान सभा में बोल रहे हैं!',
        ),
        ChatOption(
          'सब जाग क्यों रहे हैं?',
          'क्योंकि आधी रात को भारत आज़ाद हो जाएगा! 🇮🇳',
        ),
      ]),
      ChatLine.them(
        'उन्होंने अभी कहा: “आधी रात के समय, जब दुनिया सो रही होगी, भारत जीवन और आज़ादी के लिए जाग उठेगा।” 😭',
      ),
      ChatLine.fact(
        'इस प्रसिद्ध भाषण को “नियति से साक्षात्कार” (Tryst with Destiny) कहते हैं। लगभग दो सौ साल के अंग्रेज़ी राज के बाद भारत आज़ाद हुआ।',
      ),
      ChatLine.day('शुक्रवार, 15 अगस्त 1947'),
      ChatLine.them(
        'सुप्रभात, आज़ाद भारत!! 🎉 सड़कें झंडों, गीतों और मिठाइयों से भरी हैं!',
      ),
      ChatLine.choice([
        ChatOption(
          'प्रधानमंत्री कौन हैं?',
          'जवाहरलाल नेहरू, हमारे पहले प्रधानमंत्री!',
        ),
        ChatOption('क्या सब जश्न मना रहे हैं?', 'सब नहीं… दुख भी है 💔'),
      ]),
      ChatLine.them('देश का बँटवारा हो गया है। एक नया देश, पाकिस्तान, बना है।'),
      ChatLine.them(
        'रेलगाड़ियाँ अपने घर छोड़कर नई सीमा पार करते परिवारों से भरी हैं।',
      ),
      ChatLine.fact(
        'विभाजन में लाखों लोगों को घर छोड़ना पड़ा और बहुतों की जान गई। आज़ादी बहुत दर्द के साथ आई। उस दिन गांधी जी कोलकाता में शांति के लिए काम कर रहे थे।',
      ),
      ChatLine.fact(
        '1947 से हर स्वतंत्रता दिवस पर प्रधानमंत्री लाल क़िले पर राष्ट्रीय ध्वज फहराते हैं।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'chandrayaan3',
    emoji: '🌙',
    avatar: '👩‍🔬',
    titleEn: 'Landing on the Moon',
    titleHi: 'चंद्रमा पर उतरना',
    nameEn: 'Priya, space fan',
    nameHi: 'प्रिया, अंतरिक्ष की दीवानी',
    placeEn: 'Bengaluru · August 2023',
    placeHi: 'बेंगलुरु · अगस्त 2023',
    lessonId: 'bkj-science-5',
    colour: 2,
    en: [
      ChatLine.day('Wednesday, 23 August 2023 · 5:45 pm'),
      ChatLine.them(
        'Quick, switch on the TV!! Chandrayaan-3 is about to land on the Moon 🌙',
      ),
      ChatLine.choice([
        ChatOption(
          'When did it leave Earth?',
          'On 14 July, on ISRO’s LVM3 rocket from Sriharikota 🚀',
        ),
        ChatOption(
          'What is landing?',
          'The lander, Vikram. A little rover, Pragyan, is inside it!',
        ),
      ]),
      ChatLine.them(
        'Vikram is coming down all by itself. Nobody can steer it from Earth now 😬',
      ),
      ChatLine.fact(
        'Radio signals take more than a second to travel between the Earth and the Moon, so the lander had to slow down and choose a safe spot on its own.',
      ),
      ChatLine.day('6:04 pm'),
      ChatLine.them(
        'IT LANDED!!! 🎉🎉🎉 The scientists are hugging and clapping!',
      ),
      ChatLine.choice([
        ChatOption(
          'Where did it land?',
          'Near the Moon’s south pole! Nobody had landed there before.',
        ),
        ChatOption(
          'Is this a record?',
          'Yes! India is only the fourth country to land softly on the Moon 🥇',
        ),
      ]),
      ChatLine.fact(
        'Before India, only the Soviet Union, the USA and China had made a soft landing on the Moon.',
      ),
      ChatLine.them(
        'Now Pragyan has rolled out and is studying the Moon’s soil 🤖',
      ),
      ChatLine.fact(
        'Pragyan found sulphur in the soil near the south pole. India now celebrates 23 August as National Space Day.',
      ),
    ],
    hi: [
      ChatLine.day('बुधवार, 23 अगस्त 2023 · शाम 5:45'),
      ChatLine.them(
        'जल्दी, टीवी चालू करो!! चंद्रयान-3 चंद्रमा पर उतरने वाला है 🌙',
      ),
      ChatLine.choice([
        ChatOption(
          'यह धरती से कब निकला?',
          '14 जुलाई को, श्रीहरिकोटा से इसरो के LVM3 रॉकेट पर 🚀',
        ),
        ChatOption(
          'क्या उतर रहा है?',
          'लैंडर, विक्रम। उसके अंदर एक छोटा रोवर, प्रज्ञान, है!',
        ),
      ]),
      ChatLine.them(
        'विक्रम ख़ुद ही नीचे उतर रहा है। अब धरती से कोई उसे नहीं चला सकता 😬',
      ),
      ChatLine.fact(
        'रेडियो संकेतों को धरती और चंद्रमा के बीच जाने में एक सेकंड से ज़्यादा लगता है, इसलिए लैंडर को ख़ुद रफ़्तार कम करके सुरक्षित जगह चुननी थी।',
      ),
      ChatLine.day('शाम 6:04'),
      ChatLine.them(
        'उतर गया!!! 🎉🎉🎉 वैज्ञानिक गले मिल रहे हैं और तालियाँ बजा रहे हैं!',
      ),
      ChatLine.choice([
        ChatOption(
          'कहाँ उतरा?',
          'चंद्रमा के दक्षिणी ध्रुव के पास! वहाँ पहले कोई नहीं उतरा था।',
        ),
        ChatOption(
          'क्या यह रिकॉर्ड है?',
          'हाँ! भारत चंद्रमा पर धीरे से उतरने वाला सिर्फ़ चौथा देश है 🥇',
        ),
      ]),
      ChatLine.fact(
        'भारत से पहले सिर्फ़ सोवियत संघ, अमेरिका और चीन ने चंद्रमा पर सॉफ़्ट लैंडिंग की थी।',
      ),
      ChatLine.them(
        'अब प्रज्ञान बाहर निकलकर चंद्रमा की मिट्टी की जाँच कर रहा है 🤖',
      ),
      ChatLine.fact(
        'प्रज्ञान को दक्षिणी ध्रुव के पास की मिट्टी में सल्फ़र मिला। भारत अब 23 अगस्त को राष्ट्रीय अंतरिक्ष दिवस मनाता है।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'monsoon',
    emoji: '🌧️',
    avatar: '👨‍🌾',
    titleEn: 'The monsoon arrives',
    titleHi: 'मानसून आ गया',
    nameEn: 'Suresh, farmer',
    nameHi: 'सुरेश, किसान',
    placeEn: 'Kerala · early June',
    placeHi: 'केरल · जून की शुरुआत',
    lessonId: 'gk-geography-6',
    colour: 3,
    en: [
      ChatLine.day('Late May'),
      ChatLine.them('So hot today ☀️ My fields are dry and cracked.'),
      ChatLine.them('Every farmer here is looking at the sky, waiting.'),
      ChatLine.choice([
        ChatOption(
          'Waiting for what?',
          'For the monsoon! The big rains that come every summer.',
        ),
        ChatOption(
          'Why not use well water?',
          'Wells and rivers also need rain to fill up. Everything depends on the monsoon.',
        ),
      ]),
      ChatLine.them(
        'The winds have changed. They’re blowing in from the sea now 🌬️',
      ),
      ChatLine.fact(
        'In summer the land heats up faster than the sea. Moist winds from the Indian Ocean blow towards the land: this is the south-west monsoon.',
      ),
      ChatLine.day('Early June'),
      ChatLine.them(
        '🌧️🌧️ IT’S RAINING!! The monsoon is here! My children are dancing in the rain!',
      ),
      ChatLine.choice([
        ChatOption(
          'Why does it reach Kerala first?',
          'Kerala is at the southern tip, so the winds from the sea reach us first.',
        ),
        ChatOption(
          'What will you plant?',
          'Rice! It needs lots of water. This is the kharif season 🌾',
        ),
      ]),
      ChatLine.fact(
        'The monsoon usually reaches Kerala around 1 June. Then it moves north and covers the whole country by about early July.',
      ),
      ChatLine.them(
        'A good monsoon means good crops, and food for the whole country 🙏',
      ),
      ChatLine.fact(
        'India gets about three-quarters of its yearly rain from June to September. Mawsynram in Meghalaya is one of the wettest places on Earth!',
      ),
    ],
    hi: [
      ChatLine.day('मई का अंत'),
      ChatLine.them('आज बहुत गर्मी है ☀️ मेरे खेत सूखे हैं और फट गए हैं।'),
      ChatLine.them('यहाँ हर किसान आसमान की ओर देखकर इंतज़ार कर रहा है।'),
      ChatLine.choice([
        ChatOption(
          'किसका इंतज़ार?',
          'मानसून का! हर गर्मी में आने वाली बड़ी बारिश।',
        ),
        ChatOption(
          'कुएँ का पानी क्यों नहीं?',
          'कुओं और नदियों को भी भरने के लिए बारिश चाहिए। सब कुछ मानसून पर टिका है।',
        ),
      ]),
      ChatLine.them('हवाएँ बदल गई हैं। अब वे समुद्र की ओर से आ रही हैं 🌬️'),
      ChatLine.fact(
        'गर्मी में ज़मीन समुद्र से जल्दी गर्म होती है। हिंद महासागर से नम हवाएँ ज़मीन की ओर बहती हैं: यही दक्षिण-पश्चिम मानसून है।',
      ),
      ChatLine.day('जून की शुरुआत'),
      ChatLine.them(
        '🌧️🌧️ बारिश हो रही है!! मानसून आ गया! मेरे बच्चे बारिश में नाच रहे हैं!',
      ),
      ChatLine.choice([
        ChatOption(
          'यह सबसे पहले केरल क्यों पहुँचता है?',
          'केरल दक्षिणी छोर पर है, इसलिए समुद्र की हवाएँ सबसे पहले हम तक पहुँचती हैं।',
        ),
        ChatOption(
          'तुम क्या बोओगे?',
          'धान! उसे बहुत पानी चाहिए। यह ख़रीफ़ का मौसम है 🌾',
        ),
      ]),
      ChatLine.fact(
        'मानसून आमतौर पर 1 जून के आसपास केरल पहुँचता है। फिर यह उत्तर की ओर बढ़ता है और लगभग जुलाई की शुरुआत तक पूरे देश में छा जाता है।',
      ),
      ChatLine.them('अच्छा मानसून मतलब अच्छी फ़सल, और पूरे देश के लिए अनाज 🙏'),
      ChatLine.fact(
        'भारत की सालाना बारिश का लगभग तीन-चौथाई हिस्सा जून से सितंबर में होता है। मेघालय का मौसिनराम धरती की सबसे ज़्यादा बारिश वाली जगहों में से एक है!',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'neeraj_gold',
    emoji: '🥇',
    avatar: '📺',
    titleEn: 'Gold in Tokyo',
    titleHi: 'टोक्यो में सोना',
    nameEn: 'Aman, Neeraj’s fan',
    nameHi: 'अमन, नीरज का फ़ैन',
    placeEn: 'Panipat · August 2021',
    placeHi: 'पानीपत · अगस्त 2021',
    lessonId: 'bkj-sports-7',
    colour: 4,
    en: [
      ChatLine.day('Saturday, 7 August 2021'),
      ChatLine.them(
        'Are you watching?? Neeraj Chopra is in the javelin final at the Tokyo Olympics! 📺',
      ),
      ChatLine.choice([
        ChatOption(
          'Who is Neeraj Chopra?',
          'A young athlete from a village near Panipat, Haryana. He is also a soldier in the Indian Army!',
        ),
        ChatOption(
          'Is the stadium full?',
          'No! Because of Covid, there are almost no fans in the stadium. We are all watching on TV.',
        ),
      ]),
      ChatLine.them('His second throw… 87.58 metres!!! 😱'),
      ChatLine.them('Nobody else is even close!'),
      ChatLine.choice([
        ChatOption(
          'Can anyone still beat it?',
          'They are all trying… and failing! 🤞',
        ),
        ChatOption(
          'Has India won athletics gold before?',
          'Never! Not in any Olympics.',
        ),
      ]),
      ChatLine.them(
        '🥇🥇 GOLD!!! NEERAJ HAS WON GOLD!!! The national anthem is playing in Tokyo 🇮🇳',
      ),
      ChatLine.fact(
        'It was India’s first Olympic gold medal in athletics, and the first individual gold since Abhinav Bindra won shooting gold in 2008.',
      ),
      ChatLine.them('The whole village is dancing with dhol! 🥁'),
      ChatLine.fact(
        'India now celebrates 7 August as National Javelin Day. Neeraj went on to win silver at the Paris Olympics in 2024.',
      ),
    ],
    hi: [
      ChatLine.day('शनिवार, 7 अगस्त 2021'),
      ChatLine.them(
        'देख रहे हो?? नीरज चोपड़ा टोक्यो ओलंपिक के भाला फेंक फ़ाइनल में हैं! 📺',
      ),
      ChatLine.choice([
        ChatOption(
          'नीरज चोपड़ा कौन हैं?',
          'हरियाणा में पानीपत के पास के एक गाँव के युवा खिलाड़ी। वे भारतीय सेना में सैनिक भी हैं!',
        ),
        ChatOption(
          'क्या स्टेडियम भरा है?',
          'नहीं! कोविड की वजह से स्टेडियम में लगभग कोई दर्शक नहीं हैं। हम सब टीवी पर देख रहे हैं।',
        ),
      ]),
      ChatLine.them('उनका दूसरा थ्रो… 87.58 मीटर!!! 😱'),
      ChatLine.them('कोई और पास भी नहीं है!'),
      ChatLine.choice([
        ChatOption(
          'क्या कोई अब भी इसे हरा सकता है?',
          'सब कोशिश कर रहे हैं… और नाकाम हो रहे हैं! 🤞',
        ),
        ChatOption(
          'क्या भारत ने पहले एथलेटिक्स में सोना जीता है?',
          'कभी नहीं! किसी भी ओलंपिक में नहीं।',
        ),
      ]),
      ChatLine.them(
        '🥇🥇 सोना!!! नीरज ने स्वर्ण जीत लिया!!! टोक्यो में राष्ट्रगान बज रहा है 🇮🇳',
      ),
      ChatLine.fact(
        'यह एथलेटिक्स में भारत का पहला ओलंपिक स्वर्ण पदक था, और 2008 में अभिनव बिंद्रा के निशानेबाज़ी स्वर्ण के बाद पहला व्यक्तिगत स्वर्ण।',
      ),
      ChatLine.them('पूरा गाँव ढोल पर नाच रहा है! 🥁'),
      ChatLine.fact(
        'भारत अब 7 अगस्त को राष्ट्रीय भाला फेंक दिवस मनाता है। नीरज ने 2024 के पेरिस ओलंपिक में रजत पदक भी जीता।',
      ),
    ],
  ),
];
