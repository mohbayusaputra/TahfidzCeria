import '../domain/dua_item.dart';

/// Bagian 1 (Nomor 1–34): Doa Utama Pilihan, Tidur & Bangun, Makan & Minum, Rumah & Pakaian.
const List<DuaItem> kDuasPart1Daily = [
  DuaItem(
    id: 'dua_01',
    number: 1,
    title: 'Doa Kelapangan Hati Sebelum Belajar',
    category: DuaCategory.studyAndHeart,
    arabicText: 'قَالَ رَبِّ اشْرَحْ لِي صَدْرِي',
    latinText: 'Robbisy-rohlii shodrii.',
    meaningId:
        'Ya Tuhanku, lapangkanlah dadaku (agar mudah menerima ilmu yang bermanfaat).',
    audioAsset: 'assets/audio/duas/dua_01_belajar.mp3',
    sourceNote: 'QS. Thaha: 25',
  ),
  DuaItem(
    id: 'dua_02',
    number: 2,
    title: 'Doa Kasih Sayang Untuk Kedua Orang Tua',
    category: DuaCategory.familyAndManners,
    arabicText: 'وَقُلْ رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
    latinText: 'Robbir-hamhumaa kamaa robbayaanii shoghiiroo.',
    meaningId:
        'Wahai Tuhanku, sayangilah kedua orang tuaku sebagaimana mereka berdua telah mendidik dan menyayangiku waktu kecil.',
    audioAsset: 'assets/audio/duas/dua_02_orangtua.mp3',
    sourceNote: 'QS. Al-Isra\': 24',
  ),
  DuaItem(
    id: 'dua_03',
    number: 3,
    title: 'Doa Sebelum Makan',
    category: DuaCategory.eatAndDrink,
    arabicText:
        'بِسْمِ اللَّهِ ، فَإِنْ نَسِيَ فِي أَوَّلِهِ فَلْيَقُلْ : بِسْمِ اللَّهِ فِي أَوَّلِهِ وَآخِرِهِ',
    latinText:
        'Bismillaah. (Jika lupa di awal makan: Bismillaahi fii awwalihi wa aakhirihi).',
    meaningId:
        'Dengan menyebut nama Allah. (Jika lupa di awal: Dengan nama Allah pada awal dan akhir makan).',
    audioAsset: 'assets/audio/duas/dua_03_sebelum_makan.mp3',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_04',
    number: 4,
    title: 'Doa Sesudah Makan',
    category: DuaCategory.eatAndDrink,
    arabicText:
        'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
    latinText:
        'Alhamdulillaahil-ladzii ath\'amanii haadzaa wa rozaqoniihi min ghoiri haulin minnii wa laa quwwah.',
    meaningId:
        'Segala puji bagi Allah yang telah memberiku makanan ini dan menganugerahkannya kepadaku tanpa daya dan kekuatan dariku.',
    audioAsset: 'assets/audio/duas/dua_04_sesudah_makan.mp3',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_05',
    number: 5,
    title: 'Doa Sebelum Tidur',
    category: DuaCategory.sleepAndWake,
    arabicText: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    latinText: 'Bismikallaahumma amuutu wa ahyaa.',
    meaningId:
        'Dengan menyebut nama-Mu ya Allah, aku mati (tidur) dan aku hidup.',
    audioAsset: 'assets/audio/duas/dua_05_sebelum_tidur.mp3',
    sourceNote: 'HR. Al-Bukhari',
  ),
  DuaItem(
    id: 'dua_06',
    number: 6,
    title: 'Doa Bangun Tidur',
    category: DuaCategory.sleepAndWake,
    arabicText:
        'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
    latinText:
        'Alhamdulillaahil-ladzii ahyaanaa ba\'da maa amaatanaa wa ilaihin-nusyuur.',
    meaningId:
        'Segala puji bagi Allah yang telah menghidupkan kami kembali setelah menidurkan kami, dan hanya kepada-Nya kami dibangkitkan.',
    audioAsset: 'assets/audio/duas/dua_06_bangun_tidur.mp3',
    sourceNote: 'HR. Al-Bukhari',
  ),
  DuaItem(
    id: 'dua_07',
    number: 7,
    title: 'Doa Masuk Masjid',
    category: DuaCategory.mosqueAndDaily,
    arabicText:
        'بِسْمِ اللَّهِ وَالصَّلَاةُ وَالسَّلَامُ عَلَىٰ رَسُولِ اللَّهِ ، اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    latinText:
        'Bismillaah, wash-sholaatu was-salaamu \'alaa Rosuulillaah. Allaahummaf-tah lii abwaaba rohmatik.',
    meaningId:
        'Dengan nama Allah, shalawat serta salam atas Rasulullah. Ya Allah, bukakanlah untukku pintu-pintu rahmat-Mu.',
    audioAsset: 'assets/audio/duas/dua_07_masuk_masjid.mp3',
    sourceNote: 'HR. Muslim & Abu Dawud',
  ),
  DuaItem(
    id: 'dua_08',
    number: 8,
    title: 'Doa Keluar Masjid',
    category: DuaCategory.mosqueAndDaily,
    arabicText:
        'بِسْمِ اللَّهِ وَالصَّلَاةُ وَالسَّلَامُ عَلَىٰ رَسُولِ اللَّهِ ، اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    latinText:
        'Bismillaah, wash-sholaatu was-salaamu \'alaa Rosuulillaah. Allaahumma innii as-aluka min fadhlik.',
    meaningId:
        'Dengan nama Allah, shalawat serta salam atas Rasulullah. Ya Allah, sesungguhnya aku memohon karunia-Mu.',
    audioAsset: 'assets/audio/duas/dua_08_keluar_masjid.mp3',
    sourceNote: 'HR. Muslim & Ibnu Majah',
  ),
  DuaItem(
    id: 'dua_09',
    number: 9,
    title: 'Doa Keluar Rumah',
    category: DuaCategory.homeAndDress,
    arabicText:
        'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    latinText:
        'Bismillaahi tawakkaltu \'alallaah, wa laa haula wa laa quwwata illaa billaah.',
    meaningId:
        'Dengan nama Allah aku bertawakal kepada Allah, tiada daya dan kekuatan kecuali dengan pertolongan Allah.',
    audioAsset: 'assets/audio/duas/dua_09_keluar_rumah.mp3',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_10',
    number: 10,
    title: 'Doa Masuk Kamar Mandi / WC',
    category: DuaCategory.homeAndDress,
    arabicText: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
    latinText: 'Allaahumma innii a\'uudzu bika minal khubutsi wal khobaa-its.',
    meaningId:
        'Ya Allah, sesungguhnya aku berlindung kepada-Mu dari godaan setan laki-laki dan setan perempuan.',
    audioAsset: 'assets/audio/duas/dua_10_masuk_wc.mp3',
    sourceNote: 'HR. Al-Bukhari & Muslim',
  ),
  DuaItem(
    id: 'dua_11',
    number: 11,
    title: 'Doa Keluar Kamar Mandi / WC',
    category: DuaCategory.homeAndDress,
    arabicText: 'غُفْرَانَكَ',
    latinText: 'Ghufroonak.',
    meaningId: 'Aku memohon ampunan-Mu, ya Allah.',
    audioAsset: 'assets/audio/duas/dua_11_keluar_wc.mp3',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_12',
    number: 12,
    title: 'Doa Kebaikan Dunia & Akhirat (Sapu Jagat)',
    category: DuaCategory.protectionAndDhikr,
    arabicText:
        'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    latinText:
        'Robbanaa aatinaa fid-dunyaa hasanah, wa fil aakhiroti hasanah, wa qinaa \'adzaaban-naar.',
    meaningId:
        'Ya Tuhan kami, berikanlah kepada kami kebaikan di dunia dan kebaikan di akhirat, serta lindungilah kami dari siksa neraka.',
    audioAsset: 'assets/audio/duas/dua_12_sapu_jagat.mp3',
    sourceNote: 'QS. Al-Baqarah: 201',
  ),
  DuaItem(
    id: 'dua_13',
    number: 13,
    title: 'Doa Masuk Rumah',
    category: DuaCategory.homeAndDress,
    arabicText:
        'بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا',
    latinText:
        'Bismillaahi walajnaa, wa bismillaahi khorojnaa, wa \'alallaahi robbinaa tawakkalnaa.',
    meaningId:
        'Dengan nama Allah kami masuk rumah, dengan nama Allah kami keluar, dan kepada Allah Tuhan kami, kami bertawakal.',
    sourceNote: 'HR. Abu Dawud',
  ),
  DuaItem(
    id: 'dua_14',
    number: 14,
    title: 'Doa Memakai Pakaian',
    category: DuaCategory.homeAndDress,
    arabicText:
        'الْحَمْدُ لِلَّهِ الَّذِي كَسَانِي هَذَا الثَّوْبَ وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
    latinText:
        'Alhamdulillaahil-ladzii kasaanii haadzats-tsauba wa rozaqoniihi min ghoiri haulin minnii wa laa quwwah.',
    meaningId:
        'Segala puji bagi Allah yang telah memakaikan pakaian ini kepadaku dan mengaruniakannya tanpa daya serta kekuatan dariku.',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_15',
    number: 15,
    title: 'Doa Memakai Pakaian Baru',
    category: DuaCategory.homeAndDress,
    arabicText:
        'اللَّهُمَّ لَكَ الْحَمْدُ أَنْتَ كَسَوْتَنِيهِ، أَسْأَلُكَ مِنْ خَيْرِهِ وَخَيْرِ مَا صُنِعَ لَهُ',
    latinText:
        'Allaahumma lakal hamdu anta kasautaniihi, as-aluka min khoirihi wa khoiri maa shuni\'a lah.',
    meaningId:
        'Ya Allah, segala puji bagi-Mu yang telah memakaikan pakaian baru ini kepadaku, aku memohon kebaikannya dan kebaikan tujuannya.',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_16',
    number: 16,
    title: 'Doa Melepas Pakaian',
    category: DuaCategory.homeAndDress,
    arabicText: 'بِسْمِ اللَّهِ الَّذِي لَا إِلَهَ إِلَّا هُوَ',
    latinText: 'Bismillaahil-ladzii laa ilaaha illaa huwa.',
    meaningId: 'Dengan menyebut nama Allah yang tiada Tuhan selain Dia.',
    sourceNote: 'HR. At-Tirmidzi & Ibnu Sunni',
  ),
  DuaItem(
    id: 'dua_17',
    number: 17,
    title: 'Doa Ketika Bercermin',
    category: DuaCategory.homeAndDress,
    arabicText: 'اللَّهُمَّ كَمَا حَسَّنْتَ خَلْقِي فَحَسِّنْ خُلُقِي',
    latinText: 'Allaahumma kamaa hassanta kholqii fa hassin khuluqii.',
    meaningId:
        'Ya Allah, sebagaimana Engkau telah membaguskan rupa wajahku, maka baguskanlah pula akhlakku.',
    sourceNote: 'HR. Ahmad',
  ),
  DuaItem(
    id: 'dua_18',
    number: 18,
    title: 'Doa Mendoakan Orang yang Memakai Baju Baru',
    category: DuaCategory.homeAndDress,
    arabicText: 'تُبْلِي وَيُخْلِفُ اللَّهُ تَعَالَى',
    latinText: 'Tublii wa yukhlifullaahu ta\'aalaa.',
    meaningId:
        'Semoga pakaianmu awet dipakai dan Allah menggantinya kelak dengan yang lebih baik.',
    sourceNote: 'HR. Abu Dawud',
  ),
  DuaItem(
    id: 'dua_19',
    number: 19,
    title: 'Doa Meletakkan Pakaian',
    category: DuaCategory.homeAndDress,
    arabicText: 'بِسْمِ اللَّهِ',
    latinText: 'Bismillaah.',
    meaningId:
        'Dengan menyebut nama Allah (sebagai penghalang pandangan jin).',
    sourceNote: 'HR. At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_20',
    number: 20,
    title: 'Doa Menjelang Tidur (Meletakkan Tangan di Pipi)',
    category: DuaCategory.sleepAndWake,
    arabicText: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
    latinText: 'Allaahumma qinii \'adzaabaka yauma tab\'atsu \'ibaadak.',
    meaningId:
        'Ya Allah, lindungilah aku dari azab-Mu pada hari Engkau membangkitkan hamba-hamba-Mu.',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_21',
    number: 21,
    title: 'Doa Ketika Bermimpi Indah',
    category: DuaCategory.sleepAndWake,
    arabicText: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
    latinText: 'Alhamdulillaahi robbil \'aalamiin.',
    meaningId:
        'Segala puji bagi Allah Tuhan semesta alam (mimpi baik berasal dari Allah).',
    sourceNote: 'HR. Al-Bukhari',
  ),
  DuaItem(
    id: 'dua_22',
    number: 22,
    title: 'Doa Ketika Bermimpi Buruk',
    category: DuaCategory.sleepAndWake,
    arabicText:
        'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ وَمِنْ شَرِّ مَا رَأَيْتُ',
    latinText:
        'A\'uudzu billaahi minasy-syaithoonir-rojiim wa min syarri maa ro-ait.',
    meaningId:
        'Aku berlindung kepada Allah dari godaan setan yang terkutuk dan dari keburukan mimpi yang kulihat.',
    sourceNote: 'HR. Muslim',
  ),
  DuaItem(
    id: 'dua_23',
    number: 23,
    title: 'Doa Ketika Terbangun Kaget di Malam Hari',
    category: DuaCategory.sleepAndWake,
    arabicText:
        'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ غَضَبِهِ وَعِقَابِهِ وَشَرِّ عِبَادِهِ',
    latinText:
        'A\'uudzu bi kalimaatillaahit-taammaati min ghodhobihi wa \'iqoobihi wa syarri \'ibaadih.',
    meaningId:
        'Aku berlindung dengan kalimat-kalimat Allah yang sempurna dari murka-Nya, siksa-Nya, dan kejahatan hamba-Nya.',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_24',
    number: 24,
    title: 'Doa Ketika Membalikkan Badan Saat Tidur Malam',
    category: DuaCategory.sleepAndWake,
    arabicText:
        'لَا إِلَهَ إِلَّا اللَّهُ الْوَاحِدُ الْقَهَّارُ، رَبُّ السَّمَاوَاتِ وَالْأَرْضِ وَمَا بَيْنَهُمَا الْعَزِيزُ الْغَفَّارُ',
    latinText:
        'Laa ilaaha illallaahul waahidul qohhaar, robbus-samaawaati wal ardhi wa maa bainahumal \'aziizul ghoffaar.',
    meaningId:
        'Tiada Tuhan selain Allah Yang Maha Esa lagi Maha Perkasa, Tuhan langit dan bumi serta apa yang ada di antara keduanya, Yang Maha Mulia lagi Maha Pengampun.',
    sourceNote: 'HR. An-Nasa\'i & Ibnu Hibban',
  ),
  DuaItem(
    id: 'dua_25',
    number: 25,
    title: 'Doa Ketika Sulit Tidur',
    category: DuaCategory.sleepAndWake,
    arabicText:
        'اللَّهُمَّ غَارَتِ النُّجُومُ وَهَدَأَتِ الْعُيُونُ وَأَنْتَ حَيٌّ قَيُّومٌ، أَنِمْ عَيْنِي وَأَهْدِئْ لَيْلِي',
    latinText:
        'Allaahumma ghoorotin-nujuumu wa hada-atil \'uyuunu wa anta hayyun qoyyuum, anim \'ainii wa ahdi\' lailii.',
    meaningId:
        'Ya Allah, bintang-bintang telah redup dan mata-mata telah tenang sedangkan Engkau Maha Hidup lagi Maha Mengurus; tidurkanlah mataku dan tenangkanlah malamku.',
    sourceNote: 'Ibnu Sunni',
  ),
  DuaItem(
    id: 'dua_26',
    number: 26,
    title: 'Dzikir Pagi Saat Bangun & Memulai Hari',
    category: DuaCategory.sleepAndWake,
    arabicText:
        'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
    latinText:
        'Allaahumma bika ashbahnaa wa bika amsainaa wa bika nahyaa wa bika namuutu wa ilaikan-nusyuur.',
    meaningId:
        'Ya Allah, dengan rahmat-Mu kami memasuki waktu pagi dan waktu petang, dengan-Mu kami hidup dan mati, dan kepada-Mu kami dikumpulkan.',
    sourceNote: 'HR. At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_27',
    number: 27,
    title: 'Doa Sesudah Minum Air',
    category: DuaCategory.eatAndDrink,
    arabicText:
        'الْحَمْدُ لِلَّهِ الَّذِي سَقَانَا عَذْبًا فُرَاتًا بِرَحْمَتِهِ وَلَمْ يَجْعَلْهُ مِلْحًا أُجَاجًا بِذُنُوبِنَا',
    latinText:
        'Alhamdulillaahil-ladzii saqoonaa \'adzban furootan birohmatihi wa lam yaj\'alhu milhan ujaajan bidzunuubinaa.',
    meaningId:
        'Segala puji bagi Allah yang telah memberi kami minum air yang tawar lagi segar dengan rahmat-Nya, dan tidak menjadikannya asin lagi pahit.',
    sourceNote: 'HR. Ibnu Sunni & Ath-Thabrani',
  ),
  DuaItem(
    id: 'dua_28',
    number: 28,
    title: 'Doa Ketika Minum Susu',
    category: DuaCategory.eatAndDrink,
    arabicText: 'اللَّهُمَّ بَارِكْ لَنَا فِيهِ وَزِدْنَا مِنْهُ',
    latinText: 'Allaahumma baarik lanaa fiihi wa zidnaa minhu.',
    meaningId:
        'Ya Allah, berkahilah minuman susu ini bagi kami dan tambahkanlah darinya untuk kami.',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_29',
    number: 29,
    title: 'Doa Ketika Minum Air Zamzam',
    category: DuaCategory.eatAndDrink,
    arabicText:
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا وَاسِعًا وَشِفَاءً مِنْ كُلِّ دَاءٍ',
    latinText:
        'Allaahumma innii as-aluka \'ilman naafi\'an wa rizqon waasi\'an wa syifaa-an min kulli daa\'.',
    meaningId:
        'Ya Allah, aku memohon kepada-Mu ilmu yang bermanfaat, rezeki yang luas, dan kesembuhan dari segala penyakit.',
    sourceNote: 'HR. Ad-Daraquthni',
  ),
  DuaItem(
    id: 'dua_30',
    number: 30,
    title: 'Doa Berbuka Puasa',
    category: DuaCategory.eatAndDrink,
    arabicText:
        'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
    latinText:
        'Dzahabazh-zhoma-u wabtallatil \'uruuqu wa tsabatal ajru in syaa-allaah.',
    meaningId:
        'Telah hilang rasa haus, telah basah kerongkongan, dan semoga pahala tetap diraih insyaAllah.',
    sourceNote: 'HR. Abu Dawud',
  ),
  DuaItem(
    id: 'dua_31',
    number: 31,
    title: 'Doa Untuk Tuan Rumah yang Memberi Makan',
    category: DuaCategory.eatAndDrink,
    arabicText:
        'اللَّهُمَّ بَارِكْ لَهُمْ فِيمَا رَزَقْتَهُمْ وَاغْفِرْ لَهُمْ وَارْحَمْهُمْ',
    latinText:
        'Allaahumma baarik lahum fiimaa rozaqtahum waghfir lahum warhamhum.',
    meaningId:
        'Ya Allah, berkahilah rezeki yang Engkau berikan kepada mereka, ampunilah mereka, dan sayangilah mereka.',
    sourceNote: 'HR. Muslim',
  ),
  DuaItem(
    id: 'dua_32',
    number: 32,
    title: 'Doa Berbuka Puasa di Rumah Orang Lain',
    category: DuaCategory.eatAndDrink,
    arabicText:
        'أَفْطَرَ عِنْدَكُمُ الصَّائِمُونَ وَأَكَلَ طَعَامَكُمُ الْأَبْرَارُ وَصَلَّتْ عَلَيْكُمُ الْمَلَائِكَةُ',
    latinText:
        'Afthoro \'indakumush-shoo-imuuna wa akala tho\'aamakumul abrooru wa shollat \'alaikumul malaa-ikah.',
    meaningId:
        'Semoga orang-orang yang berpuasa berbuka di tempat kalian, orang-orang shalih menyantap hidangan kalian, dan para malaikat mendoakan kalian.',
    sourceNote: 'HR. Abu Dawud',
  ),
  DuaItem(
    id: 'dua_33',
    number: 33,
    title: 'Doa Lupa Membaca Bismillah di Awal Makan',
    category: DuaCategory.eatAndDrink,
    arabicText: 'بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ',
    latinText: 'Bismillaahi awwalahu wa aakhiroh.',
    meaningId: 'Dengan menyebut nama Allah pada awal dan akhirnya.',
    sourceNote: 'HR. Abu Dawud & At-Tirmidzi',
  ),
  DuaItem(
    id: 'dua_34',
    number: 34,
    title: 'Doa Memohon Rezeki yang Halal & Cukup',
    category: DuaCategory.eatAndDrink,
    arabicText:
        'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
    latinText:
        'Allaahummak-finii bihalaalika \'an haroomika wa aghninii bifadhlika \'amman siwaak.',
    meaningId:
        'Ya Allah, cukupkanlah aku dengan rezeki halal-Mu agar terhindar dari yang haram, dan kayakanlah hatiku dengan karunia-Mu.',
    sourceNote: 'HR. At-Tirmidzi',
  ),
];
