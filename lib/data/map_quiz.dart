import 'dart:math' as math;

import '../l10n/language.dart';

String _pick(String en, String hi) => Language.isHindi ? hi : en;

/// What the map game knows about a state or UT.
/// [key] is its name in `india_map.dart`.
class MapPlace {
  const MapPlace(
    this.key,
    this.nameHi, {
    this.capital,
    this.place,
    this.culture,
  });

  final String key;
  final String nameHi;

  /// (English, Hindi)
  final (String, String)? capital;

  /// A famous place there.
  final (String, String)? place;

  /// A dance, festival or other thing it's known for.
  final (String, String)? culture;

  String get name => _pick(key, nameHi);
}

/// One "tap the state" question.
class MapQuestion {
  const MapQuestion(
    this.answer,
    this.askEn,
    this.askHi,
    this.factEn,
    this.factHi,
  );

  final MapPlace answer;
  final String askEn;
  final String askHi;
  final String factEn;
  final String factHi;

  String get ask => _pick(askEn, askHi);
  String get fact => _pick(factEn, factHi);
}

/// Questions a place can give: its name, capital, famous place, culture.
List<MapQuestion> questionsFor(MapPlace p) {
  final capitalFact = p.capital == null
      ? ('', '')
      : (
          ' Its capital is ${p.capital!.$1}.',
          ' इसकी राजधानी ${p.capital!.$2} है।',
        );
  final qs = <MapQuestion>[
    MapQuestion(
      p,
      'Tap ${p.key}',
      '${p.nameHi} पर टैप करो',
      'That’s ${p.key}!${capitalFact.$1}',
      'यह ${p.nameHi} है!${capitalFact.$2}',
    ),
  ];
  // A capital two states share (Chandigarh) would have two right answers.
  final shared =
      mapPlaces.where((o) => o.capital?.$1 == p.capital?.$1).length > 1;
  if (p.capital != null && !shared) {
    qs.add(
      MapQuestion(
        p,
        'Tap the state whose capital is ${p.capital!.$1}',
        'उस राज्य पर टैप करो जिसकी राजधानी ${p.capital!.$2} है',
        '${p.capital!.$1} is the capital of ${p.key}.',
        '${p.capital!.$2} ${p.nameHi} की राजधानी है।',
      ),
    );
  }
  if (p.place != null) {
    qs.add(
      MapQuestion(
        p,
        'Where is ${p.place!.$1}? Tap it',
        '${p.place!.$2} कहाँ है? टैप करो',
        '${p.place!.$1} is in ${p.key}.',
        '${p.place!.$2} ${p.nameHi} में है।',
      ),
    );
  }
  if (p.culture != null) {
    qs.add(
      MapQuestion(
        p,
        'Which state is known for ${p.culture!.$1}? Tap it',
        '${p.culture!.$2} के लिए कौन-सा राज्य जाना जाता है? टैप करो',
        '${p.culture!.$1}: that’s ${p.key}!',
        '${p.culture!.$2}: यह ${p.nameHi} है!',
      ),
    );
  }
  return qs;
}

/// How many questions in one round.
const int mapRoundSize = 10;
const int mapPointsEach = 10;

/// A round: different states, a mix of question kinds.
List<MapQuestion> mapRound([math.Random? random]) {
  final r = random ?? math.Random();
  final places = [...mapPlaces]..shuffle(r);
  return [
    for (final p in places.take(mapRoundSize))
      (questionsFor(p)..shuffle(r)).first,
  ];
}

MapPlace? placeByKey(String key) {
  for (final p in mapPlaces) {
    if (p.key == key) return p;
  }
  return null;
}

/// The states and UTs the game asks about (tiny UTs are on the map but
/// not asked, as they are too small to tap well).
const List<MapPlace> mapPlaces = [
  MapPlace(
    'Andhra Pradesh',
    'आंध्र प्रदेश',
    capital: ('Amaravati', 'अमरावती'),
    place: ('the Tirumala temple at Tirupati', 'तिरुपति का तिरुमला मंदिर'),
    culture: ('the Kuchipudi dance', 'कुचिपुड़ी नृत्य'),
  ),
  MapPlace(
    'Arunachal Pradesh',
    'अरुणाचल प्रदेश',
    capital: ('Itanagar', 'ईटानगर'),
    place: ('Tawang Monastery', 'तवांग मठ'),
    culture: ('seeing India’s first sunrise', 'भारत का पहला सूर्योदय दिखने'),
  ),
  MapPlace(
    'Assam',
    'असम',
    capital: ('Dispur', 'दिसपुर'),
    place: ('Kaziranga National Park', 'काज़ीरंगा राष्ट्रीय उद्यान'),
    culture: ('the Bihu festival', 'बिहू त्योहार'),
  ),
  MapPlace(
    'Bihar',
    'बिहार',
    capital: ('Patna', 'पटना'),
    place: ('the Mahabodhi Temple at Bodh Gaya', 'बोधगया का महाबोधि मंदिर'),
    culture: ('Madhubani painting', 'मधुबनी चित्रकला'),
  ),
  MapPlace(
    'Chhattisgarh',
    'छत्तीसगढ़',
    capital: ('Raipur', 'रायपुर'),
    place: ('Chitrakote Falls', 'चित्रकोट जलप्रपात'),
  ),
  MapPlace(
    'Goa',
    'गोवा',
    capital: ('Panaji', 'पणजी'),
    place: ('the Basilica of Bom Jesus', 'बॉम जीसस बेसिलिका'),
  ),
  MapPlace(
    'Gujarat',
    'गुजरात',
    capital: ('Gandhinagar', 'गांधीनगर'),
    place: (
      'the Gir forest, home of Asiatic lions',
      'एशियाई शेरों का घर, गिर वन',
    ),
    culture: ('the Garba dance', 'गरबा नृत्य'),
  ),
  MapPlace(
    'Haryana',
    'हरियाणा',
    capital: ('Chandigarh', 'चंडीगढ़'),
    place: ('Kurukshetra', 'कुरुक्षेत्र'),
  ),
  MapPlace(
    'Himachal Pradesh',
    'हिमाचल प्रदेश',
    capital: ('Shimla', 'शिमला'),
    place: ('the Kullu valley', 'कुल्लू घाटी'),
    culture: ('the Kullu Dussehra fair', 'कुल्लू दशहरा मेले'),
  ),
  MapPlace(
    'Jharkhand',
    'झारखंड',
    capital: ('Ranchi', 'रांची'),
    place: ('Hundru Falls', 'हुंडरू जलप्रपात'),
    culture: ('the Sarhul festival', 'सरहुल त्योहार'),
  ),
  MapPlace(
    'Karnataka',
    'कर्नाटक',
    capital: ('Bengaluru', 'बेंगलुरु'),
    place: ('the ruins of Hampi', 'हम्पी के खंडहर'),
    culture: ('Yakshagana theatre', 'यक्षगान रंगमंच'),
  ),
  MapPlace(
    'Kerala',
    'केरल',
    capital: ('Thiruvananthapuram', 'तिरुवनंतपुरम'),
    place: ('the backwaters of Alappuzha', 'अलप्पुझा के बैकवाटर'),
    culture: ('Kathakali and the Onam festival', 'कथकली और ओणम त्योहार'),
  ),
  MapPlace(
    'Madhya Pradesh',
    'मध्य प्रदेश',
    capital: ('Bhopal', 'भोपाल'),
    place: ('the Khajuraho temples', 'खजुराहो के मंदिर'),
  ),
  MapPlace(
    'Maharashtra',
    'महाराष्ट्र',
    capital: ('Mumbai', 'मुंबई'),
    place: ('the Ajanta and Ellora caves', 'अजंता और एलोरा की गुफ़ाएँ'),
    culture: ('the Lavani dance', 'लावणी नृत्य'),
  ),
  MapPlace(
    'Manipur',
    'मणिपुर',
    capital: ('Imphal', 'इंफाल'),
    place: ('Loktak Lake', 'लोकटक झील'),
    culture: ('the Manipuri classical dance', 'मणिपुरी शास्त्रीय नृत्य'),
  ),
  MapPlace(
    'Meghalaya',
    'मेघालय',
    capital: ('Shillong', 'शिलांग'),
    place: ('the living root bridges', 'जीवित जड़ों वाले पुल'),
  ),
  MapPlace(
    'Mizoram',
    'मिज़ोरम',
    capital: ('Aizawl', 'आइज़ोल'),
    culture: ('the Cheraw bamboo dance', 'चेराव बाँस नृत्य'),
  ),
  MapPlace(
    'Nagaland',
    'नागालैंड',
    capital: ('Kohima', 'कोहिमा'),
    culture: ('the Hornbill Festival', 'हॉर्नबिल महोत्सव'),
  ),
  MapPlace(
    'Odisha',
    'ओडिशा',
    capital: ('Bhubaneswar', 'भुवनेश्वर'),
    place: ('the Konark Sun Temple', 'कोणार्क सूर्य मंदिर'),
    culture: ('the Odissi dance', 'ओडिसी नृत्य'),
  ),
  MapPlace(
    'Punjab',
    'पंजाब',
    capital: ('Chandigarh', 'चंडीगढ़'),
    place: ('the Golden Temple in Amritsar', 'अमृतसर का स्वर्ण मंदिर'),
    culture: ('the Bhangra dance', 'भांगड़ा नृत्य'),
  ),
  MapPlace(
    'Rajasthan',
    'राजस्थान',
    capital: ('Jaipur', 'जयपुर'),
    place: ('Hawa Mahal', 'हवा महल'),
    culture: ('the Ghoomar dance', 'घूमर नृत्य'),
  ),
  MapPlace(
    'Sikkim',
    'सिक्किम',
    capital: ('Gangtok', 'गंगटोक'),
    place: ('Nathu La pass', 'नाथु ला दर्रा'),
  ),
  MapPlace(
    'Tamil Nadu',
    'तमिलनाडु',
    capital: ('Chennai', 'चेन्नई'),
    place: ('the Meenakshi Temple in Madurai', 'मदुरै का मीनाक्षी मंदिर'),
    culture: ('Bharatanatyam and Pongal', 'भरतनाट्यम और पोंगल'),
  ),
  MapPlace(
    'Telangana',
    'तेलंगाना',
    capital: ('Hyderabad', 'हैदराबाद'),
    place: ('the Charminar', 'चारमीनार'),
    culture: ('the Bathukamma flower festival', 'बतुकम्मा फूलों के त्योहार'),
  ),
  MapPlace(
    'Tripura',
    'त्रिपुरा',
    capital: ('Agartala', 'अगरतला'),
    place: ('Ujjayanta Palace', 'उज्जयंत महल'),
  ),
  MapPlace(
    'Uttar Pradesh',
    'उत्तर प्रदेश',
    capital: ('Lucknow', 'लखनऊ'),
    place: ('the Taj Mahal', 'ताजमहल'),
    culture: ('the Kathak dance', 'कथक नृत्य'),
  ),
  MapPlace(
    'Uttarakhand',
    'उत्तराखंड',
    capital: ('Dehradun', 'देहरादून'),
    place: ('Jim Corbett National Park', 'जिम कॉर्बेट राष्ट्रीय उद्यान'),
  ),
  MapPlace(
    'West Bengal',
    'पश्चिम बंगाल',
    capital: ('Kolkata', 'कोलकाता'),
    place: ('the Sundarbans', 'सुंदरबन'),
    culture: ('Durga Puja', 'दुर्गा पूजा'),
  ),
  MapPlace(
    'Jammu and Kashmir',
    'जम्मू और कश्मीर',
    place: ('Dal Lake', 'डल झील'),
  ),
  MapPlace('Ladakh', 'लद्दाख', place: ('Pangong Lake', 'पैंगोंग झील')),
];
