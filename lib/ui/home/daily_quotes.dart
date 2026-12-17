import '../../utils/wib_time.dart';
import 'home_strings.dart';

/// Time-of-day greeting bucket matching `arsitaGetSapaanByTime` (`scan.html:13553-13572`).
enum GreetingPeriod { morning, noon, afternoon, night }

/// Structured daily quote payload rendered inside `.quote-hari-ini`.
final class DailyQuoteEntry {
  const DailyQuoteEntry({
    required this.greeting,
    required this.quote,
    required this.period,
    required this.shiftKey,
    required this.isLate,
  });

  final String greeting;
  final String quote;
  final GreetingPeriod period;
  final String shiftKey;
  final bool isLate;
}

/// Daily motivational quotes chosen locally by WIB greeting, shift, late state,
/// and national holiday status (`scan.html:13553-14008`).
///
/// Trailing emojis from the web strings are omitted so Android 5.0 (API 21)
/// never renders missing-glyph boxes (`01-research/R2-feasibility.md:74,99`).
abstract final class DailyQuotes {
  // web scan.html:13735-13748
  static const List<String> _pagiMasukV2 = [
    'Selamat bertugas. Mulai hari dengan hati yang tenang, jalankan setiap tanggung jawab dengan sepenuh hati, dan semoga semua urusanmu dimudahkan',
    'Pagi baru sudah dimulai. Bekerjalah dengan tulus, tetap ramah kepada siapa pun yang kamu temui, dan jangan lupa menjaga dirimu sendiri',
    'Semoga hari ini berjalan lancar. Kerjakan dengan teliti, bantu semampumu, dan biarkan sikap baikmu membuat suasana kerja terasa lebih nyaman',
    'Mulai tugas dengan niat yang baik. Semoga setiap pekerjaan yang kamu lakukan membawa manfaat dan kebaikan bagi banyak orang',
    'Hari ini mungkin akan sibuk, tetapi jalani satu per satu. Tetap sabar, lakukan yang terbaik dengan sepenuh hati, dan jaga energimu sampai selesai',
    'Semangat untuk dinas pagi. Hadirkan keramahan dalam setiap pekerjaan, karena perhatian kecilmu bisa berarti besar bagi orang lain',
    'Kehadiranmu hari ini dibutuhkan. Jalankan tugas dengan tenang, berikan yang terbaik, dan tetap sisakan perhatian untuk dirimu sendiri',
    'Awali hari dengan senyum dan niat yang baik. Semoga langkahmu dimudahkan untuk membantu dan hatimu tetap hangat sepanjang hari',
    'Bekerjalah sebaik yang kamu bisa hari ini. Jalankan tanggung jawab dengan tulus, tetap sabar, dan semoga semuanya dimudahkan sampai waktunya pulang',
    'Semoga pagi ini membawa energi yang baik. Jalani tugas dengan profesional tanpa kehilangan sisi hangat dan kepedulian kepada sesama',
    'Satu hari kerja dimulai lagi. Semoga apa yang kamu kerjakan hari ini bermanfaat bagi banyak orang tanpa membuatmu lupa menjaga kesehatanmu sendiri',
    'Selamat menjalani dinas pagi. Berikan yang terbaik dengan sepenuh hati, dan semoga hari ini dipenuhi kemudahan serta orang-orang baik',
  ];

  // web scan.html:13750-13763
  static const List<String> _pagiPulangV2 = [
    'Terima kasih sudah memberikan yang terbaik hari ini. Pulanglah dengan hati-hati, ada keluarga dan orang-orang tersayang yang menunggumu di rumah',
    'Tugas hari ini sudah selesai. Jangan terburu-buru di jalan; sampai di rumah dengan selamat jauh lebih penting daripada cepat sampai',
    'Kerja kerasmu hari ini sudah cukup. Sekarang pulang dengan tenang, istirahat, dan nikmati waktu bersama keluarga yang menunggumu',
    'Terima kasih sudah bertahan sampai akhir. Pulanglah dengan hati-hati, karena ada rumah yang menunggu kepulanganmu dengan rasa lega',
    'Hari ini kamu sudah banyak memberi tenaga untuk pekerjaan. Sekarang waktunya kembali kepada keluarga dan memberi perhatian pada dirimu sendiri',
    'Semoga perjalanan pulangmu aman dan lancar. Ada orang-orang tersayang yang lebih memilih kamu pulang sedikit terlambat asalkan sampai dengan selamat',
    'Tugas boleh selesai hari ini, tetapi dirimu tetap harus dijaga. Pulang hati-hati, makan yang cukup, lalu istirahat dengan nyaman',
    'Terima kasih untuk setiap usaha dan tanggung jawabmu hari ini. Semoga rumah menyambutmu dengan hangat dan semua lelah perlahan hilang',
    'Pekerjaan bisa menunggu esok hari. Untuk sekarang, pulanglah dengan hati ringan; keluarga dan waktu istirahatmu juga berharga',
    'Hari ini sudah cukup. Hati-hati di jalan, jangan memaksakan diri, dan semoga kamu segera sampai di rumah bersama orang-orang yang menyayangimu',
    'Terima kasih sudah hadir dan menjalankan tanggung jawab sampai selesai. Sekarang pulang dengan aman, ada keluarga yang ingin melihatmu kembali dengan senyum',
    'Satu hari kerja berhasil kamu lewati. Pulanglah pelan-pelan dan selamat; ada rumah, keluarga, dan waktu istirahat yang menunggumu',
  ];

  // web scan.html:13765-13778
  static const List<String> _soreMasukV2 = [
    'Selamat menjalani dinas sore. Mulai dengan tenang, jalankan tugas dengan sepenuh hati, dan semoga semua pekerjaan berjalan lancar sampai malam',
    'Sore ini giliranmu melanjutkan pekerjaan. Tetap ramah, sabar, dan berikan yang terbaik tanpa lupa menjaga kondisi dirimu',
    'Semoga shift sore dipenuhi kemudahan. Bekerjalah dengan tulus, bantu semampumu, dan biarkan setiap kebaikan kecil punya arti',
    'Mulai shift dengan hati yang tenang. Meski hari mulai sore, semangat untuk memberikan yang terbaik tetap bisa hangat sampai tugas selesai',
    'Kehadiranmu sore ini penting. Jalani pekerjaan dengan teliti, penuh tanggung jawab, dan jaga energi sampai waktunya pulang',
    'Semoga setiap urusan sore ini dipermudah. Tetap profesional, tetap manusiawi, dan jangan lupa menjaga keramahan dalam bekerja',
    'Fokus satu tugas demi satu tugas. Berikan yang terbaik tanpa terburu-buru, karena ketenangan juga bagian dari bekerja dengan baik',
    'Semoga tim sore kompak dan saling membantu. Saat pekerjaan terasa ramai, tetap sabar dan jalankan tugas dengan hati yang baik',
    'Shift sore sudah dimulai. Bekerjalah dengan tulus, jaga tutur kata, dan semoga kehadiranmu membawa suasana yang nyaman bagi sekitar',
    'Semoga sore sampai malam nanti berjalan damai. Berikan yang terbaik dalam pekerjaan dan tetap jaga kesehatanmu sendiri',
    'Kerjakan dengan hati yang baik. Perhatian kecil, sapaan ramah, dan bantuan yang tulus bisa berarti besar untuk seseorang',
    'Tetap semangat sampai akhir shift. Jalankan tanggung jawab dengan sepenuh hati, tetapi ingat bahwa dirimu juga perlu dijaga',
  ];

  // web scan.html:13780-13793
  static const List<String> _sorePulangV2 = [
    'Terima kasih sudah menjalani shift sore sampai selesai. Pulanglah dengan hati-hati, ada keluarga yang menunggumu kembali di rumah',
    'Hari kerja sudah selesai. Jangan terburu-buru di perjalanan; orang-orang tersayangmu lebih ingin kamu sampai dengan selamat',
    'Kerja kerasmu hari ini sudah cukup. Tinggalkan beban kerja di tempatnya dan pulang kepada keluarga dengan hati yang lebih ringan',
    'Terima kasih sudah bertahan sampai malam. Ada keluarga di rumah yang menunggu kepulanganmu, jadi pulang pelan-pelan dan hati-hati',
    'Satu shift lagi berhasil kamu tuntaskan. Sekarang waktunya pulang, makan, istirahat, dan menikmati waktu bersama orang-orang terdekat',
    'Hari ini kamu sudah banyak memberi perhatian untuk pekerjaan. Sekarang giliran dirimu dan keluargamu mendapat waktumu',
    'Semoga perjalanan pulang lancar. Jangan mengejar cepat sampai; yang terpenting kamu kembali ke rumah dengan aman',
    'Tugas hari ini sudah selesai. Pulanglah dengan tenang, karena ada rumah dan orang-orang tersayang yang siap menyambutmu',
    'Jangan bawa semua masalah kerja sampai ke rumah. Malam ini simpan waktu untuk istirahat, keluarga, dan dirimu sendiri',
    'Terima kasih sudah menyelesaikan tanggung jawab hari ini. Hati-hati di jalan dan semoga kamu segera sampai di rumah dengan selamat',
    'Kerja bisa dilanjutkan besok. Malam ini, pulanglah kepada keluarga dan biarkan rumah menjadi tempatmu mengisi tenaga kembali',
    'Semoga semua lelah hari ini berubah menjadi rasa lega saat kamu membuka pintu rumah dan bertemu orang-orang yang menunggumu',
  ];

  // web scan.html:13795-13808
  static const List<String> _malamMasukV2 = [
    'Selamat menjalani dinas malam. Tetap fokus, jalankan setiap tugas dengan sepenuh hati, dan semoga semuanya berjalan aman sampai pagi',
    'Malam mungkin panjang, tetapi jalani perlahan. Tetap sabar dalam bekerja dan jaga tenaga agar kamu tetap kuat sampai pergantian shift',
    'Semoga shift malam ini tenang dan lancar. Berikan yang terbaik dengan hati yang tulus tanpa lupa menjaga kesehatanmu',
    'Jaga fokus dan kondisi tubuh. Di tengah malam yang sunyi atau sibuk, tetap bekerja dengan teliti, ramah, dan penuh tanggung jawab',
    'Terima kasih sudah hadir saat banyak orang beristirahat. Kehadiranmu malam ini tetap penting dan punya arti besar',
    'Semoga malam ini lebih banyak tenangnya daripada sibuknya. Tetap sabar, saling bantu, dan jalankan tugas sebaik mungkin',
    'Kehadiranmu malam ini dibutuhkan. Berikan yang terbaik, tetapi jangan lupa mengambil jeda saat ada kesempatan',
    'Tidak perlu memikirkan semuanya sekaligus. Selesaikan satu tugas, bantu satu orang, lalu lanjutkan dengan hati yang tetap tenang',
    'Jaga tenaga sampai pagi. Bekerjalah dengan tulus, tetap teliti, dan semoga setiap langkahmu malam ini dimudahkan',
    'Semoga dinas malam berjalan aman. Tetap hangat kepada orang-orang di sekitarmu meski tubuh mulai lelah, dan jangan abaikan kebutuhanmu sendiri',
    'Tetap percaya diri sepanjang malam. Pekerjaan yang baik lahir dari tanggung jawab yang tulus dan kondisi diri yang juga dijaga',
    'Semoga kerja sama tim malam ini kuat. Saling bantu, saling jaga, dan jalankan tanggung jawab dengan sepenuh hati sampai tugas selesai',
  ];

  // web scan.html:13810-13823
  static const List<String> _malamPulangV2 = [
    'Terima kasih sudah bertahan sepanjang malam. Pulanglah dengan hati-hati, ada keluarga yang menunggu kamu kembali dengan selamat',
    'Shift malam sudah selesai. Jangan paksa tubuh terburu-buru; pulang pelan-pelan karena ada orang-orang tersayang yang menunggumu',
    'Malam yang panjang sudah kamu lewati. Semoga perjalanan pulang aman dan rumah menjadi tempat paling nyaman untuk memulihkan tenaga',
    'Terima kasih sudah menjaga tugas sampai pagi. Pulang hati-hati, ada keluarga di rumah yang menunggu kepulanganmu dengan rasa lega',
    'Kerja semalaman bukan hal ringan. Sekarang waktunya pulang dengan aman, makan secukupnya, lalu istirahat tanpa rasa bersalah',
    'Tugas malam sudah selesai. Jangan mengejar cepat sampai; keselamatanmu lebih penting bagi keluarga yang menunggumu di rumah',
    'Terima kasih untuk fokus dan tenagamu sepanjang malam. Sekarang giliran dirimu yang dijaga oleh rumah dan orang-orang tersayang',
    'Semoga perjalanan pulang aman. Jika lelah, jangan memaksakan diri; keluarga lebih ingin kamu sampai dengan selamat daripada cepat',
    'Kamu sudah melakukan bagianmu dengan baik. Sekarang pulang, beristirahat, dan nikmati hangatnya rumah bersama keluarga',
    'Malam sudah selesai. Tinggalkan urusan kerja di tempatnya dan pulang dengan hati ringan menuju orang-orang yang menunggumu',
    'Terima kasih sudah tetap kuat sampai pagi. Semoga rumah menyambutmu dengan hangat, tenang, dan penuh rasa syukur karena kamu pulang dengan selamat',
    'Satu shift malam berhasil kamu tuntaskan. Pulanglah hati-hati; ada keluarga dan waktu istirahat yang sudah menunggumu',
  ];

  // web scan.html:13827-13838
  static const List<String> _hariLiburMasuk = [
    'Saat banyak orang menikmati hari libur, kamu tetap hadir menjalankan tugas. Berikan yang terbaik dengan sepenuh hati dan semoga setiap kebaikanmu dibalas dengan kebaikan',
    'Hari ini tanggal merah, tetapi tanggung jawab tetap berjalan. Semoga tugasmu dimudahkan, hatimu tetap tulus, dan energimu selalu terjaga',
    'Tidak semua orang melihat siapa yang tetap bekerja di hari libur, tetapi kehadiran dan kontribusimu hari ini tetap berarti',
    'Terima kasih sudah hadir di hari libur. Jalani tugas dengan sabar, bekerja dengan hati, dan semoga semuanya berjalan lancar',
    'Hari libur bagi banyak orang, hari pengabdian untukmu. Tetap ramah dalam bekerja dan jangan lupa menjaga kondisi diri',
    'Kehadiranmu di hari libur bukan hal kecil. Terima kasih sudah tetap siap membantu dan memberikan yang terbaik',
    'Semoga tugas di hari libur ini berjalan tenang, tim tetap kompak, dan setiap pekerjaan terasa lebih ringan',
    'Tetap bertugas ketika banyak orang beristirahat membutuhkan komitmen. Jalankan tanggung jawab dengan sepenuh hati dan jaga dirimu baik-baik',
    'Hari ini mungkin tanggal merah, tetapi semangat dan ketulusanmu dalam bekerja tetap punya warna sendiri',
    'Terima kasih sudah meluangkan waktu dan tenaga untuk tetap bertugas di hari libur. Semoga setiap langkahmu dimudahkan',
  ];

  // web scan.html:13840-13851
  static const List<String> _hariLiburPulang = [
    'Terima kasih sudah tetap bertugas di hari libur. Pulanglah dengan hati-hati, ada keluarga yang menunggumu kembali dengan selamat',
    'Hari libur ini kamu habiskan untuk menjalankan tanggung jawab. Sekarang pulanglah kepada keluarga dan nikmati istirahat yang nyaman',
    'Tugas di tanggal merah sudah selesai. Terima kasih sudah hadir ketika tanggung jawab membutuhkanmu; sekarang waktunya pulang dengan aman',
    'Saat banyak orang beristirahat, kamu tetap bekerja sampai selesai. Sekarang giliran dirimu pulang dan berkumpul dengan orang-orang tersayang',
    'Terima kasih untuk tenaga dan waktumu di hari libur ini. Hati-hati di jalan, keluarga lebih ingin kamu sampai dengan selamat daripada cepat',
    'Hari ini mungkin bukan hari libur untukmu, tetapi setelah tugas selesai kamu tetap pantas mendapat waktu yang hangat bersama keluarga',
    'Kerja di hari libur bukan hal ringan. Terima kasih sudah menuntaskan tugas; pulang pelan-pelan dan jaga dirimu sampai rumah',
    'Presensi hari libur sudah selesai. Tinggalkan urusan kerja di tempatnya dan pulang kepada orang-orang yang menunggumu dengan hati lebih ringan',
    'Terima kasih sudah tetap hadir di tanggal merah. Semoga perjalanan pulang aman dan waktu bersama keluarga terasa lebih berarti',
    'Tugas hari libur sudah tuntas. Sekarang waktunya kembali ke rumah, memulihkan tenaga, dan menikmati kebersamaan dengan orang-orang terdekat',
  ];

  /// Exposed for tests verifying holiday pool selection.
  static List<String> get holidayMasukQuotes => _hariLiburMasuk;

  /// Resolves shift bucket (`pagi`, `sore`, `malam`) using [shiftNumber] from
  /// `HomeStrings.shiftNames` first, then check-in time (`scan.html:13662-13711`),
  /// and finally the current WIB clock hour.
  static String resolveShiftKey({
    required DateTime nowInstant,
    int? shiftNumber,
    DateTime? checkInTime,
  }) {
    final mapped = shiftNumber != null
        ? HomeStrings.shiftNames[shiftNumber]?.toLowerCase()
        : null;
    if (mapped == 'pagi' || mapped == 'sore' || mapped == 'malam') {
      return mapped!;
    }

    if (checkInTime != null) {
      final checkInWib = WibTime.toWibWall(checkInTime);
      final minutes = (checkInWib.hour * 60) + checkInWib.minute;
      if (minutes >= (5 * 60) + 30 && minutes < (12 * 60) + 30) {
        return 'pagi';
      }
      if (minutes >= (12 * 60) + 30 && minutes < (19 * 60) + 30) {
        return 'sore';
      }
      return 'malam';
    }

    final hour = WibTime.toWibWall(nowInstant).hour;
    if (hour >= 15 && hour < 19) return 'sore';
    if (hour >= 19 || hour < 5) return 'malam';
    return 'pagi';
  }

  /// Determines whether [checkInTime] is late using [scheduledStart] when
  /// available, falling back to web thresholds (`scan.html:13611-13659`).
  static bool isLateCheckIn({
    required DateTime? checkInTime,
    DateTime? scheduledStart,
  }) {
    if (checkInTime == null) return false;
    if (scheduledStart != null) {
      return checkInTime.isAfter(scheduledStart);
    }

    final wib = WibTime.toWibWall(checkInTime);
    final minutes = (wib.hour * 60) + wib.minute;
    const pagiLimit = (7 * 60) + 30;
    const soreLimit = (14 * 60) + 30;
    const malamLimit = (21 * 60) + 30;

    if (minutes >= (5 * 60) + 30 && minutes < (12 * 60) + 30) {
      return minutes > pagiLimit;
    }
    if (minutes >= (12 * 60) + 30 && minutes < (19 * 60) + 30) {
      return minutes > soreLimit;
    }
    if (minutes >= (19 * 60) + 30) {
      return minutes > malamLimit;
    }
    return false;
  }

  /// Returns the daily quote and greeting for [nowInstant] in WIB.
  static DailyQuoteEntry forContext({
    required DateTime nowInstant,
    required String userName,
    required int? shiftNumber,
    required bool checkedOut,
    DateTime? checkInTime,
    DateTime? scheduledStart,
    bool isHoliday = false,
  }) {
    final wib = WibTime.toWibWall(nowInstant);
    final hour = wib.hour;

    final GreetingPeriod period;
    final String greetingPrefix;
    if (hour >= 4 && hour < 11) {
      period = GreetingPeriod.morning;
      greetingPrefix = HomeStrings.greetingMorning;
    } else if (hour >= 11 && hour < 15) {
      period = GreetingPeriod.noon;
      greetingPrefix = HomeStrings.greetingNoon;
    } else if (hour >= 15 && hour < 18) {
      period = GreetingPeriod.afternoon;
      greetingPrefix = HomeStrings.greetingAfternoon;
    } else {
      period = GreetingPeriod.night;
      greetingPrefix = HomeStrings.greetingNight;
    }

    final displayName = userName.trim().isEmpty
        ? HomeStrings.defaultUserName
        : userName.trim();
    final greeting = '$greetingPrefix, $displayName';

    final shiftKey = resolveShiftKey(
      nowInstant: nowInstant,
      shiftNumber: shiftNumber,
      checkInTime: checkInTime,
    );

    final List<String> pool;
    if (isHoliday) {
      pool = checkedOut ? _hariLiburPulang : _hariLiburMasuk;
    } else {
      pool = switch ((shiftKey, checkedOut)) {
        ('sore', true) => _sorePulangV2,
        ('sore', false) => _soreMasukV2,
        ('malam', true) => _malamPulangV2,
        ('malam', false) => _malamMasukV2,
        (_, true) => _pagiPulangV2,
        (_, false) => _pagiMasukV2,
      };
    }

    final seed =
        wib.year * 10000 +
        wib.month * 100 +
        wib.day +
        displayName.hashCode.abs() +
        (checkedOut ? 7 : 0);
    final index = seed % pool.length;

    return DailyQuoteEntry(
      greeting: greeting,
      quote: pool[index],
      period: period,
      shiftKey: shiftKey,
      isLate: isLateCheckIn(
        checkInTime: checkInTime,
        scheduledStart: scheduledStart,
      ),
    );
  }
}
