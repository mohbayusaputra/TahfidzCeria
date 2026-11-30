import '../domain/tajwid_lesson_models.dart';

/// Katalog materi latihan Mode Ustadz & Mode Ngaji (Open Mic) berbasis Juz 30.
abstract final class TajwidLessonsCatalog {
  static const List<UstadzAyahLesson> lessons = [
    UstadzAyahLesson(
      id: 'ikhlas_1',
      surahNumber: 112,
      surahName: 'Al-Ikhlas',
      ayahNumber: 1,
      fullArabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
      translationId: 'Katakanlah (Muhammad), "Dialah Allah, Yang Maha Esa."',
      expectedDurationMs: 3200,
      words: [
        AnnotatedWord(
          arabicWord: 'قُلْ',
          latinReading: 'Qul',
          tajwidRule: TajwidRuleType.normal,
          tajwidTip: 'Huruf Lam sukun dibaca jelas tanpa dipantulkan.',
          makhrajLetter: 'ق',
          makhrajTip:
              'Huruf Qaf (ق) keluar dari pangkal lidah dekat tenggorokan dengan suara tebal, bukan seperti Kaf (ك).',
        ),
        AnnotatedWord(
          arabicWord: 'هُوَ',
          latinReading: 'Huwa',
          tajwidRule: TajwidRuleType.normal,
          tajwidTip: 'Dibaca pendek 1 harakat dengan jelas.',
          makhrajLetter: 'ه',
          makhrajTip:
              'Huruf Ha besar (هـ) keluar lembut dari pangkal tenggorokan (dada).',
        ),
        AnnotatedWord(
          arabicWord: 'اللَّهُ',
          latinReading: 'Allaahu',
          tajwidRule: TajwidRuleType.lamJalalah,
          tajwidTip:
              'Lam Jalalah (اللَّهُ) dibaca tebal (Tafkhim) & panjang 2 harakat karena didahului harakat fathah.',
          makhrajLetter: 'ل',
          makhrajTip: 'Tebalkan suara menjadi "Allaahu", bukan tipis "Allahu".',
        ),
        AnnotatedWord(
          arabicWord: 'أَحَدٌ',
          latinReading: 'Ahad(un)',
          tajwidRule: TajwidRuleType.qalqalah,
          tajwidTip:
              'Qalqalah Kubra: karena berhenti (waqaf) pada huruf Dal (د), suaranya wajib memantul jelas di akhir!',
          makhrajLetter: 'ح / د',
          makhrajTip:
              'Huruf Ha kecil (ح) bersih dari tengah tenggorokan, lalu huruf Dal (د) di ujung lidah dipantulkan ("Ahad-d").',
        ),
      ],
      makhrajGuides: [
        MakhrajGuideItem(
          letterArabic: 'ق',
          letterName: 'Qaf (Aqshal Lisan)',
          articulationPlace: 'Pangkal Lidah',
          howToTip: 'Tempelkan pangkal lidah ke langit-langit lunak bagian belakang.',
        ),
        MakhrajGuideItem(
          letterArabic: 'ح',
          letterName: 'Ha\' Bersih (Wasathul Halq)',
          articulationPlace: 'Tengah Tenggorokan',
          howToTip: 'Hembuskan napas halus dan bersih dari tengah tenggorokan.',
        ),
        MakhrajGuideItem(
          letterArabic: 'د',
          letterName: 'Dal Qalqalah (Tharful Lisan)',
          articulationPlace: 'Ujung Lidah',
          howToTip: 'Sentuhkan ujung lidah ke pangkal gigi seri atas lalu pantulkan saat sukun.',
        ),
      ],
    ),
    UstadzAyahLesson(
      id: 'ikhlas_3',
      surahNumber: 112,
      surahName: 'Al-Ikhlas',
      ayahNumber: 3,
      fullArabic: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
      translationId: '(Allah) tidak beranak dan tidak pula diperanakkan.',
      expectedDurationMs: 3600,
      words: [
        AnnotatedWord(
          arabicWord: 'لَمْ',
          latinReading: 'Lam',
          tajwidRule: TajwidRuleType.normal,
          tajwidTip:
              'Izhar Syafawi: Mim sukun bertemu Ya dibaca jelas tanpa dengung lama.',
          makhrajLetter: 'م',
          makhrajTip: 'Rapatkan kedua bibir dengan lembut pada huruf Mim sukun.',
        ),
        AnnotatedWord(
          arabicWord: 'يَلِدْ',
          latinReading: 'Yalid',
          tajwidRule: TajwidRuleType.qalqalah,
          tajwidTip:
              'Qalqalah Sugra: huruf Dal sukun di tengah kalimat memantul ringan.',
          makhrajLetter: 'د',
          makhrajTip: 'Pantulkan huruf Dal secara ringan tanpa menambah harakat baru.',
        ),
        AnnotatedWord(
          arabicWord: 'وَلَمْ',
          latinReading: 'Wa lam',
          tajwidRule: TajwidRuleType.normal,
          tajwidTip: 'Izhar Syafawi: Mim sukun dibaca jelas di bibir.',
          makhrajLetter: 'و / م',
          makhrajTip: 'Moncongkan bibir saat mengucapkan Wawu ("Wa"), lalu rapatkan bibir pada Mim.',
        ),
        AnnotatedWord(
          arabicWord: 'يُولَدْ',
          latinReading: 'Yuulad',
          tajwidRule: TajwidRuleType.mad,
          tajwidTip:
              'Mad Thabi\'i pada "Yuu" (2 harakat) + Qalqalah Kubra memantul kuat pada huruf Dal di akhir ayat!',
          makhrajLetter: 'د',
          makhrajTip: 'Panjangkan "Yuu" 2 ketukan, lalu pantulkan ujung lidah pada "lad".',
        ),
      ],
      makhrajGuides: [
        MakhrajGuideItem(
          letterArabic: 'م',
          letterName: 'Mim (Asy-Syafatain)',
          articulationPlace: 'Dua Bibir',
          howToTip: 'Katupkan bibir atas dan bawah secara ringan tanpa ditekan keras.',
        ),
        MakhrajGuideItem(
          letterArabic: 'د',
          letterName: 'Dal (Qalqalah Sugra & Kubra)',
          articulationPlace: 'Ujung Lidah',
          howToTip: 'Bedakan pantulan ringan di tengah ("yalid") dan pantulan mantap di akhir ("yuulad").',
        ),
      ],
    ),
    UstadzAyahLesson(
      id: 'falaq_1',
      surahNumber: 113,
      surahName: 'Al-Falaq',
      ayahNumber: 1,
      fullArabic: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
      translationId: 'Katakanlah, "Aku berlindung kepada Tuhan yang menguasai subuh (fajar)."',
      expectedDurationMs: 4000,
      words: [
        AnnotatedWord(
          arabicWord: 'قُلْ',
          latinReading: 'Qul',
          tajwidRule: TajwidRuleType.normal,
          tajwidTip: 'Lam sukun dibaca jelas, jangan terburu-buru.',
          makhrajLetter: 'ق',
          makhrajTip: 'Ucapkan Qaf dari pangkal lidah secara mantap.',
        ),
        AnnotatedWord(
          arabicWord: 'أَعُوذُ',
          latinReading: 'A\'uudzu',
          tajwidRule: TajwidRuleType.mad,
          tajwidTip: 'Mad Thabi\'i: panjangkan "uu" tepat 2 harakat (2 ketukan).',
          makhrajLetter: 'ع / ذ',
          makhrajTip:
              'Huruf \'Ain (ع) dari tengah tenggorokan, dan Dzal (ذ) ujung lidah menyentuh ujung gigi seri atas (lembut).',
        ),
        AnnotatedWord(
          arabicWord: 'بِرَبِّ',
          latinReading: 'Birobbi',
          tajwidRule: TajwidRuleType.normal,
          tajwidTip: 'Huruf Ba\' bertasydid ditekan jelas (2 ketukan tekan tanpa dengung).',
          makhrajLetter: 'ر / ب',
          makhrajTip: 'Ra\' berharakat fathah dibaca tebal ("Ro"), lalu tekan kedua bibir pada "bbi".',
        ),
        AnnotatedWord(
          arabicWord: 'الْفَلَقِ',
          latinReading: 'Al-Falaq',
          tajwidRule: TajwidRuleType.qalqalah,
          tajwidTip:
              'Alif Lam Qamariyah ("Al" jelas) + Qalqalah Kubra memantul kuat pada huruf Qaf di akhir ayat!',
          makhrajLetter: 'ف / ق',
          makhrajTip:
              'Huruf Fa (ف) dari bibir bawah dalam bertemu ujung gigi atas, diakhiri pantulan Qaf ("Al-Falaq-q").',
        ),
      ],
      makhrajGuides: [
        MakhrajGuideItem(
          letterArabic: 'ع',
          letterName: '\'Ain (Wasathul Halq)',
          articulationPlace: 'Tengah Tenggorokan',
          howToTip: 'Tekan lembut katup tengah tenggorokan agar berbeda jelas dari Hamzah (أ).',
        ),
        MakhrajGuideItem(
          letterArabic: 'ذ',
          letterName: 'Dzal (Tharful Lisan)',
          articulationPlace: 'Ujung Lidah & Ujung Gigi Atas',
          howToTip: 'Keluarkan sedikit ujung lidah menyentuh ujung gigi atas, jangan terdengar seperti "Z" keras.',
        ),
      ],
    ),
    UstadzAyahLesson(
      id: 'nas_1',
      surahNumber: 114,
      surahName: 'An-Nas',
      ayahNumber: 1,
      fullArabic: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
      translationId: 'Katakanlah, "Aku berlindung kepada Tuhannya manusia."',
      expectedDurationMs: 4400,
      words: [
        AnnotatedWord(
          arabicWord: 'قُلْ',
          latinReading: 'Qul',
          tajwidRule: TajwidRuleType.normal,
          tajwidTip: 'Lam sukun dibaca jelas tanpa memantul.',
          makhrajLetter: 'ق',
          makhrajTip: 'Pangkal lidah terangkat untuk suara Qaf tebal.',
        ),
        AnnotatedWord(
          arabicWord: 'أَعُوذُ',
          latinReading: 'A\'uudzu',
          tajwidRule: TajwidRuleType.mad,
          tajwidTip: 'Mad Thabi\'i pada "uu" sepanjang 2 harakat.',
          makhrajLetter: 'ع / ذ',
          makhrajTip: 'Jaga kejelasan \'Ain dan kelembutan ujung lidah pada Dzal.',
        ),
        AnnotatedWord(
          arabicWord: 'بِرَبِّ',
          latinReading: 'Birobbi',
          tajwidRule: TajwidRuleType.normal,
          tajwidTip: 'Tasydid pada huruf Ba ditekan mantap.',
          makhrajLetter: 'ب',
          makhrajTip: 'Rapatkan kedua bibir dengan jelas pada tasydid Ba.',
        ),
        AnnotatedWord(
          arabicWord: 'النَّاسِ',
          latinReading: 'An-Naas',
          tajwidRule: TajwidRuleType.ghunnah,
          tajwidTip:
              'Ghunnah Musyaddadah: tahan dengung pada Nun bertasydid (نّ) selama 2 harakat penuh, lalu panjangkan Mad \'Aridh Lissukun!',
          makhrajLetter: 'نّ / س',
          makhrajTip:
              'Alirkan suara dengung ke rongga hidung (Khaisyum) pada "Ann...", lalu akhiri desis Sin (س) yang bersih.',
        ),
      ],
      makhrajGuides: [
        MakhrajGuideItem(
          letterArabic: 'نّ',
          letterName: 'Nun Tasydid (Al-Khaisyum)',
          articulationPlace: 'Rongga Hidung',
          howToTip: 'Tahan suara mendengung halus di pangkal hidung selama 2 ketukan penuh.',
        ),
        MakhrajGuideItem(
          letterArabic: 'س',
          letterName: 'Sin (Shafir / Desis Halus)',
          articulationPlace: 'Ujung Lidah di Belakang Gigi Bawah',
          howToTip: 'Keluarkan desis tipis "sss" saat berhenti pada akhir kata An-Naas.',
        ),
      ],
    ),
    UstadzAyahLesson(
      id: 'naba_1',
      surahNumber: 78,
      surahName: 'An-Naba\'',
      ayahNumber: 1,
      fullArabic: 'عَمَّ يَتَسَاءَلُونَ',
      translationId: 'Tentang apakah mereka saling bertanya-tanya?',
      expectedDurationMs: 4600,
      words: [
        AnnotatedWord(
          arabicWord: 'عَمَّ',
          latinReading: '\'Amma',
          tajwidRule: TajwidRuleType.ghunnah,
          tajwidTip:
              'Ghunnah Musyaddadah: Mim bertasydid (مّ) wajib ditahan mendengung selama 2 harakat!',
          makhrajLetter: 'ع / مّ',
          makhrajTip:
              'Awali dengan \'Ain jelas dari tengah tenggorokan, lalu tahan dengung bibir pada Mim tasydid.',
        ),
        AnnotatedWord(
          arabicWord: 'يَتَسَاءَلُونَ',
          latinReading: 'Yatasaaaa-aluun',
          tajwidRule: TajwidRuleType.mad,
          tajwidTip:
              'Mad Wajib Muttashil: panjangkan "saaaa" 4–5 harakat karena bertemu Hamzah dalam satu kata!',
          makhrajLetter: 'س / ء',
          makhrajTip:
              'Panjangkan suara sebelum Hamzah (ء) 4 ketukan penuh, lalu akhiri "luun" dengan tenang.',
        ),
      ],
      makhrajGuides: [
        MakhrajGuideItem(
          letterArabic: 'مّ',
          letterName: 'Mim Tasydid (Ghunnah)',
          articulationPlace: 'Dua Bibir & Rongga Hidung',
          howToTip: 'Rapatkan bibir sambil menahan dengung 2 ketukan pada "\'Amm-ma".',
        ),
        MakhrajGuideItem(
          letterArabic: 'آء',
          letterName: 'Mad Wajib Muttashil',
          articulationPlace: 'Rongga Mulut (Al-Jauf)',
          howToTip: 'Hitung 4 ketukan jari saat memanjangkan "saaaa" sebelum masuk ke "-aluun".',
        ),
      ],
    ),
  ];
}
