import 'chat_stories.dart';

/// 💬 Batch 2 of the chat stories. They appear on Home one by one: each
/// story read to the end brings the next one (see `unlockedStories`).
/// The people are made up; the events are real. Written for JaKnow in our
/// own words.
const List<ChatStory> chatStoriesBatch2 = [
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'shivaji_raigad',
    emoji: '🚩',
    avatar: '🛡️',
    titleEn: 'A king at Raigad',
    titleHi: 'रायगढ़ में राजा',
    nameEn: 'Tanaji, fort guard',
    nameHi: 'तानाजी, क़िले का पहरेदार',
    placeEn: 'Raigad fort · June 1674',
    placeHi: 'रायगढ़ क़िला · जून 1674',
    lessonId: 'gk-medieval-8',
    colour: 0,
    en: [
      ChatLine.day('5 June 1674'),
      ChatLine.them('Jai Bhavani! 🚩 You won’t believe how busy Raigad is!'),
      ChatLine.them(
        'Priests, chiefs and guests have climbed all the way up the hill fort.',
      ),
      ChatLine.choice([
        ChatOption(
          'What is happening?',
          'Tomorrow Shivaji Maharaj will be crowned king! 👑',
        ),
        ChatOption(
          'Who is the chief priest?',
          'A famous scholar, Gaga Bhatt, came all the way from Kashi (Varanasi).',
        ),
      ]),
      ChatLine.fact(
        'Shivaji had already won many forts from the Adil Shahi kingdom of Bijapur and fought the Mughals. A coronation made him a crowned king in everyone’s eyes.',
      ),
      ChatLine.day('6 June 1674'),
      ChatLine.them('It is done! He is now Chhatrapati Shivaji Maharaj! 🎉'),
      ChatLine.choice([
        ChatOption(
          'What does Chhatrapati mean?',
          'The king who holds the royal umbrella over his people, a protector.',
        ),
        ChatOption(
          'How will he rule?',
          'With a council of eight ministers, the Ashta Pradhan. Each looks after one job.',
        ),
      ]),
      ChatLine.them(
        'And he keeps building sea forts and a navy, so no one can attack us from the sea ⚓',
      ),
      ChatLine.fact(
        'Shivaji’s Ashta Pradhan included a Peshwa (chief minister). He built a strong navy and sea forts such as Sindhudurg. He died in 1680, and the Maratha power he founded later spread over much of India.',
      ),
    ],
    hi: [
      ChatLine.day('5 जून 1674'),
      ChatLine.them(
        'जय भवानी! 🚩 यक़ीन नहीं होगा, रायगढ़ में कितनी चहल-पहल है!',
      ),
      ChatLine.them(
        'पुजारी, सरदार और मेहमान पहाड़ी क़िले पर ऊपर तक चढ़ आए हैं।',
      ),
      ChatLine.choice([
        ChatOption(
          'क्या हो रहा है?',
          'कल शिवाजी महाराज का राज्याभिषेक होगा! 👑',
        ),
        ChatOption(
          'मुख्य पुजारी कौन हैं?',
          'एक प्रसिद्ध विद्वान, गागा भट्ट, जो काशी (वाराणसी) से आए हैं।',
        ),
      ]),
      ChatLine.fact(
        'शिवाजी बीजापुर की आदिलशाही से कई क़िले जीत चुके थे और मुग़लों से लड़ चुके थे। राज्याभिषेक से वे सबकी नज़र में एक ताजधारी राजा बन गए।',
      ),
      ChatLine.day('6 जून 1674'),
      ChatLine.them('हो गया! अब वे छत्रपति शिवाजी महाराज हैं! 🎉'),
      ChatLine.choice([
        ChatOption(
          'छत्रपति का मतलब क्या है?',
          'वह राजा जो अपनी प्रजा पर छत्र रखता है, यानी रक्षक।',
        ),
        ChatOption(
          'वे राज कैसे करेंगे?',
          'आठ मंत्रियों की सभा, अष्टप्रधान, के साथ। हर मंत्री एक काम देखता है।',
        ),
      ]),
      ChatLine.them(
        'और वे समुद्री क़िले और नौसेना बना रहे हैं, ताकि कोई समुद्र से हम पर हमला न कर सके ⚓',
      ),
      ChatLine.fact(
        'शिवाजी के अष्टप्रधान में पेशवा (मुख्यमंत्री) भी था। उन्होंने मज़बूत नौसेना और सिंधुदुर्ग जैसे समुद्री क़िले बनाए। 1680 में उनका निधन हुआ, और उनकी शुरू की मराठा शक्ति बाद में भारत के बड़े हिस्से में फैली।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'nalanda',
    emoji: '📜',
    avatar: '🧑‍🎓',
    titleEn: 'A student at Nalanda',
    titleHi: 'नालंदा का विद्यार्थी',
    nameEn: 'Mitra, student',
    nameHi: 'मित्र, विद्यार्थी',
    placeEn: 'Nalanda, Bihar · about 637 CE',
    placeHi: 'नालंदा, बिहार · लगभग 637 ई.',
    lessonId: 'bkj-culture-8',
    colour: 1,
    en: [
      ChatLine.day('A morning at Nalanda, about 637 CE'),
      ChatLine.them('I passed! 🙌 I am now a student of Nalanda!'),
      ChatLine.choice([
        ChatOption(
          'Passed what?',
          'The test at the gate! The gatekeepers are scholars, and they ask hard questions. Many people are sent home.',
        ),
        ChatOption(
          'What will you study?',
          'Buddhist teachings, grammar, logic, medicine, even astronomy!',
        ),
      ]),
      ChatLine.them(
        'There are thousands of students and teachers here, with big halls and rooms to live in.',
      ),
      ChatLine.fact(
        'Nalanda in Bihar grew into a great centre of learning from the 5th century CE, under the Gupta kings. Students came from as far as China, Korea and Tibet.',
      ),
      ChatLine.them(
        'Guess who sits two rows in front of me? A monk from China! 🇨🇳',
      ),
      ChatLine.choice([
        ChatOption(
          'What is his name?',
          'Xuanzang. He walked for years across mountains and deserts to study here.',
        ),
        ChatOption(
          'Why did he come so far?',
          'To read the Buddhist books in the original and take copies home.',
        ),
      ]),
      ChatLine.them(
        'He writes down everything he sees. One day people will read his notes 📝',
      ),
      ChatLine.fact(
        'Xuanzang (also called Hiuen Tsang) studied at Nalanda in the 7th century, in the time of King Harshavardhana, and wrote about India. Nalanda was destroyed around 1200 CE. Its ruins are now a UNESCO World Heritage Site.',
      ),
    ],
    hi: [
      ChatLine.day('नालंदा की एक सुबह, लगभग 637 ई.'),
      ChatLine.them('मैं पास हो गया! 🙌 अब मैं नालंदा का विद्यार्थी हूँ!'),
      ChatLine.choice([
        ChatOption(
          'किस में पास?',
          'दरवाज़े की परीक्षा में! द्वारपाल ख़ुद विद्वान हैं और कठिन सवाल पूछते हैं। बहुत लोगों को लौटा देते हैं।',
        ),
        ChatOption(
          'तुम क्या पढ़ोगे?',
          'बौद्ध शिक्षा, व्याकरण, तर्क, चिकित्सा, और खगोल विज्ञान भी!',
        ),
      ]),
      ChatLine.them(
        'यहाँ हज़ारों विद्यार्थी और शिक्षक हैं, बड़े-बड़े सभागार और रहने के कमरे हैं।',
      ),
      ChatLine.fact(
        'बिहार का नालंदा 5वीं सदी ई. से गुप्त राजाओं के समय में शिक्षा का बड़ा केंद्र बना। यहाँ चीन, कोरिया और तिब्बत तक से विद्यार्थी आते थे।',
      ),
      ChatLine.them(
        'पता है मुझसे दो पंक्ति आगे कौन बैठता है? चीन से आए एक भिक्षु! 🇨🇳',
      ),
      ChatLine.choice([
        ChatOption(
          'उनका नाम क्या है?',
          'ह्वेनसांग। वे पहाड़ों और रेगिस्तानों को पार करके बरसों पैदल चलकर यहाँ पढ़ने आए।',
        ),
        ChatOption(
          'वे इतनी दूर क्यों आए?',
          'बौद्ध ग्रंथ मूल रूप में पढ़ने और उनकी प्रतियाँ घर ले जाने के लिए।',
        ),
      ]),
      ChatLine.them(
        'वे जो देखते हैं, सब लिख लेते हैं। एक दिन लोग उनकी बातें पढ़ेंगे 📝',
      ),
      ChatLine.fact(
        'ह्वेनसांग ने 7वीं सदी में राजा हर्षवर्धन के समय नालंदा में पढ़ाई की और भारत के बारे में लिखा। नालंदा लगभग 1200 ई. में नष्ट कर दिया गया। इसके खंडहर अब यूनेस्को विश्व धरोहर स्थल हैं।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'quit_india',
    emoji: '✊',
    avatar: '👩',
    titleEn: 'Do or Die, 1942',
    titleHi: 'करो या मरो, 1942',
    nameEn: 'Kamla, college student',
    nameHi: 'कमला, कॉलेज की छात्रा',
    placeEn: 'Bombay · August 1942',
    placeHi: 'बंबई · अगस्त 1942',
    lessonId: 'gk-modern-9',
    colour: 2,
    en: [
      ChatLine.day('Saturday, 8 August 1942'),
      ChatLine.them('I am at Gowalia Tank Maidan. The ground is packed! 🇮🇳'),
      ChatLine.them(
        'The Congress has just passed the Quit India resolution. The British must leave India now.',
      ),
      ChatLine.choice([
        ChatOption(
          'What did Gandhiji say?',
          '“Do or Die!” Karo ya maro. We will either free India or die trying.',
        ),
        ChatOption(
          'Why now, in the middle of a world war?',
          'Because Indians are tired of waiting. We want freedom, not promises.',
        ),
      ]),
      ChatLine.day('Sunday, 9 August 1942'),
      ChatLine.them(
        '😨 Early this morning the police arrested Gandhiji, Nehru and almost every leader!',
      ),
      ChatLine.choice([
        ChatOption(
          'So is it over?',
          'No! A young woman, Aruna Asaf Ali, just raised the flag at the maidan anyway.',
        ),
        ChatOption(
          'Who is leading now?',
          'Ordinary people! Students, workers and farmers everywhere.',
        ),
      ]),
      ChatLine.fact(
        'The Quit India Movement began on 8–9 August 1942. With leaders in jail, ordinary people led it. Gowalia Tank Maidan is now called August Kranti Maidan.',
      ),
      ChatLine.them(
        'Psst… tonight we listen to a secret radio. Don’t tell anyone 📻',
      ),
      ChatLine.fact(
        'Usha Mehta, a 22-year-old student, ran a secret Congress Radio in Bombay for weeks before she was caught. India became free five years later, in 1947.',
      ),
    ],
    hi: [
      ChatLine.day('शनिवार, 8 अगस्त 1942'),
      ChatLine.them(
        'मैं ग्वालिया टैंक मैदान में हूँ। मैदान खचाखच भरा है! 🇮🇳',
      ),
      ChatLine.them(
        'कांग्रेस ने अभी भारत छोड़ो प्रस्ताव पास किया है। अंग्रेज़ों को अब भारत छोड़ना होगा।',
      ),
      ChatLine.choice([
        ChatOption(
          'गांधीजी ने क्या कहा?',
          '“करो या मरो!” या तो हम भारत को आज़ाद करेंगे या कोशिश में जान दे देंगे।',
        ),
        ChatOption(
          'विश्व युद्ध के बीच अभी क्यों?',
          'क्योंकि भारतीय इंतज़ार करते-करते थक गए हैं। हमें आज़ादी चाहिए, वादे नहीं।',
        ),
      ]),
      ChatLine.day('रविवार, 9 अगस्त 1942'),
      ChatLine.them(
        '😨 आज सुबह-सुबह पुलिस ने गांधीजी, नेहरू और लगभग सभी नेताओं को गिरफ़्तार कर लिया!',
      ),
      ChatLine.choice([
        ChatOption(
          'तो क्या सब ख़त्म?',
          'नहीं! एक युवा महिला, अरुणा आसफ़ अली, ने फिर भी मैदान में झंडा फहरा दिया।',
        ),
        ChatOption(
          'अब कौन अगुवाई कर रहा है?',
          'आम लोग! हर जगह छात्र, मज़दूर और किसान।',
        ),
      ]),
      ChatLine.fact(
        'भारत छोड़ो आंदोलन 8–9 अगस्त 1942 को शुरू हुआ। नेता जेल में थे, इसलिए आम लोगों ने इसे आगे बढ़ाया। ग्वालिया टैंक मैदान को अब अगस्त क्रांति मैदान कहते हैं।',
      ),
      ChatLine.them(
        'श्श… आज रात हम एक गुप्त रेडियो सुनेंगे। किसी को बताना मत 📻',
      ),
      ChatLine.fact(
        '22 साल की छात्रा उषा मेहता ने बंबई में पकड़े जाने से पहले कई हफ़्तों तक गुप्त कांग्रेस रेडियो चलाया। पाँच साल बाद, 1947 में भारत आज़ाद हुआ।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'first_election',
    emoji: '🗳️',
    avatar: '👨‍💼',
    titleEn: 'India’s first vote',
    titleHi: 'भारत का पहला चुनाव',
    nameEn: 'Mohan, polling officer',
    nameHi: 'मोहन, मतदान अधिकारी',
    placeEn: 'A village booth · 1951–52',
    placeHi: 'गाँव का बूथ · 1951–52',
    lessonId: 'bkj-demo-1',
    colour: 3,
    en: [
      ChatLine.day('Thursday, 25 October 1951'),
      ChatLine.them('Big news! India’s first general election has started 🗳️'),
      ChatLine.them(
        'Voting began early in the snowy hills of Himachal, before the winter snow closes the roads.',
      ),
      ChatLine.choice([
        ChatOption(
          'Who can vote?',
          'Every adult aged 21 or more, rich or poor, man or woman. One person, one vote!',
        ),
        ChatOption(
          'How many voters are there?',
          'About 17 crore! The biggest election the world had ever seen.',
        ),
      ]),
      ChatLine.fact(
        'The first general election ran from October 1951 to February 1952. Sukumar Sen was India’s first Chief Election Commissioner.',
      ),
      ChatLine.day('January 1952'),
      ChatLine.them(
        'Today it’s my booth’s turn. But most people here can’t read 🤔',
      ),
      ChatLine.choice([
        ChatOption(
          'Then how do they vote?',
          'Every candidate has their own ballot box with a party symbol on it. You drop your paper in the box with your symbol.',
        ),
        ChatOption(
          'Will they even come?',
          'Look at the line! Old people walked miles in their best clothes 😊',
        ),
      ]),
      ChatLine.them(
        'I feel proud. Today the farmer and the landlord each have exactly one vote.',
      ),
      ChatLine.fact(
        'The Congress won and Jawaharlal Nehru became Prime Minister. Many women had been listed only as “wife of” or “mother of”. The Election Commission insisted on their own names, and about 28 lakh women who didn’t give them were left off the list.',
      ),
    ],
    hi: [
      ChatLine.day('गुरुवार, 25 अक्टूबर 1951'),
      ChatLine.them('बड़ी ख़बर! भारत का पहला आम चुनाव शुरू हो गया 🗳️'),
      ChatLine.them(
        'वोटिंग हिमाचल की बर्फ़ीली पहाड़ियों में जल्दी शुरू हुई, सर्दी की बर्फ़ से रास्ते बंद होने से पहले।',
      ),
      ChatLine.choice([
        ChatOption(
          'वोट कौन दे सकता है?',
          '21 साल या उससे बड़ा हर वयस्क, अमीर हो या ग़रीब, आदमी हो या औरत। एक व्यक्ति, एक वोट!',
        ),
        ChatOption(
          'कितने मतदाता हैं?',
          'लगभग 17 करोड़! दुनिया का तब तक का सबसे बड़ा चुनाव।',
        ),
      ]),
      ChatLine.fact(
        'पहला आम चुनाव अक्टूबर 1951 से फ़रवरी 1952 तक चला। सुकुमार सेन भारत के पहले मुख्य चुनाव आयुक्त थे।',
      ),
      ChatLine.day('जनवरी 1952'),
      ChatLine.them(
        'आज मेरे बूथ की बारी है। पर यहाँ ज़्यादातर लोग पढ़ नहीं सकते 🤔',
      ),
      ChatLine.choice([
        ChatOption(
          'तो वे वोट कैसे देंगे?',
          'हर उम्मीदवार की अपनी मतपेटी है, जिस पर पार्टी का चिह्न बना है। अपना पर्चा अपने चिह्न वाली पेटी में डालो।',
        ),
        ChatOption(
          'क्या लोग आएँगे भी?',
          'लाइन तो देखो! बुज़ुर्ग अपने सबसे अच्छे कपड़ों में मीलों पैदल चलकर आए हैं 😊',
        ),
      ]),
      ChatLine.them(
        'मुझे गर्व है। आज किसान और ज़मींदार, दोनों के पास बराबर एक-एक वोट है।',
      ),
      ChatLine.fact(
        'कांग्रेस जीती और जवाहरलाल नेहरू प्रधानमंत्री बने। बहुत-सी महिलाओं को सूची में सिर्फ़ “किसी की पत्नी” या “किसी की माँ” लिखा गया था। चुनाव आयोग ने उनके अपने नाम लिखने पर ज़ोर दिया, और जिन लगभग 28 लाख महिलाओं ने नाम नहीं दिए, वे सूची से बाहर रह गईं।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'world_cup_1983',
    emoji: '🏏',
    avatar: '🧢',
    titleEn: 'Lord’s, June 1983',
    titleHi: 'लॉर्ड्स, जून 1983',
    nameEn: 'Vicky, cricket fan',
    nameHi: 'विक्की, क्रिकेट का दीवाना',
    placeEn: 'London · June 1983',
    placeHi: 'लंदन · जून 1983',
    lessonId: 'bkj-sports-3',
    colour: 4,
    en: [
      ChatLine.day('Saturday, 18 June 1983'),
      ChatLine.them('India were 17 for 5 against Zimbabwe 😱 I almost cried.'),
      ChatLine.them(
        'Then our captain Kapil Dev walked in and smashed 175 not out!! 🔥',
      ),
      ChatLine.choice([
        ChatOption(
          'Did you watch it on TV?',
          'Nobody could! The TV people were on strike that day, so it was never filmed.',
        ),
        ChatOption('Did India win?', 'Yes, by 31 runs. Now we have hope!'),
      ]),
      ChatLine.fact(
        'Kapil Dev’s 175* at Tunbridge Wells is one of the greatest one-day innings ever, and no video of it exists.',
      ),
      ChatLine.day('Saturday, 25 June 1983 · the final at Lord’s'),
      ChatLine.them(
        'We made only 183 😟 And West Indies have won the last two World Cups.',
      ),
      ChatLine.choice([
        ChatOption(
          'Who is the danger man?',
          'Viv Richards! He is hitting fours everywhere…',
        ),
        ChatOption(
          'Can our bowlers do it?',
          'They’re bowling their hearts out. Madan Lal is coming on now.',
        ),
      ]),
      ChatLine.them(
        'KAPIL RAN BACK AND CAUGHT RICHARDS!!! 🙌🙌 West Indies all out for 140!',
      ),
      ChatLine.fact(
        'India won by 43 runs to become world champions for the first time. Mohinder Amarnath was Man of the Match. The win made cricket hugely popular across India.',
      ),
    ],
    hi: [
      ChatLine.day('शनिवार, 18 जून 1983'),
      ChatLine.them(
        'ज़िम्बाब्वे के ख़िलाफ़ भारत 17 रन पर 5 विकेट 😱 मैं तो रोने वाला था।',
      ),
      ChatLine.them('फिर कप्तान कपिल देव आए और नाबाद 175 रन ठोक दिए!! 🔥'),
      ChatLine.choice([
        ChatOption(
          'तुमने टीवी पर देखा?',
          'कोई नहीं देख पाया! उस दिन टीवी वालों की हड़ताल थी, इसलिए कभी रिकॉर्ड ही नहीं हुआ।',
        ),
        ChatOption('भारत जीता?', 'हाँ, 31 रन से। अब उम्मीद जागी है!'),
      ]),
      ChatLine.fact(
        'टनब्रिज वेल्स में कपिल देव की नाबाद 175 रन की पारी वनडे की सबसे महान पारियों में गिनी जाती है, और इसका कोई वीडियो नहीं है।',
      ),
      ChatLine.day('शनिवार, 25 जून 1983 · लॉर्ड्स में फ़ाइनल'),
      ChatLine.them(
        'हम सिर्फ़ 183 बना पाए 😟 और वेस्टइंडीज़ पिछले दोनों वर्ल्ड कप जीत चुका है।',
      ),
      ChatLine.choice([
        ChatOption(
          'ख़तरनाक बल्लेबाज़ कौन है?',
          'विव रिचर्ड्स! चारों तरफ़ चौके मार रहे हैं…',
        ),
        ChatOption(
          'क्या हमारे गेंदबाज़ कर पाएँगे?',
          'जी-जान से गेंदबाज़ी कर रहे हैं। अब मदन लाल आ रहे हैं।',
        ),
      ]),
      ChatLine.them(
        'कपिल ने पीछे दौड़कर रिचर्ड्स का कैच पकड़ लिया!!! 🙌🙌 वेस्टइंडीज़ 140 पर ऑल आउट!',
      ),
      ChatLine.fact(
        'भारत 43 रन से जीतकर पहली बार विश्व चैंपियन बना। मोहिंदर अमरनाथ मैन ऑफ़ द मैच थे। इस जीत से क्रिकेट पूरे भारत में बहुत लोकप्रिय हो गया।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'green_revolution',
    emoji: '🌾',
    avatar: '👳',
    titleEn: 'The magic wheat',
    titleHi: 'जादुई गेहूँ',
    nameEn: 'Gurdev, farmer',
    nameHi: 'गुरदेव, किसान',
    placeEn: 'A village in Punjab · 1966–68',
    placeHi: 'पंजाब का एक गाँव · 1966–68',
    lessonId: 'bkj-econ-3',
    colour: 0,
    en: [
      ChatLine.day('Winter 1966'),
      ChatLine.them(
        'Puttar, the country is short of food. We even buy wheat from abroad 😟',
      ),
      ChatLine.them(
        'Today the farm officer gave me new seeds. Short wheat, from Mexico!',
      ),
      ChatLine.choice([
        ChatOption(
          'Why short wheat?',
          'Tall wheat falls over when the grains get heavy. This short kind stands strong and carries more grain.',
        ),
        ChatOption(
          'Who made these seeds?',
          'A scientist called Norman Borlaug in Mexico. Our own Dr M.S. Swaminathan helped bring them here.',
        ),
      ]),
      ChatLine.fact(
        'These were high-yielding variety (HYV) seeds. With water, fertiliser and care they gave far more grain than old seeds.',
      ),
      ChatLine.them(
        'But they are thirsty. I need a tube well and fertiliser too 💧',
      ),
      ChatLine.day('Harvest time, 1968'),
      ChatLine.them(
        'Puttar!! The field is gold from end to end 🌾🌾 I’ve never seen so much grain!',
      ),
      ChatLine.choice([
        ChatOption(
          'Is it the same everywhere?',
          'All over Punjab and Haryana! The mandis are overflowing.',
        ),
        ChatOption(
          'Any worries?',
          'The water under the ground is going down. We must use it wisely.',
        ),
      ]),
      ChatLine.fact(
        'This was the Green Revolution. India had record wheat harvests and soon stopped depending on food from abroad. Borlaug won the Nobel Peace Prize in 1970; Swaminathan is called its father in India. Later, falling groundwater and tired soil became problems.',
      ),
    ],
    hi: [
      ChatLine.day('सर्दियाँ 1966'),
      ChatLine.them(
        'पुत्तर, देश में अनाज की कमी है। हम बाहर से भी गेहूँ ख़रीदते हैं 😟',
      ),
      ChatLine.them(
        'आज कृषि अधिकारी ने मुझे नए बीज दिए। छोटे क़द वाला गेहूँ, मेक्सिको से!',
      ),
      ChatLine.choice([
        ChatOption(
          'छोटा गेहूँ क्यों?',
          'लंबा गेहूँ दाने भारी होने पर गिर जाता है। यह छोटा वाला मज़बूती से खड़ा रहता है और ज़्यादा दाने देता है।',
        ),
        ChatOption(
          'ये बीज किसने बनाए?',
          'मेक्सिको में नॉर्मन बोरलॉग नाम के वैज्ञानिक ने। हमारे अपने डॉ. एम.एस. स्वामीनाथन ने इन्हें यहाँ लाने में मदद की।',
        ),
      ]),
      ChatLine.fact(
        'ये अधिक उपज देने वाली क़िस्म (HYV) के बीज थे। पानी, खाद और देखभाल से ये पुराने बीजों से कहीं ज़्यादा अनाज देते थे।',
      ),
      ChatLine.them(
        'पर इन्हें पानी बहुत चाहिए। मुझे ट्यूबवेल और खाद भी लेनी होगी 💧',
      ),
      ChatLine.day('फ़सल का समय, 1968'),
      ChatLine.them(
        'पुत्तर!! खेत एक सिरे से दूसरे सिरे तक सोना हो गया 🌾🌾 इतना अनाज कभी नहीं देखा!',
      ),
      ChatLine.choice([
        ChatOption(
          'क्या हर जगह ऐसा है?',
          'पूरे पंजाब और हरियाणा में! मंडियाँ भरी पड़ी हैं।',
        ),
        ChatOption(
          'कोई चिंता?',
          'ज़मीन के नीचे का पानी कम हो रहा है। हमें उसे समझदारी से इस्तेमाल करना होगा।',
        ),
      ]),
      ChatLine.fact(
        'यही हरित क्रांति थी। भारत में गेहूँ की रिकॉर्ड फ़सल हुई और जल्द ही विदेशी अनाज पर निर्भरता ख़त्म हुई। बोरलॉग को 1970 में नोबेल शांति पुरस्कार मिला; भारत में स्वामीनाथन को इसका जनक कहते हैं। बाद में गिरता भूजल और थकी मिट्टी समस्या बने।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'mangalyaan',
    emoji: '🔴',
    avatar: '👩‍🔬',
    titleEn: 'Mission to Mars',
    titleHi: 'मंगल मिशन',
    nameEn: 'Priya, ISRO engineer',
    nameHi: 'प्रिया, इसरो इंजीनियर',
    placeEn: 'Bengaluru · 2013–14',
    placeHi: 'बेंगलुरु · 2013–14',
    lessonId: 'bkj-science-6',
    colour: 1,
    en: [
      ChatLine.day('Tuesday, 5 November 2013'),
      ChatLine.them(
        '🚀 Lift-off! Our Mars Orbiter just left Sriharikota on the PSLV!',
      ),
      ChatLine.choice([
        ChatOption(
          'How long to reach Mars?',
          'About 10 months. It has to travel hundreds of millions of kilometres.',
        ),
        ChatOption(
          'What will it do there?',
          'Go round Mars and study its air and surface with its cameras and sensors.',
        ),
      ]),
      ChatLine.fact(
        'The Mars Orbiter Mission is also called Mangalyaan. Only a few space agencies had ever reached Mars, and many first tries had failed.',
      ),
      ChatLine.day('Wednesday, 24 September 2014'),
      ChatLine.them(
        'It’s early morning. The whole team is in the control room. Nobody is breathing 😬',
      ),
      ChatLine.them(
        'The engine must fire at exactly the right time to slow it down, or it will fly past Mars forever.',
      ),
      ChatLine.choice([
        ChatOption(
          'Can you control it live?',
          'No! A signal takes over 12 minutes to reach Mars. The spacecraft has to do it by itself.',
        ),
        ChatOption('Is it working?', 'Waiting for the signal… waiting…'),
      ]),
      ChatLine.them(
        'WE’RE IN MARS ORBIT!!! 🎉🔴 Everyone is clapping and hugging!',
      ),
      ChatLine.fact(
        'India became the first country to reach Mars orbit on its first try, and the first in Asia. The mission cost about ₹450 crore, less than some Hollywood films. Photos of the women scientists celebrating went around the world.',
      ),
    ],
    hi: [
      ChatLine.day('मंगलवार, 5 नवंबर 2013'),
      ChatLine.them(
        '🚀 लिफ़्ट-ऑफ़! हमारा मार्स ऑर्बिटर PSLV से श्रीहरिकोटा से उड़ गया!',
      ),
      ChatLine.choice([
        ChatOption(
          'मंगल तक पहुँचने में कितना समय?',
          'लगभग 10 महीने। इसे करोड़ों किलोमीटर का सफ़र करना है।',
        ),
        ChatOption(
          'वहाँ यह क्या करेगा?',
          'मंगल के चक्कर लगाएगा और अपने कैमरों और सेंसरों से उसकी हवा और ज़मीन का अध्ययन करेगा।',
        ),
      ]),
      ChatLine.fact(
        'मार्स ऑर्बिटर मिशन को मंगलयान भी कहते हैं। तब तक कुछ ही अंतरिक्ष एजेंसियाँ मंगल तक पहुँची थीं, और कई पहली कोशिशें नाकाम रही थीं।',
      ),
      ChatLine.day('बुधवार, 24 सितंबर 2014'),
      ChatLine.them(
        'सुबह-सुबह का समय है। पूरी टीम कंट्रोल रूम में है। सबकी साँस अटकी है 😬',
      ),
      ChatLine.them(
        'इंजन को ठीक सही समय पर चलकर इसकी रफ़्तार धीमी करनी है, वरना यह हमेशा के लिए मंगल के पास से निकल जाएगा।',
      ),
      ChatLine.choice([
        ChatOption(
          'क्या तुम इसे सीधे चला सकते हो?',
          'नहीं! सिग्नल को मंगल तक पहुँचने में 12 मिनट से ज़्यादा लगते हैं। यान को सब ख़ुद करना है।',
        ),
        ChatOption('क्या यह काम कर रहा है?', 'सिग्नल का इंतज़ार… इंतज़ार…'),
      ]),
      ChatLine.them(
        'हम मंगल की कक्षा में पहुँच गए!!! 🎉🔴 सब ताली बजा रहे हैं और गले मिल रहे हैं!',
      ),
      ChatLine.fact(
        'भारत पहली ही कोशिश में मंगल की कक्षा में पहुँचने वाला पहला देश बना, और एशिया में पहला। मिशन पर लगभग ₹450 करोड़ ख़र्च हुए, कुछ हॉलीवुड फ़िल्मों से भी कम। जश्न मनाती महिला वैज्ञानिकों की तस्वीरें पूरी दुनिया में छा गईं।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'kalpana_chawla',
    emoji: '👩‍🚀',
    avatar: '👧',
    titleEn: 'My friend in space',
    titleHi: 'अंतरिक्ष में मेरी सहेली',
    nameEn: 'Sunita, school friend',
    nameHi: 'सुनीता, स्कूल की सहेली',
    placeEn: 'Karnal, Haryana · November 1997',
    placeHi: 'करनाल, हरियाणा · नवंबर 1997',
    lessonId: 'bkj-greats-4',
    colour: 2,
    en: [
      ChatLine.day('Wednesday, 19 November 1997'),
      ChatLine.them(
        'Are you watching the news?! Our Kalpana is going to SPACE! 🚀',
      ),
      ChatLine.them(
        'The girl from our school in Karnal who drew aeroplanes all the time ✈️',
      ),
      ChatLine.choice([
        ChatOption(
          'How did she get there?',
          'She studied aeronautical engineering in Chandigarh, then went to the USA, studied more and joined NASA.',
        ),
        ChatOption(
          'Which spaceship?',
          'The space shuttle Columbia, from Florida in the USA.',
        ),
      ]),
      ChatLine.fact(
        'Kalpana Chawla, born in Karnal, Haryana, became the first woman of Indian origin to go to space, on mission STS-87 in 1997.',
      ),
      ChatLine.them(
        'People used to say girls don’t become engineers. Look at her now! 💪',
      ),
      ChatLine.choice([
        ChatOption(
          'How long will she stay up?',
          'About two weeks, going round the Earth again and again 🌍',
        ),
        ChatOption(
          'What will she do there?',
          'Experiments! And she has to work a robot arm to send out a small satellite.',
        ),
      ]),
      ChatLine.them('I hope every little girl in Karnal is watching tonight ⭐'),
      ChatLine.fact(
        'Kalpana flew to space again in 2003. Sadly, Columbia broke apart while coming home on 1 February 2003 and all seven astronauts died. Schools, awards and a satellite have been named after her.',
      ),
    ],
    hi: [
      ChatLine.day('बुधवार, 19 नवंबर 1997'),
      ChatLine.them(
        'ख़बर देख रही हो?! हमारी कल्पना अंतरिक्ष में जा रही है! 🚀',
      ),
      ChatLine.them(
        'करनाल के हमारे स्कूल की वही लड़की जो हर वक़्त हवाई जहाज़ बनाती थी ✈️',
      ),
      ChatLine.choice([
        ChatOption(
          'वह वहाँ तक कैसे पहुँची?',
          'उसने चंडीगढ़ में एयरोनॉटिकल इंजीनियरिंग पढ़ी, फिर अमेरिका जाकर आगे पढ़ाई की और नासा में शामिल हुई।',
        ),
        ChatOption(
          'कौन-सा अंतरिक्ष यान?',
          'स्पेस शटल कोलंबिया, अमेरिका के फ़्लोरिडा से।',
        ),
      ]),
      ChatLine.fact(
        'हरियाणा के करनाल में जन्मी कल्पना चावला 1997 में मिशन STS-87 पर अंतरिक्ष जाने वाली भारतीय मूल की पहली महिला बनीं।',
      ),
      ChatLine.them(
        'लोग कहते थे लड़कियाँ इंजीनियर नहीं बनतीं। अब उसे देखो! 💪',
      ),
      ChatLine.choice([
        ChatOption(
          'वह कितने दिन ऊपर रहेगी?',
          'लगभग दो हफ़्ते, धरती के बार-बार चक्कर लगाते हुए 🌍',
        ),
        ChatOption(
          'वह वहाँ क्या करेगी?',
          'प्रयोग! और उसे एक रोबोट बाँह चलाकर एक छोटा उपग्रह छोड़ना है।',
        ),
      ]),
      ChatLine.them('काश आज रात करनाल की हर छोटी लड़की यह देख रही हो ⭐'),
      ChatLine.fact(
        'कल्पना 2003 में फिर अंतरिक्ष गईं। दुख की बात है कि 1 फ़रवरी 2003 को लौटते समय कोलंबिया टूट गया और सातों अंतरिक्ष यात्रियों की मृत्यु हो गई। उनके नाम पर स्कूल, पुरस्कार और एक उपग्रह रखे गए हैं।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'taj_mahal',
    emoji: '🕌',
    avatar: '👷',
    titleEn: 'Building the Taj',
    titleHi: 'ताज बनाते हुए',
    nameEn: 'Ustad Karim, stone inlayer',
    nameHi: 'उस्ताद करीम, पत्थर जड़ने वाले',
    placeEn: 'Agra · 1632–1643',
    placeHi: 'आगरा · 1632–1643',
    lessonId: 'bkj-culture-6',
    colour: 3,
    en: [
      ChatLine.day('Agra, 1632'),
      ChatLine.them(
        'Beta, I have work for many years now! A huge tomb by the Yamuna 🏗️',
      ),
      ChatLine.choice([
        ChatOption(
          'Whose tomb?',
          'Empress Mumtaz Mahal’s. Emperor Shah Jahan is heartbroken since she died last year.',
        ),
        ChatOption(
          'How many people are working?',
          'Thousands! I hear more than 20,000 stonecutters, carvers, painters and labourers.',
        ),
      ]),
      ChatLine.them(
        'The white marble comes from Makrana in Rajasthan. Elephants and bullock carts bring it.',
      ),
      ChatLine.fact(
        'Mumtaz Mahal died in 1631. Shah Jahan began the Taj Mahal soon after. Ustad Ahmad Lahauri is believed to be its chief architect.',
      ),
      ChatLine.day('Agra, 1643'),
      ChatLine.them(
        'Today I finished a flower on the tomb wall. Petals of red stone and green stone, set inside the marble 🌺',
      ),
      ChatLine.choice([
        ChatOption(
          'How is that done?',
          'We cut tiny pieces of coloured stone and fit them into carved marble so well you can’t feel the joins.',
        ),
        ChatOption(
          'Does it look nice?',
          'Hold a lamp near it at night and the stones glow ✨',
        ),
      ]),
      ChatLine.them(
        'The main tomb is ready. The gardens and gate will take more years.',
      ),
      ChatLine.fact(
        'This inlay art is called pietra dura (parchin kari). The whole Taj complex was finished around 1653. It became a UNESCO World Heritage Site in 1983 and is one of the New Seven Wonders of the World.',
      ),
    ],
    hi: [
      ChatLine.day('आगरा, 1632'),
      ChatLine.them(
        'बेटा, अब मेरे पास बरसों का काम है! यमुना किनारे एक विशाल मक़बरा 🏗️',
      ),
      ChatLine.choice([
        ChatOption(
          'किसका मक़बरा?',
          'मलिका मुमताज़ महल का। पिछले साल उनकी मृत्यु के बाद से बादशाह शाहजहाँ बहुत दुखी हैं।',
        ),
        ChatOption(
          'कितने लोग काम कर रहे हैं?',
          'हज़ारों! सुना है 20,000 से ज़्यादा पत्थर काटने वाले, नक़्क़ाश, चित्रकार और मज़दूर।',
        ),
      ]),
      ChatLine.them(
        'सफ़ेद संगमरमर राजस्थान के मकराना से आता है। हाथी और बैलगाड़ियाँ इसे लाती हैं।',
      ),
      ChatLine.fact(
        'मुमताज़ महल की मृत्यु 1631 में हुई। शाहजहाँ ने जल्द ही ताजमहल बनवाना शुरू किया। माना जाता है कि उस्ताद अहमद लाहौरी इसके मुख्य वास्तुकार थे।',
      ),
      ChatLine.day('आगरा, 1643'),
      ChatLine.them(
        'आज मैंने मक़बरे की दीवार पर एक फूल पूरा किया। लाल और हरे पत्थर की पंखुड़ियाँ, संगमरमर के अंदर जड़ी हुई 🌺',
      ),
      ChatLine.choice([
        ChatOption(
          'यह कैसे करते हैं?',
          'हम रंगीन पत्थर के छोटे टुकड़े काटकर खुदे संगमरमर में ऐसे बैठाते हैं कि जोड़ महसूस ही नहीं होते।',
        ),
        ChatOption(
          'क्या यह सुंदर दिखता है?',
          'रात में पास दीया रखो तो पत्थर चमक उठते हैं ✨',
        ),
      ]),
      ChatLine.them(
        'मुख्य मक़बरा तैयार है। बाग़ और दरवाज़े में अभी और साल लगेंगे।',
      ),
      ChatLine.fact(
        'जड़ाई की इस कला को पिएट्रा ड्यूरा (पच्चीकारी) कहते हैं। ताज का पूरा परिसर लगभग 1653 में पूरा हुआ। 1983 में यह यूनेस्को विश्व धरोहर स्थल बना और यह विश्व के नए सात अजूबों में से एक है।',
      ),
    ],
  ),
  // ---------------------------------------------------------------------
  ChatStory(
    id: 'chipko',
    emoji: '🌳',
    avatar: '👵',
    titleEn: 'Hug the trees',
    titleHi: 'पेड़ों से लिपट जाओ',
    nameEn: 'Bachni, village woman',
    nameHi: 'बचनी, गाँव की महिला',
    placeEn: 'Reni village, Chamoli · March 1974',
    placeHi: 'रैणी गाँव, चमोली · मार्च 1974',
    lessonId: 'bkj-env-6',
    colour: 4,
    en: [
      ChatLine.day('Tuesday, 26 March 1974'),
      ChatLine.them(
        'Come quickly!! Men with axes are walking up to our forest 🪓',
      ),
      ChatLine.them(
        'A contractor has been given our trees to cut, and our men are away in town today.',
      ),
      ChatLine.choice([
        ChatOption(
          'Why do the trees matter so much?',
          'They give us firewood, fodder for the animals and water. And they hold the hillside so it doesn’t slide.',
        ),
        ChatOption(
          'Who will stop them?',
          'Gaura Devi! She is gathering all the women of Reni.',
        ),
      ]),
      ChatLine.them(
        'We are hugging the trees. They will have to cut us first 🤗🌳',
      ),
      ChatLine.choice([
        ChatOption(
          'Aren’t you scared?',
          'Yes. But Gaura Devi said: this forest is like our mother’s home.',
        ),
        ChatOption(
          'What are the loggers doing?',
          'Shouting… now standing… now going back down the hill!! 🎉',
        ),
      ]),
      ChatLine.fact(
        'This was the Chipko Movement (“chipko” means to stick or cling). It started in 1973 near Gopeshwar with Chandi Prasad Bhatt’s group, and at Reni in 1974 Gaura Devi and the village women saved the forest.',
      ),
      ChatLine.them(
        'Tell everyone: the women of the hills saved our forest today 💚',
      ),
      ChatLine.fact(
        'Sunderlal Bahuguna carried the Chipko message across the country. In 1980 the government stopped the cutting of green trees in the Himalayan forests of Uttar Pradesh for 15 years.',
      ),
    ],
    hi: [
      ChatLine.day('मंगलवार, 26 मार्च 1974'),
      ChatLine.them(
        'जल्दी आओ!! कुल्हाड़ियाँ लिए आदमी हमारे जंगल की ओर चढ़ रहे हैं 🪓',
      ),
      ChatLine.them(
        'एक ठेकेदार को हमारे पेड़ काटने का ठेका मिला है, और आज हमारे आदमी शहर गए हैं।',
      ),
      ChatLine.choice([
        ChatOption(
          'पेड़ इतने ज़रूरी क्यों हैं?',
          'इनसे हमें लकड़ी, जानवरों के लिए चारा और पानी मिलता है। और ये पहाड़ी को थामे रखते हैं ताकि वह खिसके नहीं।',
        ),
        ChatOption(
          'उन्हें कौन रोकेगा?',
          'गौरा देवी! वे रैणी की सारी महिलाओं को इकट्ठा कर रही हैं।',
        ),
      ]),
      ChatLine.them(
        'हम पेड़ों से लिपट गए हैं। पहले उन्हें हमें काटना होगा 🤗🌳',
      ),
      ChatLine.choice([
        ChatOption(
          'डर नहीं लग रहा?',
          'लग रहा है। पर गौरा देवी ने कहा: यह जंगल हमारा मायका है।',
        ),
        ChatOption(
          'लकड़हारे क्या कर रहे हैं?',
          'चिल्ला रहे हैं… अब रुक गए… अब पहाड़ी से वापस उतर रहे हैं!! 🎉',
        ),
      ]),
      ChatLine.fact(
        'यह चिपको आंदोलन था (“चिपको” यानी लिपट जाना)। यह 1973 में गोपेश्वर के पास चंडी प्रसाद भट्ट के समूह से शुरू हुआ, और 1974 में रैणी में गौरा देवी और गाँव की महिलाओं ने जंगल बचाया।',
      ),
      ChatLine.them('सबको बताओ: आज पहाड़ की महिलाओं ने हमारा जंगल बचा लिया 💚'),
      ChatLine.fact(
        'सुंदरलाल बहुगुणा ने चिपको का संदेश पूरे देश में फैलाया। 1980 में सरकार ने उत्तर प्रदेश के हिमालयी जंगलों में हरे पेड़ काटने पर 15 साल की रोक लगा दी।',
      ),
    ],
  ),
];
