// The app's words in Hindi. The key is the English text exactly as written
// in the screens (tr('…')); the value is the Hindi. Words in {curly
// brackets} are filled in by the app and must stay the same.
// Anything missing here is simply shown in English.

const Map<String, String> hindiWords = {
  // ---------- Bottom bar ----------
  'Home': 'होम',
  'Quiz': 'क्विज़',
  'News': 'समाचार',
  'Pictures': 'तस्वीरें',
  'Learn': 'सीखें',
  'Boojho': 'बूझो',

  // ---------- Picture quiz ----------
  'Picture quiz': 'तस्वीर क्विज़',
  'Look at the picture and guess. Practice for fun: no XP.':
      'तस्वीर देखो और पहचानो। यह मज़े के लिए अभ्यास है: इसमें XP नहीं मिलता।',
  '{n} pictures': '{n} तस्वीरें',
  'Picture quiz done!': 'तस्वीर क्विज़ पूरा!',
  'Try another set!': 'अब दूसरा सेट आज़माओ!',
  'Score': 'स्कोर',
  'Monuments of India': 'भारत के स्मारक',
  'World landmarks': 'दुनिया की प्रसिद्ध जगहें',
  'Famous Indians': 'प्रसिद्ध भारतीय',
  'In the news': 'ख़बरों में',
  'Flags of the world': 'दुनिया के झंडे',

  // ---------- Welcome ----------
  'Namaste! I’m Boojho, your guide at JaKnow. Every day I’ll quiz you, '
          'share the news and teach you something new.':
      'नमस्ते! मैं बूझो हूँ, JaKnow में तुम्हारा साथी। मैं हर दिन तुमसे क्विज़ '
      'पूछूँगा, समाचार बताऊँगा और कुछ नया सिखाऊँगा।',
  'Let’s begin': 'चलो शुरू करें',
  'Mute Boojho': 'बूझो की आवाज़ बंद करें',
  'Unmute Boojho': 'बूझो की आवाज़ चालू करें',
  'BOOJHO IS SPEAKING': 'बूझो बोल रहा है',

  // ---------- Home ----------
  'Good morning': 'सुप्रभात',
  'Good afternoon': 'नमस्कार',
  'Good evening': 'शुभ संध्या',
  'Ready to sharpen your mind?': 'दिमाग़ तेज़ करने को तैयार?',
  'Namaste!': 'नमस्ते!',
  'Namaste, {name}!': 'नमस्ते, {name}!',
  '{hello} {questions} are ready. Warm up first?':
      '{hello} {questions} तैयार हैं। पहले थोड़ा अभ्यास करें?',
  '{questions} are ready. Shall we warm up first?':
      '{questions} तैयार हैं। पहले थोड़ा अभ्यास करें?',
  'You’re on a {n} day streak.': 'तुम्हारी स्ट्रीक {n} दिन की है।',
  'Let’s start your streak today!': 'चलो आज से अपनी स्ट्रीक शुरू करें!',
  '{n} easy questions': '{n} आसान सवाल',
  '{n} exam-style questions': '{n} परीक्षा जैसे सवाल',
  '{n} Foundation questions': '{n} फ़ाउंडेशन सवाल',
  '1 day': '1 दिन',
  '{n} days': '{n} दिन',
  'Here’s a tip: ten minutes every day beats one long hour once a week.':
      'एक सलाह: हफ़्ते में एक लंबे घंटे से बेहतर है रोज़ दस मिनट।',
  'Did you know? Reading the news out loud helps you remember it.':
      'क्या तुम जानते हो? समाचार ज़ोर से पढ़ने से वह याद रहता है।',
  'When a question is hard, take a guess. Mistakes help you learn!':
      'सवाल कठिन हो तो अंदाज़ा लगाओ। ग़लतियों से ही हम सीखते हैं!',
  'Try a different topic today. Variety keeps your mind sharp.':
      'आज कोई नया विषय आज़माओ। अलग-अलग चीज़ें दिमाग़ को तेज़ रखती हैं।',
  'Finish today’s {n} questions to start your streak!':
      'आज के {n} सवाल पूरे करो और अपनी स्ट्रीक शुरू करो!',
  '{days} in a row! Today is done. See you tomorrow!':
      'लगातार {days}! आज का काम पूरा। कल मिलते हैं!',
  '{days} in a row! Finish today’s {n} questions to make it {next}.':
      'लगातार {days}! आज के {n} सवाल पूरे करो और इसे {next} बनाओ।',
  'Type a question in the box and I’ll do my best!':
      'बॉक्स में सवाल लिखो, मैं पूरी कोशिश करूँगा!',
  'No problem. The quiz will be here when you’re ready.':
      'कोई बात नहीं। जब तुम तैयार हो, क्विज़ यहीं मिलेगा।',
  'Nice practice! XP counts for the first quiz each day. '
          'Your streak is still {days}.':
      'बढ़िया अभ्यास! XP हर दिन सिर्फ़ पहले क्विज़ पर मिलता है। '
      'तुम्हारी स्ट्रीक अब भी {days} की है।',
  'Your streak is now {days}! I’ll have new questions for you tomorrow.':
      'अब तुम्हारी स्ट्रीक {days} की है! कल मैं तुम्हारे लिए नए सवाल लाऊँगा।',
  'Start your streak': 'अपनी स्ट्रीक शुरू करें',
  '{n}-day streak': '{n} दिन की स्ट्रीक',
  'Done for today. See you tomorrow!': 'आज का काम पूरा। कल मिलते हैं!',
  'Finish {n} questions today to keep it alive':
      'इसे बनाए रखने के लिए आज {n} सवाल पूरे करें',
  'Today': 'आज',
  'Tap Boojho for a tip': 'सलाह के लिए बूझो को छुएँ',
  'BOOJHO · YOUR AI GUIDE': 'बूझो · तुम्हारा AI साथी',
  'Ask Boojho anything': 'बूझो से कुछ भी पूछें',
  'Take today’s quiz': 'आज का क्विज़ दें',
  'Level {level} · {label} · {n} questions':
      'लेवल {level} · {label} · {n} सवाल',
  'Speed round': 'स्पीड राउंड',
  '60 seconds · your best: {n}': '60 सेकंड · तुम्हारा बेस्ट: {n}',
  '60 seconds · as many as you can': '60 सेकंड · जितने हो सकें उतने',
  'DID YOU KNOW?': 'क्या आप जानते हैं?',
  'Did you know?': 'क्या आप जानते हैं?',
  'Hear Boojho say it': 'बूझो से सुनें',
  'From {course}': '{course} से',
  'Read the lesson →': 'पाठ पढ़ें →',
  'Google sign-in didn’t work. Please try again, or use your mobile number.': 'Google से लॉग इन नहीं हो पाया। कृपया फिर से कोशिश करें, या अपने मोबाइल नंबर से लॉग इन करें।',
  'From the lesson: {title}': 'पाठ से: {title}',
  'Current affairs': 'करंट अफ़ेयर्स',
  '5 updates today': 'आज की 5 ख़बरें',
  'Learn topics': 'विषय सीखें',
  'Guided by Boojho': 'बूझो के साथ',
  'BROWSE TOPICS': 'विषय चुनें',
  'Leaderboard': 'लीडरबोर्ड',
  'Sign up to compete with other learners':
      'दूसरे विद्यार्थियों से मुक़ाबले के लिए साइन अप करें',
  'Finish today’s quiz to get on the board':
      'बोर्ड पर आने के लिए आज का क्विज़ पूरा करें',
  'You’re #{rank} this week · {xp} XP': 'इस हफ़्ते तुम #{rank} पर हो · {xp} XP',

  // ---------- Topics (chips on Home) ----------
  'History': 'इतिहास',
  'Geography': 'भूगोल',
  'Politics': 'राजनीति',
  'Science': 'विज्ञान',
  'Economy': 'अर्थव्यवस्था',
  'Sports': 'खेल',
  'Let’s travel back in time.': 'चलो, समय में पीछे चलते हैं।',
  'Let’s explore the world.': 'चलो, दुनिया की सैर करते हैं।',
  'Let’s see how our country is run.': 'चलो देखें, हमारा देश कैसे चलता है।',
  'Let’s find out how things work.': 'चलो जानें, चीज़ें कैसे काम करती हैं।',
  'Let’s follow the money.': 'चलो, पैसों की कहानी समझें।',
  'Let’s talk about champions.': 'चलो, चैंपियनों की बात करें।',
  'Kings and empires': 'राजा और साम्राज्य',
  'Mountains, rivers, maps': 'पहाड़, नदियाँ, नक्शे',
  'Constitution, Parliament': 'संविधान, संसद',
  'Space, inventions, ISRO': 'अंतरिक्ष, आविष्कार, इसरो',
  'Money, banks, budgets': 'पैसा, बैंक, बजट',
  'Cricket, Olympics': 'क्रिकेट, ओलंपिक',

  // ---------- Levels, quiz labels and classes ----------
  'Beginner': 'शुरुआती',
  'Intermediate': 'मध्यम',
  'Exam ready': 'परीक्षा के लिए तैयार',
  'Basics': 'बुनियादी',
  'Foundation': 'फ़ाउंडेशन',
  'Exam prep': 'परीक्षा तैयारी',
  'Class 5': 'कक्षा 5',
  'Class 6': 'कक्षा 6',
  'Class 7': 'कक्षा 7',
  'Class 8': 'कक्षा 8',
  'Class 9': 'कक्षा 9',
  'Class 10': 'कक्षा 10',
  'Class 11': 'कक्षा 11',
  'Class 12': 'कक्षा 12',
  'College': 'कॉलेज',
  'Preparing for exams': 'परीक्षा की तैयारी',
  'Not a student': 'विद्यार्थी नहीं',

  // ---------- Profile ----------
  'Your class': 'तुम्हारी कक्षा',
  'Got it, {cls}. I’ve set your level to {level}.':
      'ठीक है, {cls}। मैंने तुम्हारा लेवल {level} कर दिया है।',
  'Your level': 'तुम्हारा लेवल',
  'Level {n} · {name}': 'लेवल {n} · {name}',
  'Daily goal': 'रोज़ का लक्ष्य',
  '{n} questions a day': 'रोज़ {n} सवाल',
  'Language': 'भाषा',
  'Joined {month} {year}': '{month} {year} में जुड़े',
  'Day streak': 'दिन की स्ट्रीक',
  'Total XP': 'कुल XP',
  'Level {n}': 'लेवल {n}',
  'Progress to Level {n}': 'लेवल {n} की ओर',
  'Today’s quiz: done ✓': 'आज का क्विज़: पूरा ✓',
  'Today’s quiz: not done yet': 'आज का क्विज़: अभी बाक़ी है',
  'STUDY SETTINGS': 'पढ़ाई की सेटिंग',
  'Class': 'कक्षा',
  'Not set': 'चुना नहीं',
  'Level': 'लेवल',
  '{n} questions': '{n} सवाल',
  'LESSONS': 'पाठ',
  '1 lesson done': '1 पाठ पूरा',
  '{n} lessons done': '{n} पाठ पूरे',
  'No saved lessons yet. Tap 🔖 on a lesson to save it.':
      'अभी कोई पाठ सेव नहीं है। किसी पाठ पर 🔖 छूकर उसे सेव करें।',
  'See your rank': 'अपनी रैंक देखें',
  'Approve news': 'समाचार चुनें',
  'Pick today’s stories': 'आज की ख़बरें चुनें',
  'BADGES · {n} OF {total}': 'बैज · {total} में से {n}',
  'Log out': 'लॉग आउट',
  'OK': 'ठीक है',

  // ---------- Months ----------
  'Jan': 'जनवरी',
  'Feb': 'फ़रवरी',
  'Mar': 'मार्च',
  'Apr': 'अप्रैल',
  'May': 'मई',
  'Jun': 'जून',
  'Jul': 'जुलाई',
  'Aug': 'अगस्त',
  'Sep': 'सितंबर',
  'Oct': 'अक्टूबर',
  'Nov': 'नवंबर',
  'Dec': 'दिसंबर',

  // ---------- Quiz ----------
  'Question {n} of {total}': 'सवाल {n} / {total}',
  'BOOJHO SAYS': 'बूझो कहता है',
  'BOOJHO EXPLAINS': 'बूझो समझाता है',
  'Take your time. Tap the answer you think is right.':
      'आराम से सोचो। जो जवाब सही लगे, उसे छुओ।',
  'Correct!': 'सही!',
  'Correct': 'सही',
  'Your answer': 'तुम्हारा जवाब',
  'Not quite. The answer is {answer}.': 'थोड़ा चूक गए। सही जवाब है {answer}।',
  'Next question': 'अगला सवाल',
  'See my score': 'मेरा स्कोर देखें',
  'Leave quiz': 'क्विज़ छोड़ें',
  'Leave the quiz?': 'क्विज़ छोड़ना है?',
  'Your answers in this quiz won’t be saved.':
      'इस क्विज़ के तुम्हारे जवाब सेव नहीं होंगे।',
  'Keep going': 'जारी रखें',
  'Leave': 'छोड़ें',
  'Hear Boojho again': 'बूझो को फिर सुनें',
  '🔥 {n} in a row!': '🔥 लगातार {n} सही!',
  'Shabash!': 'शाबाश!',
  'Brilliant!': 'कमाल!',
  'Super!': 'बहुत बढ़िया!',
  'Well done!': 'शाबाश, बहुत अच्छे!',
  'You got it!': 'बिल्कुल सही!',
  'Wah!': 'वाह!',

  // ---------- Results ----------
  'Lesson complete!': 'पाठ पूरा!',
  '{n}-day streak!': '{n} दिन की स्ट्रीक!',
  'Ready for the next lesson?': 'अगले पाठ के लिए तैयार?',
  'Come back tomorrow to keep the flame burning.':
      'लौ जलाए रखने के लिए कल फिर आना।',
  'Perfect score!': 'पूरे अंक!',
  'Good effort!': 'अच्छी कोशिश!',
  'Every mistake is a lesson.': 'हर ग़लती एक सीख है।',
  'You answered {n} of {total} correctly.':
      'तुमने {total} में से {n} सवाल सही किए।',
  'You answered {n} of {total} correctly':
      'तुमने {total} में से {n} सवाल सही किए',
  'XP earned': 'मिले XP',
  'Accuracy': 'सटीकता',
  'Continue': 'आगे बढ़ें',
  'Review my answers': 'मेरे जवाब देखें',
  'Your answers': 'तुम्हारे जवाब',
  'You said: {answer}': 'तुमने कहा: {answer}',
  'Right answer: {answer}': 'सही जवाब: {answer}',
  'THIS WEEK’S LEADERBOARD': 'इस हफ़्ते का लीडरबोर्ड',
  'You moved up 1 place! 🎉': 'तुम 1 स्थान ऊपर आए! 🎉',
  'You moved up {n} places! 🎉': 'तुम {n} स्थान ऊपर आए! 🎉',
  'You’re #{rank} this week. Keep going!':
      'इस हफ़्ते तुम #{rank} पर हो। लगे रहो!',
  'See full leaderboard →': 'पूरा लीडरबोर्ड देखें →',

  // ---------- Speed round ----------
  '⚡ SPEED ROUND': '⚡ स्पीड राउंड',
  'As many as you can in 60 seconds': '60 सेकंड में जितने हो सकें',
  'Leave speed round': 'स्पीड राउंड छोड़ें',
  'Ready? Go!': 'तैयार? शुरू!',
  'Go!': 'शुरू!',
  'Time’s up!': 'समय ख़त्म!',
  'Time’s up! You got {n} right.': 'समय ख़त्म! तुम्हारे {n} जवाब सही रहे।',
  'That’s a new best!': 'यह तुम्हारा नया रिकॉर्ड है!',
  'Try again to beat your best!': 'अपना रिकॉर्ड तोड़ने के लिए फिर खेलो!',
  'New best! 🎉': 'नया रिकॉर्ड! 🎉',
  'right answer': 'सही जवाब',
  'right answers': 'सही जवाब',
  'Answered': 'जवाब दिए',
  'Best in a row': 'लगातार सबसे ज़्यादा',
  'Your best: {n}': 'तुम्हारा बेस्ट: {n}',
  'A new best score! You’re getting faster every day.':
      'नया सबसे अच्छा स्कोर! तुम हर दिन तेज़ हो रहे हो।',
  'Warm-up done! Try again: speed comes with practice.':
      'अभ्यास हो गया! फिर कोशिश करो: रफ़्तार अभ्यास से आती है।',
  'Well played! Your best is {n}. Can you beat it?':
      'बढ़िया खेले! तुम्हारा बेस्ट {n} है। क्या उसे तोड़ सकते हो?',
  'Speed rounds are practice: no XP, just fun.':
      'स्पीड राउंड अभ्यास के लिए है: कोई XP नहीं, बस मज़ा।',
  'Play again': 'फिर खेलें',
  'Done': 'हो गया',

  // ---------- Map game ----------
  'Map game': 'नक्शा खेल',
  'Tap the right state · your best: {n}':
      'सही राज्य पर टैप करो · तुम्हारा बेस्ट: {n}',
  'Find states on India’s map': 'भारत के नक्शे पर राज्य खोजो',
  'Leave map game': 'नक्शा खेल से बाहर निकलें',
  'Right!': 'सही!',
  'That’s {state}.': 'यह {state} है।',
  'Play again for new states!': 'नए राज्यों के लिए फिर खेलो!',
  'Pinch to zoom in on small states.':
      'छोटे राज्यों के लिए दो उँगलियों से ज़ूम करो।',
  'A new best! You know India’s map really well. 🗺️':
      'नया रिकॉर्ड! तुम भारत का नक्शा बहुत अच्छे से जानते हो। 🗺️',
  '{n} of {total} found': '{total} में से {n} खोजे',
  'The map game is practice: no XP, just fun.':
      'नक्शा खेल अभ्यास है: कोई XP नहीं, बस मज़ा।',
  // ---------- On this day ----------
  'On this day': 'आज के दिन',
  '📅 ON THIS DAY': '📅 आज के दिन',
  '📅 COMING UP': '📅 आने वाला दिन',
  'Guess the year →': 'साल पहचानो →',
  'IN WHICH YEAR DID THIS HAPPEN?': 'यह किस साल हुआ था?',
  'Yes! It was {year}.': 'हाँ! यह {year} में हुआ था।',
  'It was {year}.': 'यह {year} में हुआ था।',
  'That is {n} years ago.': 'यानी {n} साल पहले।',
  'MORE IN {month}': '{month} में और',
  // ---------- Quiz mix ----------
  'Quiz mix': 'मिक्स क्विज़',
  'True/false, timelines, pairs · best: {n}':
      'सही/ग़लत, क्रम, जोड़े · बेस्ट: {n}',
  'True or false, timelines, match the pairs':
      'सही या ग़लत, घटनाओं का क्रम, जोड़े मिलाओ',
  'Leave Quiz mix': 'मिक्स क्विज़ से बाहर निकलें',
  '{n} of {total}': '{n} / {total}',
  'TRUE OR FALSE?': 'सही या ग़लत?',
  'PUT IN ORDER': 'सही क्रम में लगाओ',
  'MATCH THE PAIRS': 'जोड़े मिलाओ',
  'Perfect! Full marks!': 'शानदार! पूरे अंक!',
  'You got {n} points. Look at the right answers!':
      'तुम्हें {n} अंक मिले। सही जवाब देखो!',
  'Next': 'आगे',
  'Play again for a new mix!': 'नए मिक्स के लिए फिर खेलो!',
  'A new best! You are on fire. 🔥': 'नया रिकॉर्ड! तुम तो छा गए। 🔥',
  'Quiz mix is practice: no XP, just fun.':
      'मिक्स क्विज़ अभ्यास है: कोई XP नहीं, बस मज़ा।',
  '✅ True': '✅ सही',
  '❌ False': '❌ ग़लत',
  'Correct! +10': 'बिल्कुल सही! +10',
  'Not this time': 'इस बार नहीं',
  'The years show the right order.': 'साल देखकर सही क्रम समझो।',
  'Tap the events from OLDEST to NEWEST.':
      'घटनाओं को सबसे पुरानी से सबसे नई तक टैप करो।',
  'Check my order': 'मेरा क्रम जाँचो',
  'All matched! Mistakes: {n}': 'सब मिल गए! ग़लतियाँ: {n}',
  'Tap one on the left, then its partner on the right.':
      'बाईं ओर एक चुनो, फिर दाईं ओर उसका जोड़ीदार।',
  // ---------- Who am I? ----------
  'Who am I?': 'मैं कौन हूँ?',
  'WHO AM I?': 'मैं कौन हूँ?',
  'Guess from clues · your best: {n}':
      'सुराग़ों से पहचानो · तुम्हारा बेस्ट: {n}',
  'Guess the person or place from clues': 'सुराग़ों से व्यक्ति या जगह पहचानो',
  'Leave Who am I?': 'मैं कौन हूँ? से बाहर निकलें',
  'Puzzle {n} of {total}': 'पहेली {n} / {total}',
  'Show next clue (−10 points)': 'अगला सुराग़ दिखाओ (−10 अंक)',
  'Worth {n}': '{n} अंक',
  '🔒 Clue {n}': '🔒 सुराग़ {n}',
  'Yes! I am {answer}. +{n} points!': 'हाँ! मैं {answer} हूँ। +{n} अंक!',
  'Not quite! I am {answer}.': 'नहीं! मैं {answer} हूँ।',
  'Next puzzle': 'अगली पहेली',
  'Up to {n} points in this round': 'इस राउंड में {n} अंक तक',
  'You scored {n} points!': 'तुमने {n} अंक बनाए!',
  'Play again for new puzzles!': 'नई पहेलियों के लिए फिर खेलो!',
  'A new best! You are a real detective. 🕵️':
      'नया रिकॉर्ड! तुम सच्चे जासूस हो। 🕵️',
  'These were tricky! Play again: every round has new puzzles.':
      'ये मुश्किल थीं! फिर खेलो: हर राउंड में नई पहेलियाँ हैं।',
  'Round complete!': 'राउंड पूरा!',
  'of {n} points': '{n} अंकों में से',
  '{n} of {total} guessed right': '{total} में से {n} सही पहचाने',
  'Who am I? is practice: no XP, just fun.':
      'मैं कौन हूँ? अभ्यास है: कोई XP नहीं, बस मज़ा।',

  // ---------- Library and courses ----------
  'Library': 'लाइब्रेरी',
  'Search topics, e.g. Mauryan': 'विषय खोजें, जैसे Mauryan',
  'Clear search': 'खोज साफ़ करें',
  'By class': 'कक्षा के अनुसार',
  'For {cls}': '{cls} के लिए',
  'Explore more': 'और जानें',
  'BY CLASS': 'कक्षा के अनुसार',
  'OTHER CLASSES': 'दूसरी कक्षाएँ',
  'General Knowledge': 'सामान्य ज्ञान',
  'Bharat Ko Jano': 'भारत को जानो',
  '{cls} lessons are on their way! Meanwhile, tap “Explore more” to read '
          'about anything you like.':
      '{cls} के पाठ जल्द आ रहे हैं! तब तक “और जानें” छूकर अपनी पसंद का कुछ '
      'भी पढ़ो।',
  'Nothing found for “{word}” yet. Try another word, or ask Boojho!':
      '“{word}” के लिए अभी कुछ नहीं मिला। कोई और शब्द आज़माओ, या बूझो से पूछो!',
  '1 LESSON': '1 पाठ',
  '{n} LESSONS': '{n} पाठ',
  '1 lesson': '1 पाठ',
  '{n} lessons': '{n} पाठ',
  '{n} of {total} done': '{total} में से {n} पूरे',
  '{n} of {total} lessons done': '{total} में से {n} पाठ पूरे',
  'Read again from the start': 'शुरू से फिर पढ़ें',
  'Start': 'शुरू करें',
  'Continue: {title}': 'आगे पढ़ें: {title}',
  'Best score {n}/{total}': 'सबसे अच्छा स्कोर {n}/{total}',

  // ---------- Lesson ----------
  'Lesson {n} of {total}': 'पाठ {n} / {total}',
  'Crisp': 'संक्षेप',
  'Full read': 'पूरा पाठ',
  'Showing the crisp version': 'संक्षिप्त रूप दिख रहा है',
  'Showing the full read': 'पूरा पाठ दिख रहा है',
  'KEY POINTS': 'मुख्य बातें',
  'Remember:': 'याद रखो:',
  'Read first': 'पहले पढ़ो',
  'Choose your picture': 'अपनी तस्वीर चुनो',
  'Choose from gallery': 'गैलरी से चुनें',
  'Take a photo': 'फ़ोटो खींचें',
  "Couldn't open the photo. Please try again.":
      'फ़ोटो नहीं खुल पाई। कृपया फिर से कोशिश करें।',
  'That photo is too big. Please pick a smaller one.':
      'यह फ़ोटो बहुत बड़ी है। कृपया छोटी फ़ोटो चुनें।',
  "Couldn't save the photo. Please try again.":
      'फ़ोटो सेव नहीं हो पाई। कृपया फिर से कोशिश करें।',
  'Use my initial': 'मेरे नाम का पहला अक्षर',
  'Cancel': 'रद्द करें',
  'Save': 'सेव करें',
  'Your bio': 'आपके बारे में',
  'A line about you, e.g. “Preparing for UPSC 2027”':
      'अपने बारे में एक पंक्ति, जैसे “UPSC 2027 की तैयारी”',
  '+ Add a short bio': '+ अपने बारे में लिखो',
  'Test mode: this app was built without env.json, so accounts are NOT saved. Build it with --dart-define-from-file=env.json.': 'टेस्ट मोड: यह ऐप env.json के बिना बना है, इसलिए खाते सेव नहीं होते। इसे --dart-define-from-file=env.json के साथ बनाएँ।',
  'Point {n}.': 'बिंदु {n}।',
  'Listen to Boojho': 'बूझो से सुनें',
  'Stop': 'रोकें',
  'Save lesson': 'पाठ सेव करें',
  'Unsave lesson': 'सेव से हटाएँ',
  'Sign up to save lessons.': 'पाठ सेव करने के लिए साइन अप करें।',
  'Lesson saved': 'पाठ सेव हो गया',
  'Lesson removed from saved': 'पाठ सेव से हटा दिया',
  '✓ Done · best {n}/{total}': '✓ पूरा · सबसे अच्छा {n}/{total}',
  'Take the {n}-question quiz': '{n} सवालों का क्विज़ दें',
  'Next lesson': 'अगला पाठ',
  'Finish': 'पूरा करें',
  'Up next': 'आगे',
  'Lesson done!': 'पाठ पूरा!',
  'You earned {n} XP.': 'तुम्हें {n} XP मिले।',
  'Next up: {title}.': 'अगला पाठ: {title}।',
  'You finished all {n} lessons.': 'तुमने सारे {n} पाठ पूरे कर लिए।',
  'Amazing work!': 'शानदार काम!',

  // ---------- Features ----------
  'Let me show you around. Here are five reasons to open JaKnow today.': 'चलो, मैं तुम्हें सब दिखाता हूँ। JaKnow रोज़ खोलने की ये रहीं पाँच वजहें।',
  'Everything you need to know, every day': 'जो जानना ज़रूरी है, रोज़',
  'BOOJHO IS EXPLAINING': 'बूझो समझा रहा है',
  'Daily streaks': 'रोज़ की स्ट्रीक',
  'Answer a few questions each day and watch your flame grow.':
      'रोज़ कुछ सवालों के जवाब दो और अपनी लौ बढ़ती देखो।',
  'Quizzes that level up': 'लेवल बढ़ाते क्विज़',
  'Questions start easy and rise to a standard exam level.':
      'सवाल आसान से शुरू होकर परीक्षा के स्तर तक पहुँचते हैं।',
  'Five key updates a day, explained in simple words.':
      'रोज़ पाँच ज़रूरी ख़बरें, आसान शब्दों में।',
  'Learn by topic': 'विषय से सीखें',
  'History, geography, politics and more in short lessons.':
      'इतिहास, भूगोल, राजनीति और बहुत कुछ, छोटे-छोटे पाठों में।',
  'Boojho, your AI guide': 'बूझो, तुम्हारा AI साथी',
  'Ask anything, get hints and clear explanations.':
      'कुछ भी पूछो, संकेत और साफ़ समझ पाओ।',
  'Hear Boojho': 'बूझो को सुनें',
  'Stop Boojho': 'बूझो को रोकें',
  'Get started': 'शुरू करें',
  'Back': 'वापस',

  // ---------- Sign up and log in ----------
  'Namaste! Let’s start your first streak.':
      'नमस्ते! चलो तुम्हारी पहली स्ट्रीक शुरू करें।',
  'Create your account': 'अपना खाता बनाएँ',
  'Quizzes, current affairs and lessons, all in one daily habit.':
      'क्विज़, करंट अफ़ेयर्स और पाठ, सब एक रोज़ की आदत में।',
  'Your name': 'तुम्हारा नाम',
  'Full name': 'पूरा नाम',
  'Mobile number': 'मोबाइल नंबर',
  '10-digit number': '10 अंकों का नंबर',
  'Password': 'पासवर्ड',
  '6-digit password': '6 अंकों का पासवर्ड',
  'Show password': 'पासवर्ड दिखाएँ',
  'Hide password': 'पासवर्ड छिपाएँ',
  'Please enter your name': 'कृपया अपना नाम लिखें',
  'Enter a valid 10-digit mobile number': 'सही 10 अंकों का मोबाइल नंबर लिखें',
  'Enter your 10-digit mobile number': 'अपना 10 अंकों का मोबाइल नंबर लिखें',
  'Password must be exactly 6 digits': 'पासवर्ड ठीक 6 अंकों का होना चाहिए',
  'I agree to the ': 'मैं इनसे सहमत हूँ: ',
  'Terms': 'शर्तें',
  ' and ': ' और ',
  'Privacy Policy': 'गोपनीयता नीति',
  'Please agree to the Terms and Privacy Policy':
      'कृपया शर्तों और गोपनीयता नीति से सहमति दें',
  'The Terms page': 'शर्तों वाला पेज',
  'The Privacy Policy page': 'गोपनीयता नीति वाला पेज',
  '{what} is coming soon!': '{what} जल्द आ रहा है!',
  'Sign up': 'साइन अप',
  'Continue with Google': 'Google से जारी रखें',
  'or': 'या',
  'Already have an account?': 'पहले से खाता है?',
  'Log in': 'लॉग इन',
  'Welcome back! Log in to keep your streak going.':
      'फिर से स्वागत है! अपनी स्ट्रीक जारी रखने के लिए लॉग इन करें।',
  'Use the mobile number and password you signed up with.':
      'वही मोबाइल नंबर और पासवर्ड डालें जिनसे साइन अप किया था।',
  'New to JaKnow?': 'JaKnow पर नए हो?',

  // ---------- Class and level ----------
  'Step {n} of {total}': 'चरण {n} / {total}',
  'Which class are you in?': 'तुम किस कक्षा में हो?',
  'Which class are you in? I’ll pick questions that suit you.':
      'तुम किस कक्षा में हो? मैं तुम्हारे लिए सही सवाल चुनूँगा।',
  'Learning for fun is the best! I suggest {level}.':
      'मज़े के लिए सीखना सबसे अच्छा है! मेरी सलाह है {level}।',
  'Exam time! I suggest the {level} level.':
      'परीक्षा का समय! मेरी सलाह है {level} लेवल।',
  '{cls}! I suggest the {level} level for you.':
      '{cls}! तुम्हारे लिए मेरी सलाह है {level} लेवल।',
  'Pick your starting level': 'अपना शुरुआती लेवल चुनें',
  'Where shall we start? I’ll raise the level as you improve.':
      'कहाँ से शुरू करें? जैसे-जैसे तुम सुधरोगे, मैं लेवल बढ़ाता जाऊँगा।',
  'For {cls}, I suggest {level}. I’ll raise the level as you improve.':
      '{cls} के लिए मेरी सलाह है {level}। जैसे-जैसे तुम सुधरोगे, मैं लेवल '
      'बढ़ाता जाऊँगा।',
  'For you': 'तुम्हारे लिए',
  'Basic GK and simple facts. Class 6 to 8 level.':
      'बुनियादी सामान्य ज्ञान और आसान तथ्य। कक्षा 6 से 8 का स्तर।',
  'General awareness. Class 9 to 12 level.':
      'सामान्य जानकारी। कक्षा 9 से 12 का स्तर।',
  'Competitive-exam style questions.': 'प्रतियोगी परीक्षा जैसे सवाल।',
  'Great choice! We’ll start with the basics and build up.':
      'बढ़िया चुनाव! हम बुनियाद से शुरू करके आगे बढ़ेंगे।',
  'Nice! Class 9 to 12 questions coming up.':
      'बढ़िया! कक्षा 9 से 12 के सवाल आ रहे हैं।',
  'Ambitious! Let’s get you ready for competitive exams.':
      'बड़ा लक्ष्य! चलो तुम्हें प्रतियोगी परीक्षाओं के लिए तैयार करें।',
  'DAILY GOAL': 'रोज़ का लक्ष्य',
  '5 questions a day. Nice and easy!': 'रोज़ 5 सवाल। आसान और बढ़िया!',
  '10 a day. That’s a great pace!': 'रोज़ 10। बहुत अच्छी रफ़्तार!',
  '15 a day? Wow, you really mean business!':
      'रोज़ 15? वाह, तुम तो सच में मेहनती हो!',

  // ---------- News ----------
  'Yesterday': 'कल',
  'This week': 'इस हफ़्ते',
  'Saved': 'सेव किए',
  'National': 'राष्ट्रीय',
  'World': 'दुनिया',
  'Here are today’s {n} stories. Tap one to read it, or tap the speaker and '
          'I’ll read the headlines.':
      'ये रहीं आज की {n} ख़बरें। किसी एक को छूकर पढ़ो, या स्पीकर छुओ और मैं '
      'सुर्ख़ियाँ पढ़ूँगा।',
  'Here are the latest {n} stories. Tap one to read it, or tap the speaker '
          'and I’ll read the headlines.':
      'ये रहीं ताज़ा {n} ख़बरें। किसी एक को छूकर पढ़ो, या स्पीकर छुओ और मैं '
      'सुर्ख़ियाँ पढ़ूँगा।',
  'Story {n}, {category}.': 'ख़बर {n}, {category}।',
  'Today’s stories aren’t ready yet. Here are the latest, from {day}.':
      'आज की ख़बरें अभी तैयार नहीं हैं। ये रहीं {day} की ताज़ा ख़बरें।',
  'No stories were picked for yesterday. Have a look at This week.':
      'कल के लिए कोई ख़बर नहीं चुनी गई। “इस हफ़्ते” देखें।',
  'Hear the headlines': 'सुर्ख़ियाँ सुनें',
  '{n} of {total} read': '{total} में से {n} पढ़ीं',
  '{n} min read': '{n} मिनट में पढ़ें',
  'In simple words:': 'आसान शब्दों में:',
  'Stories you save will show up here. Open a story and tap 🔖 to save it.':
      'जो ख़बरें तुम सेव करोगे, वे यहाँ दिखेंगी। कोई ख़बर खोलो और सेव करने '
      'के लिए 🔖 छुओ।',
  'Stories from {tab} will show up here once JaKnow gets its daily news.':
      'जैसे ही JaKnow को रोज़ की ख़बरें मिलेंगी, {tab} की ख़बरें यहाँ दिखेंगी।',
  'Sign up or log in to save stories and find them here.':
      'ख़बरें सेव करके यहाँ पाने के लिए साइन अप या लॉग इन करें।',
  'Read story': 'ख़बर पढ़ें',
  'Listen': 'सुनें',
  'Quiz me': 'मुझसे पूछो',
  'Quiz me on this': 'इस पर मुझसे सवाल पूछो',
  'Save story': 'ख़बर सेव करें',
  'Remove from Saved': 'सेव से हटाएँ',
  'Read full story': 'पूरी ख़बर पढ़ें',
  'Read full story on {source}': '{source} पर पूरी ख़बर पढ़ें',
  'Couldn’t open the story.': 'ख़बर नहीं खुल सकी।',
  'Couldn’t open the story. Try again later.':
      'ख़बर नहीं खुल सकी। थोड़ी देर बाद फिर कोशिश करें।',
  'QUICK QUESTION': 'छोटा सा सवाल',
  'Read it first': 'पहले इसे पढ़ें',
  'Sample stories from 2023–24. Real daily news will show here once it’s '
          'approved.':
      '2023–24 की नमूना ख़बरें। रोज़ की असली ख़बरें यहाँ जल्द दिखेंगी।',
  'Try again': 'फिर कोशिश करें',

  // ---------- Boojho chat ----------
  'Your AI guide': 'तुम्हारा AI साथी',
  'Namaste! Ask me anything: history, geography, current affairs. What are '
          'you curious about?':
      'नमस्ते! मुझसे कुछ भी पूछो: इतिहास, भूगोल, करंट अफ़ेयर्स। तुम क्या '
      'जानना चाहते हो?',
  'Explain simply': 'आसान भाषा में समझाओ',
  'Tell me more': 'और बताओ',
  'Ask me a question first, then I can explain it simply!':
      'पहले मुझसे कोई सवाल पूछो, फिर मैं उसे आसान भाषा में समझाऊँगा!',
  'Ask me a question first, then I can tell you more!':
      'पहले मुझसे कोई सवाल पूछो, फिर मैं और बताऊँगा!',
  'Talking to Boojho': 'बूझो से बोलकर बात करना',
  'Speak to Boojho': 'बूझो से बोलें',
  'Send': 'भेजें',

  // ---------- Leaderboard and Approve news ----------
  'All time': 'अब तक',
  'Sign up to join the leaderboard and see how you rank against other '
          'learners.':
      'लीडरबोर्ड में शामिल होने और दूसरों के मुक़ाबले अपनी रैंक देखने के लिए '
      'साइन अप करें।',
  'Couldn’t load the leaderboard.': 'लीडरबोर्ड लोड नहीं हो सका।',
  'No XP yet this week. Finish today’s quiz to get on the board!':
      'इस हफ़्ते अभी कोई XP नहीं। बोर्ड पर आने के लिए आज का क्विज़ पूरा करो!',
  'No XP yet. Finish a quiz to get on the board!':
      'अभी कोई XP नहीं। बोर्ड पर आने के लिए एक क्विज़ पूरा करो!',
  '{name} (you)': '{name} (तुम)',
  '{n} XP': '{n} XP',
  'No stories collected yet today. New ones come in every morning at 6:37 am.':
      'आज अभी कोई ख़बर नहीं आई। नई ख़बरें हर सुबह 6:37 बजे आती हैं।',
  'Tap a story to show it in the app. The first one you pick is the top '
          'story. About {n} a day is best.':
      'किसी ख़बर को ऐप में दिखाने के लिए उसे छुओ। पहली चुनी गई ख़बर सबसे ऊपर '
      'दिखेगी। रोज़ लगभग {n} ख़बरें सबसे अच्छी हैं।',
  '{n} of {total} picked': '{total} में से {n} चुनीं',

  // ---------- Boojho's chat replies ----------
  'Hmm, I don’t know that one yet. Right now I can answer questions about '
          'our lessons, today’s quiz, the news stories and some famous GK '
          'facts. Soon I’ll be able to answer much more!':
      'हम्म, यह मुझे अभी नहीं पता। अभी मैं हमारे पाठों, आज के क्विज़, ख़बरों '
      'और कुछ मशहूर सामान्य ज्ञान की बातों के बारे में बता सकता हूँ। जल्द ही '
      'मैं और भी बहुत कुछ बता पाऊँगा!',
  'Namaste! What would you like to learn today?':
      'नमस्ते! आज तुम क्या सीखना चाहोगे?',
  'You’re welcome! Ask me anything else.': 'कोई बात नहीं! कुछ और पूछो।',

  // ---------- Reminders (phone notifications) ----------
  'Boojho misses you! 👋': 'बूझो तुम्हें याद कर रहा है! 👋',
  'You haven’t opened JaKnow for 2 days. Today’s quiz and 5 fresh '
          'current affairs are waiting for you.':
      'तुमने 2 दिन से JaKnow नहीं खोला। आज का क्विज़ और 5 ताज़ा करंट '
      'अफेयर्स तुम्हारा इंतज़ार कर रहे हैं।',
  'Reminders': 'रिमाइंडर',
  'A reminder from Boojho when you miss 2 days':
      'जब तुम 2 दिन न आओ, तो बूझो की ओर से याद दिलाना',
  'Read aloud': 'पढ़कर सुनाओ',
  'Close': 'बंद करो',
  'Take the quiz': 'क्विज़ दो',
  'Tap to continue': 'आगे बढ़ने के लिए टैप करो',
  '📖 STORIES · YOU WERE THERE': '📖 कहानियाँ · तुम वहाँ थे',
  '📖 Watch as a story': '📖 कहानी की तरह देखो',
  'YOUR REPLY': 'तुम्हारा जवाब',
  'Story finished! 🎉': 'कहानी पूरी हुई! 🎉',
  'Real fact · Boojho': 'सच्ची बात · बूझो',
  'Boojho is typing…': 'बूझो लिख रहा है…',
  'typing…': 'लिख रहे हैं…',
  '📚 LEARN THE BACKGROUND': '📚 पृष्ठभूमि समझो',
  'Challenge a friend': 'दोस्त को चुनौती दो',
  'Beat your friends on WhatsApp': 'व्हाट्सऐप पर दोस्तों को हराओ',
  '⚔️ Challenge a friend': '⚔️ दोस्त को चुनौती दो',
  'That code doesn’t look right. Check it and try again.':
      'यह कोड सही नहीं लग रहा। जाँचकर फिर से कोशिश करो।',
  'Your friend got {n} out of {total}. Can you beat them?': 'तुम्हारे दोस्त ने {total} में से {n} सही किए। क्या तुम उन्हें हरा सकते हो?',
  'Now dare a friend to beat you!':
      'अब किसी दोस्त को तुम्हें हराने की चुनौती दो!',
  'You win! 🎉': 'तुम जीत गए! 🎉',
  'Your friend wins this time 😅': 'इस बार तुम्हारा दोस्त जीता 😅',
  'It’s a tie! 🤝': 'बराबरी! 🤝',
  '⚔️ I scored {n}/{total} in {s} seconds in the JaKnow GK challenge! Can you beat me? Open JaKnow → ⚔️ Challenge a friend → “I have a code” and type: {code}': '⚔️ मैंने JaKnow GK चुनौती में {s} सेकंड में {n}/{total} सही किए! क्या तुम मुझे हरा सकते हो? JaKnow खोलो → ⚔️ दोस्त को चुनौती दो → “मेरे पास कोड है” और यह टाइप करो: {code}',
  'I win! 😎': 'मैं जीत गया! 😎',
  'You win! 👏': 'तुम जीत गए! 👏',
  '⚔️ I played your JaKnow challenge: {n}/{total} in {s} seconds (you: {their}/{total} in {theirS} seconds). {result}': '⚔️ मैंने तुम्हारी JaKnow चुनौती खेली: {s} सेकंड में {n}/{total} (तुम: {theirS} सेकंड में {their}/{total})। {result}',
  'Couldn’t open WhatsApp. Copy the code and send it yourself.':
      'व्हाट्सऐप नहीं खुल पाया। कोड कॉपी करके ख़ुद भेजो।',
  'Copied! Paste it in any chat.': 'कॉपी हो गया! किसी भी चैट में पेस्ट करो।',
  'Who knows more GK, you or your friend? Answer {total} quick questions, then dare a friend on WhatsApp to beat your score!': 'किसे ज़्यादा GK आता है, तुम्हें या तुम्हारे दोस्त को? {total} तेज़ सवालों के जवाब दो, फिर व्हाट्सऐप पर दोस्त को अपना स्कोर हराने की चुनौती दो!',
  'Start a challenge': 'चुनौती शुरू करो',
  'Play first, then send it to a friend': 'पहले खेलो, फिर दोस्त को भेजो',
  'I have a code': 'मेरे पास कोड है',
  'A friend sent you a challenge': 'किसी दोस्त ने तुम्हें चुनौती भेजी है',
  'More right answers wins. Same score? The faster one wins.':
      'ज़्यादा सही जवाब वाला जीतता है। स्कोर बराबर? तो जो तेज़ है वह जीतता है।',
  'Type the code your friend sent you.':
      'तुम्हारे दोस्त ने जो कोड भेजा है, उसे टाइप करो।',
  'Play': 'खेलो',
  'Your friend got {n} out of {total} in {s} seconds. You get the same questions. Can you beat them?': 'तुम्हारे दोस्त ने {s} सेकंड में {total} में से {n} सही किए। तुम्हें भी वही सवाल मिलेंगे। क्या तुम उन्हें हरा सकते हो?',
  'Let’s go! ⚔️': 'चलो! ⚔️',
  '{s} s': '{s} से.',
  'You': 'तुम',
  'Your friend': 'तुम्हारा दोस्त',
  'YOUR CHALLENGE CODE': 'तुम्हारा चुनौती कोड',
  'Send on WhatsApp': 'व्हाट्सऐप पर भेजो',
  'Tell your friend on WhatsApp': 'व्हाट्सऐप पर दोस्त को बताओ',
  'Copy the message': 'संदेश कॉपी करो',
  'Start a new challenge': 'नई चुनौती शुरू करो',
  '{s} seconds': '{s} सेकंड',
  'League': 'लीग',
  'My class': 'मेरी कक्षा',
  'Bronze': 'ब्रॉन्ज़',
  'Silver': 'सिल्वर',
  'Gold': 'गोल्ड',
  'Emerald': 'एमरल्ड',
  'Diamond': 'डायमंड',
  '{league} League': '{league} लीग',
  'Last day of the week!': 'हफ़्ते का आख़िरी दिन!',
  '{n} days left this week': 'इस हफ़्ते {n} दिन बाक़ी',
  'Top {n} move up to {league} on Monday.':
      'सोमवार को टॉप {n} {league} में जाएँगे।',
  'You’re in the top league! Stay in the top {n}.':
      'तुम सबसे ऊँची लीग में हो! टॉप {n} में बने रहो।',
  '🎉 You moved up to {league} last week!':
      '🎉 पिछले हफ़्ते तुम {league} में पहुँच गए!',
  'You moved down to {league}. Earn XP to climb back up!':
      'तुम {league} में नीचे आ गए। XP कमाओ और फिर ऊपर चढ़ो!',
  'You stayed in {league} last week.': 'पिछले हफ़्ते तुम {league} में ही रहे।',
  '▲ MOVING UP': '▲ ऊपर जा रहे हैं',
  'SAFE': 'सुरक्षित',
  '▼ MOVING DOWN': '▼ नीचे जा रहे हैं',
  'Choose your class in Profile to see your class board.':
      'अपनी कक्षा का बोर्ड देखने के लिए प्रोफ़ाइल में कक्षा चुनो।',
  'No one in your class has XP yet this week. Finish today’s quiz to get on the board!': 'इस हफ़्ते तुम्हारी कक्षा में अभी किसी के पास XP नहीं है। आज का क्विज़ पूरा करो और बोर्ड पर आओ!',
  '{league} · earn XP to climb!': '{league} · XP कमाओ, ऊपर चढ़ो!',
  '{league} · #{rank} · {xp} XP': '{league} · #{rank} · {xp} XP',
  'Groups': 'ग्रुप',
  'Everyone': 'सभी',
  'Please log in to use groups.': 'ग्रुप इस्तेमाल करने के लिए लॉग इन करो।',
  'Give your group a name of 2 to 40 letters.':
      'अपने ग्रुप को 2 से 40 अक्षरों का नाम दो।',
  'You can be in up to 10 groups. Leave one to join another.': 'तुम ज़्यादा से ज़्यादा 10 ग्रुप में रह सकते हो। नया जोड़ने के लिए एक छोड़ो।',
  'You’ve made 5 groups today. Try again tomorrow.':
      'आज तुम 5 ग्रुप बना चुके हो। कल फिर कोशिश करो।',
  'No group has that code. Check it and try again.':
      'इस कोड का कोई ग्रुप नहीं है। कोड जाँचो और फिर कोशिश करो।',
  'That group is full (200 people).': 'यह ग्रुप भर गया है (200 लोग)।',
  'Something went wrong. Please try again.':
      'कुछ गड़बड़ हो गई। फिर से कोशिश करो।',
  'Make a group': 'ग्रुप बनाओ',
  'e.g. Class 8B, Sharma family, Office quiz club':
      'जैसे कक्षा 8B, शर्मा परिवार, ऑफ़िस क्विज़ क्लब',
  'Make group': 'ग्रुप बनाओ',
  'Group made! Share the code {code} so others can join.':
      'ग्रुप बन गया! कोड {code} भेजो ताकि दूसरे जुड़ सकें।',
  'Join a group': 'ग्रुप से जुड़ो',
  'Type the 6-letter code': '6 अक्षरों का कोड लिखो',
  'Join': 'जुड़ो',
  'You joined {name}! 🎉': 'तुम {name} से जुड़ गए! 🎉',
  'Join my group "{name}" on JaKnow! Open JaKnow → 🏆 Leaderboard → Groups → Join with a code, and type: {code}': 'JaKnow पर मेरे ग्रुप "{name}" से जुड़ो! JaKnow खोलो → 🏆 लीडरबोर्ड → ग्रुप → कोड से जुड़ो, और लिखो: {code}',
  'Invite copied. Paste it in any chat.':
      'न्योता कॉपी हो गया। किसी भी चैट में पेस्ट करो।',
  'Leave {name}?': '{name} छोड़ना है?',
  'You’re the only one in it, so the group will be deleted.':
      'इसमें सिर्फ़ तुम हो, इसलिए ग्रुप मिट जाएगा।',
  'You can join again later with its code.':
      'तुम बाद में इसके कोड से फिर जुड़ सकते हो।',
  'Join with a code': 'कोड से जुड़ो',
  'THIS WEEK': 'इस हफ़्ते',
  'Only you so far. Invite people with the code!':
      'अभी सिर्फ़ तुम हो। कोड भेजकर लोगों को बुलाओ!',
  'Play with your own people': 'अपने लोगों के साथ खेलो',
  'Make a group for your class, school, family, office or friends. Share its code, and everyone in it gets a weekly leaderboard.': 'अपनी कक्षा, स्कूल, परिवार, ऑफ़िस या दोस्तों का ग्रुप बनाओ। उसका कोड भेजो, और ग्रुप के सभी लोगों को हर हफ़्ते का लीडरबोर्ड मिलेगा।',
  '1 member': '1 सदस्य',
  '{n} members': '{n} सदस्य',
  'JOIN CODE': 'जुड़ने का कोड',
  'Invite on WhatsApp': 'WhatsApp पर बुलाओ',
  'Copy the invite': 'न्योता कॉपी करो',
  '🎮 PLAY': '🎮 खेलो',
  'Best: {n}': 'सबसे अच्छा: {n}',
  'Guess from clues': 'सुराग से पहचानो',
  'True/false and more': 'सही/ग़लत और भी बहुत',
  'Find the states': 'राज्य ढूँढो',
  'On WhatsApp': 'WhatsApp पर',
  'NEW': 'नई',
  // Paheli time
  'Paheli time! Let’s see if you can guess these.':
      'पहेली का समय! देखते हैं, तुम इन्हें बूझ पाते हो या नहीं।',
  'Boojh liya! 🎉 It’s {answer}.': 'बूझ लिया! 🎉 जवाब है {answer}।',
  'Almost! The answer is {answer}.': 'लगभग! सही जवाब है {answer}।',
  'You guessed {n} of {total}! {points} points.':
      'तुमने {total} में से {n} बूझीं! {points} अंक।',
  '🧩 Paheli time!': '🧩 पहेली का समय!',
  'Great quiz! Now {n} quick riddles from Boojho. Guess the answer, use a hint if you’re stuck.': 'बढ़िया क्विज़! अब बूझो की {n} छोटी पहेलियाँ। जवाब बूझो, अटक जाओ तो संकेत ले लो।',
  'Let’s go!': 'चलो शुरू करें!',
  'Not now': 'अभी नहीं',
  'Leave Paheli time': 'पहेली का समय छोड़ें',
  'Paheli {n} of {total}': 'पहेली {n} / {total}',
  '💡 Show a hint (−10 points)': '💡 संकेत दिखाओ (−10 अंक)',
  'Next paheli': 'अगली पहेली',
  'See how I did': 'देखो मैंने कैसा किया',
  'Right answer: 20 points, or 10 with the hint':
      'सही जवाब: 20 अंक, संकेत के साथ 10',
  'Paheli champion! 🏆': 'पहेली चैंपियन! 🏆',
  'Pahelis done!': 'पहेलियाँ पूरी!',
  'Want more? I have {n} pahelis about everyday things: home, food, nature…': 'और चाहिए? मेरे पास रोज़ की चीज़ों पर {n} पहेलियाँ हैं: घर, खाना, प्रकृति…',
  'Pahelis are for fun: no XP.': 'पहेलियाँ मज़े के लिए हैं: कोई XP नहीं।',
  '🧩 {n} more pahelis': '🧩 {n} और पहेलियाँ',
  '🔥 Paheli streak: 1 day': '🔥 पहेली स्ट्रीक: 1 दिन',
  '🔥 Paheli streak: {n} days': '🔥 पहेली स्ट्रीक: {n} दिन',
  'Hear it': 'सुनो',
  // News sections
  '🌍 WORLD NEWS': '🌍 विश्व समाचार',
  '🇮🇳 INDIA NEWS': '🇮🇳 भारत समाचार',
  // Paheli strip
  'बूझो तो जानें! Here are some everyday pahelis.':
      'बूझो तो जानें! ये रहीं रोज़ की चीज़ों की पहेलियाँ।',
  'Tap below for 7 new ones!': 'नीचे टैप करो, 7 नई पहेलियों के लिए!',
  'More pahelis': 'और पहेलियाँ',
  'Everyday riddles': 'रोज़ की पहेलियाँ',
  // Boojho AI
  'I can’t think that through right now. Please try again in a little while!':
      'अभी मैं इस पर सोच नहीं पा रहा। थोड़ी देर बाद फिर से पूछना!',
  // Boojho's voice setting
  'Boojho talks by himself': 'बूझो ख़ुद बोले',
  'He speaks when screens open and after answers':
      'स्क्रीन खुलने पर और जवाब के बाद बोलता है',
  'He only speaks when you tap 🔊 or his face':
      'सिर्फ़ तब बोलेगा जब तुम 🔊 या उसके चेहरे पर टैप करो',
  'Boojho’s voice': 'बूझो की आवाज़',
  'Automatic': 'अपने-आप',
  'Your pick': 'आपकी पसंद',
  'Hi! I’m Boojho. Let’s learn something new today!':
      'नमस्ते! मैं बूझो हूँ। चलो कुछ नया सीखें!',
  'Tap a voice to hear it. The one you tap is kept.':
      'आवाज़ सुनने के लिए उस पर टैप करें। जिस पर टैप करेंगे, वही रहेगी।',
  'JaKnow picks the clearest voice': 'जाKnow सबसे साफ़ आवाज़ चुनता है',
  'This phone has no other voices to choose.':
      'इस फ़ोन में चुनने के लिए और आवाज़ें नहीं हैं।',
  'Tip: add more voices in your phone’s Settings → Text-to-speech.':
      'सुझाव: फ़ोन की सेटिंग → टेक्स्ट-टू-स्पीच में और आवाज़ें जोड़ें।',
  'Voice {n}': 'आवाज़ {n}',
  'Indian English': 'भारतीय अंग्रेज़ी',
  'British English': 'ब्रिटिश अंग्रेज़ी',
  'American English': 'अमेरिकी अंग्रेज़ी',
  'Australian English': 'ऑस्ट्रेलियाई अंग्रेज़ी',
  'Hindi': 'हिन्दी',
  'natural, needs internet': 'असली जैसी, इंटरनेट चाहिए',
  'natural': 'असली जैसी',
  'male': 'पुरुष',
  'female': 'महिला',
  'Boojho can’t hear you. Please allow the microphone for JaKnow in your phone’s settings.': 'बूझो आपको सुन नहीं पा रहा। फ़ोन की सेटिंग में जाKnow के लिए माइक्रोफ़ोन की अनुमति दें।',
  'I didn’t hear anything. Tap 🎤 and try again.':
      'मुझे कुछ सुनाई नहीं दिया। 🎤 दबाकर फिर से बोलें।',
  'Listening… ask your question': 'सुन रहा हूँ… अपना सवाल पूछो',
  'Stop listening': 'सुनना बंद करें',
  'Last updated: {date}': 'अंतिम बदलाव: {date}',
  'Terms of Use': 'उपयोग की शर्तें',
  'My mistakes': 'मेरी ग़लतियाँ',
  '1 to fix': '1 सुधारनी है',
  '{n} to fix': '{n} सुधारनी हैं',
  'Mistakes practised!': 'ग़लतियों का अभ्यास हो गया!',
  'All your mistakes are fixed. Shabash!':
      'तुम्हारी सारी ग़लतियाँ सुधर गईं। शाबाश!',
  'Dark mode': 'डार्क मोड',
  '📱 Same as phone': '📱 फ़ोन जैसा',
  '☀️ Light': '☀️ हल्का',
  '🌙 Dark': '🌙 गहरा',
  '🔥 1 day streak': '🔥 1 दिन की स्ट्रीक',
  '🔥 {n} day streak': '🔥 {n} दिन की स्ट्रीक',
  '🔥 Start your streak today!': '🔥 आज से अपनी स्ट्रीक शुरू करो!',
  '✅ Today’s quiz done': '✅ आज की क्विज़ हो गई',
  'Today’s quiz is waiting!': 'आज की क्विज़ तुम्हारा इंतज़ार कर रही है!',
  '💡 DID YOU KNOW?': '💡 क्या तुम जानते हो?',
  'Delete your account?': 'अपना खाता मिटाना है?',
  'This deletes your account and everything saved with it: your profile and photo, streak, XP, lesson progress, saved lessons and news, league and group places. It can’t be undone.': 'इससे तुम्हारा खाता और उसके साथ सहेजी हर चीज़ मिट जाएगी: प्रोफ़ाइल और फ़ोटो, स्ट्रीक, XP, पाठों की प्रगति, सहेजे पाठ और ख़बरें, लीग और ग्रुप में जगह। यह वापस नहीं हो सकता।',
  'Delete forever': 'हमेशा के लिए मिटाओ',
  'Couldn’t delete your account: {error}':
      'तुम्हारा खाता नहीं मिट सका: {error}',
  'Your account has been deleted.': 'तुम्हारा खाता मिटा दिया गया है।',
  'Deleting…': 'मिटा रहे हैं…',
  'Delete my account': 'मेरा खाता मिटाओ',
};
