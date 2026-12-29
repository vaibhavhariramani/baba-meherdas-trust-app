/// All text shown in the app, in Hindi and English.
///
/// Facts come from the trust's own website and printed invitation. Update this
/// file when timings or contact details change.
class T {
  const T(this.hi, this.en);
  final String hi;
  final String en;
  String of(bool hindi) => hindi ? hi : en;
}

const phone = '+919414297309';
const phoneShown = '+91 94142 97309';
const mapsUrl = 'https://www.google.com/maps/search/?api=1&query='
    'Jhulelal+Mandir+Murlipura+Scheme+Jaipur';
const whatsappUrl = 'https://wa.me/919414297309';
const facebookUrl =
    'https://www.facebook.com/Shree-Saint-Baba-Mehardas-Trust-102380798301718';
const instagramUrl = 'https://www.instagram.com/babamehardas/';
const privacyUrl =
    'https://github.com/vaibhavhariramani/baba-meherdas-trust-app/blob/main/PRIVACY.md';

const appName = T('श्री संत बाबा मेहरदास ट्रस्ट', 'Baba Meherdas Trust');
const place = T('मुरलीपुरा, जयपुर', 'Murlipura, Jaipur');
const address = T(
  'ई-526, बैंक कॉलोनी, झूलेलाल मंदिर के पीछे, मुरलीपुरा स्कीम, जयपुर, राजस्थान',
  'E-526, Bank Colony, behind Jhulelal Mandir, Murlipura Scheme, Jaipur, Rajasthan',
);

/// One entry of the daily programme. Times are minutes after midnight, in
/// Indian time.
class Slot {
  const Slot(this.start, this.title, {this.end});
  final int start;
  final int? end;
  final T title;
}

const programme = [
  Slot(6 * 60, T('मंदिर खुलता है', 'Temple opens')),
  Slot(6 * 60, T('गायत्री मंत्र और भजन', 'Gayatri Mantra and bhajan'),
      end: 7 * 60),
  Slot(7 * 60, T('प्रातः आरती', 'Morning aarti')),
  Slot(11 * 60, T('भोजन प्रसादी वितरण', 'Bhojan prasadi (free meals)'),
      end: 13 * 60),
  Slot(14 * 60, T('पट बंद', 'Temple closed for the afternoon'), end: 16 * 60),
  Slot(19 * 60, T('संध्या आरती', 'Evening aarti')),
  Slot(20 * 60, T('मंदिर बंद होता है', 'Temple closes')),
];

/// The time in Jaipur, wherever the phone is.
DateTime jaipurTime(DateTime now) =>
    now.toUtc().add(const Duration(hours: 5, minutes: 30));

bool isOpen(int minute) =>
    minute >= 6 * 60 &&
    minute < 20 * 60 &&
    !(minute >= 14 * 60 && minute < 16 * 60);

/// The next entry after [minute], or the first one tomorrow.
Slot nextSlot(int minute) => programme.firstWhere((s) => s.start > minute,
    orElse: () => programme.first);

String clock(int minute) {
  final h = minute ~/ 60;
  final m = (minute % 60).toString().padLeft(2, '0');
  return '${h % 12 == 0 ? 12 : h % 12}:$m ${h < 12 ? 'AM' : 'PM'}';
}

class Section {
  const Section(this.title, this.body);
  final T title;
  final T body;
}

const about = [
  Section(
    T('ट्रस्ट के बारे में', 'About the trust'),
    T(
      'श्री संत बाबा मेहरदास ट्रस्ट, मुरलीपुरा, जयपुर मंदिर की दैनिक सेवा और कार्यक्रमों का प्रबंधन करता है। यह पूज्य सिन्धी पंचायत संस्था, मुरलीपुरा के साथ मिलकर कार्य करता है।',
      'Shri Saint Baba Meherdas Trust in Murlipura, Jaipur, manages the daily services and programmes of the temple. It works together with the Pujya Sindhi Panchayat, Murlipura.',
    ),
  ),
  Section(
    T('मंदिर', 'The temple'),
    T(
      'श्री संत बाबा मेहरेश्वर महादेव मंदिर में शिव परिवार, हनुमान जी और संत बाबा मेहरदास जी विराजमान हैं। पास के श्री झूलेलाल मंदिर में श्री राम परिवार, राधा कृष्ण, लक्ष्मी नारायण और गुरु नानक देव जी की मूर्तियाँ हैं। इन मूर्तियों की प्राण प्रतिष्ठा 29 अप्रैल 2019 को हुई।',
      'Shri Sant Baba Mehreshwar Mahadev Mandir houses the Shiv family, Hanuman ji and Saint Baba Meherdas ji. The nearby Shri Jhulelal Mandir houses Shri Ram and his family, Radha Krishna, Lakshmi Narayan and Guru Nanak Dev ji. The idols were consecrated on 29 April 2019.',
    ),
  ),
  Section(
    T('सेवा', 'Service'),
    T(
      'ट्रस्ट प्रतिदिन जरूरतमंदों को निःशुल्क भोजन प्रसादी देता है और हर महीने विधवा महिलाओं को राशन वितरित करता है।',
      'The trust serves free meals to people in need every day, and gives rations to widows every month.',
    ),
  ),
];

class Photo {
  const Photo(this.file, this.caption);
  final String file;
  final T caption;
  String get asset => 'assets/photos/$file.jpg';
}

const photos = [
  Photo('trio', T('मंदिर की मूर्तियाँ', 'Idols in the temple')),
  Photo('baba', T('संत बाबा मेहरदास जी', 'Saint Baba Meherdas ji')),
  Photo('jhulelal', T('झूलेलाल जी', 'Jhulelal ji')),
  Photo('temple', T('मंदिर भवन', 'The temple building')),
  Photo('hanuman', T('हनुमान जी', 'Hanuman ji')),
  Photo('statue', T('बाबा मेहरदास जी की मूर्ति', 'Statue of Baba Meherdas ji')),
  Photo('satsang', T('सत्संग', 'Satsang')),
  Photo('kalash1', T('कलश यात्रा', 'Kalash yatra')),
  Photo('kalash2', T('कलश यात्रा', 'Kalash yatra')),
  Photo('kalash3', T('कलश यात्रा', 'Kalash yatra')),
];
