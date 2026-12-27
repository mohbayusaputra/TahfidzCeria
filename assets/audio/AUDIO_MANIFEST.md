# Manifest Referensi Audio Lokal Terstruktur — TahfidzCeria

Dokumen ini berisi daftar lengkap nama berkas rekaman audio MP3 asli (`<id>.mp3`) untuk fitur **Studio Lafal Ceria** dan **100 Doa Harian Anak**.

## Cara Kerja Deteksi Otomatis (`StructuredArabicAudioService`)

Aplikasi memeriksa keberadaan berkas MP3 di `AssetManifest` secara otomatis saat dijalankan (tanpa perlu mengubah kode Dart apa pun):

1. **Jika berkas `<id>.mp3` sudah ada & valid (`> 256 bytes`)** di folder yang sesuai:
   - Aplikasi otomatis memutar rekaman MP3 lokal tersebut memakai `just_audio`.
   - Indikator visual di layar berubah menjadi **"Audio MP3 Lokal Tersedia (`<id>.mp3`)"**.
2. **Jika berkas `<id>.mp3` belum diisi**:
   - Aplikasi otomatis memakai **Fallback TTS Arab** dengan teks Arab berharakat penuh (`ttsArabicText`) yang telah disanitasi.
   - Indikator visual di layar menampilkan **"Mode Panduan/Fallback TTS Arab • Menunggu `<id>.mp3`"**.

> **Catatan Format Rekaman yang Disarankan:**
> - Format: MP3 (`44.1 kHz`, `64–128 kbps`, Mono/Stereo)
> - Trim hening di awal & akhir (`< 150 ms`) agar respons ketukan tombol terasa instan.

---

## 1. Studio Lafal Ceria (`assets/audio/lafal/<id>.mp3`) — Total 30 File

Letakkan berkas MP3 di dalam direktori: `assets/audio/lafal/`

### A. Jenjang 1 — Huruf & Makhraj (12 File)

| No | Nama File MP3 | Judul Materi | Lafaz Arab Berharakat | Panduan Pelafalan |
|---:|---|---|---|---|
| 1 | `lafal_h01.mp3` | Hamzah vs 'Ain (أ - ع) | `أَ ، عَ ، إِ ، عِ` | A - 'A - I - 'I |
| 2 | `lafal_h02.mp3` | Ha' Bersih vs Ha' Dada (ح - هـ) | `حَ ، هَ ، حِ ، هُ` | Ha (tipis bersih) - Ha (dada) |
| 3 | `lafal_h03.mp3` | Tsa' Ujung Lidah (ثَ ثِ ثُ) | `ثَ ، ثِ ، ثُ` | Tsa - Tsi - Tsu |
| 4 | `lafal_h04.mp3` | Bedakan Sin & Syin (س - ش) | `سَ ، شَ ، سِ ، شُ` | Sa - Sya - Si - Syu |
| 5 | `lafal_h05.mp3` | Shad Tebal vs Sin Tipis (ص - س) | `صَ ، سَ ، صُ ، سُ` | Sho (tebal bulat) - Sa (tipis) |
| 6 | `lafal_h06.mp3` | Tiga Sekawan Dzal, Zay & Zha' (ذ - ز - ظ) | `ذَ ، زَ ، ظَ` | Dza - Za - Zho |
| 7 | `lafal_h07.mp3` | Qaf Pangkal Lidah vs Kaf (ق - ك) | `قَ ، كَ ، قِ ، كُ` | Qo (dalam) - Ka (ringan) |
| 8 | `lafal_h08.mp3` | Tha' Tebal vs Ta' Tipis (ط - ت) | `طَ ، تَ ، طِ ، تِ` | Tho (kuat) - Ta (ringan) |
| 9 | `lafal_h09.mp3` | Dhad Sisi Lidah vs Dal (ض - د) | `ضَ ، دَ ، ضِ ، دُ` | Dho (sisi lidah) - Da (ujung lidah) |
| 10 | `lafal_h10.mp3` | Ghain & Kha' Tenggorokan Atas (غ - خ) | `غَ ، خَ ، غُ ، خِ` | Gho - Kho - Ghu - Khi |
| 11 | `lafal_h11.mp3` | Ra' Tebal & Ra' Tipis (رَ - رِ - رُ) | `رَ ، رِ ، رُ` | Ro (tebal) - Ri (tipis) - Ru (tebal) |
| 12 | `lafal_h12.mp3` | Huruf Bibir Fa, Ba, Mim & Waw (ف ب م و) | `فَ ، بَ ، مَ ، وَ` | Fa - Ba - Ma - Wa |

### B. Jenjang 2 — Potongan Kata Bertajwid (10 File)

| No | Nama File MP3 | Judul Materi | Lafaz Arab Berharakat | Panduan Pelafalan |
|---:|---|---|---|---|
| 13 | `lafal_k01.mp3` | Dengung Mim Tasydid (عَمَّ) | `عَمَّ يَتَسَاءَلُونَ` | 'Am-ma yatasaa-aluun |
| 14 | `lafal_k02.mp3` | Dengung Nun Tasydid (النَّاسِ) | `بِرَبِّ النَّاسِ` | Birobbin-naas |
| 15 | `lafal_k03.mp3` | Pantulan Qalqalah Dal (أَحَدٌ) | `اللَّهُ أَحَدٌ` | Allaahu ahad(e) |
| 16 | `lafal_k04.mp3` | Pantulan Qalqalah Qaf (الْفَلَقِ) | `بِرَبِّ الْفَلَقِ` | Birobbil falaq(e) |
| 17 | `lafal_k05.mp3` | Qalqalah Tengah Kata (يَلِدْ - يُولَدْ) | `لَمْ يَلِدْ وَلَمْ يُولَدْ` | Lam yalid wa lam yuulad |
| 18 | `lafal_k06.mp3` | Samar Ikhfa' Hakiki (مِنْ شَرِّ) | `مِنْ شَرِّ مَا خَلَقَ` | Minng-syarri maa kholaq |
| 19 | `lafal_k07.mp3` | Lebur Idgham Bighunnah (لَهَبٍ وَتَبَّ) | `أَبِي لَهَبٍ وَتَبَّ` | Abii lahabiw-watabb |
| 20 | `lafal_k08.mp3` | Jelas Izhar Halqi (كُفُوًا أَحَدٌ) | `كُفُوًا أَحَدٌ` | Kufuwan ahad |
| 21 | `lafal_k09.mp3` | Ayunan Mad Panjang (جَاءَ نَصْرُ اللَّهِ) | `إِذَا جَاءَ نَصْرُ اللَّهِ` | Idzaa jaa-a nashrullaah |
| 22 | `lafal_k10.mp3` | Kokohnya Ash-Shamad (اللَّهُ الصَّمَدُ) | `اللَّهُ الصَّمَدُ` | Allaahush-shomad(e) |

### C. Jenjang 3 — Ayat Pendek Tartil (8 File)

| No | Nama File MP3 | Judul Materi | Lafaz Arab Berharakat | Panduan Pelafalan |
|---:|---|---|---|---|
| 23 | `lafal_a01.mp3` | Surah Al-Ikhlas • Ayat 1 | `قُلْ هُوَ اللَّهُ أَحَدٌ` | Qul huwallaahu ahad. |
| 24 | `lafal_a02.mp3` | Surah Al-Ikhlas • Ayat 4 | `وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ` | Wa lam yakul-lahuu kufuwan ahad. |
| 25 | `lafal_a03.mp3` | Surah Al-Falaq • Ayat 1 | `قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ` | Qul a'uudzu birobbil falaq. |
| 26 | `lafal_a04.mp3` | Surah An-Nas • Ayat 1 | `قُلْ أَعُوذُ بِرَبِّ النَّاسِ` | Qul a'uudzu birobbin-naas. |
| 27 | `lafal_a05.mp3` | Surah Al-Kafirun • Ayat 1 | `قُلْ يَا أَيُّهَا الْكَافِرُونَ` | Qul yaa ayyuhal kaafiruun. |
| 28 | `lafal_a06.mp3` | Surah Al-Kafirun • Ayat 6 | `لَكُمْ دِينُكُمْ وَلِيَ دِينِ` | Lakum diinukum wa liya diin. |
| 29 | `lafal_a07.mp3` | Surah An-Naba' • Ayat 2 | `عَنِ النَّبَإِ الْعَظِيمِ` | 'Anin-naba-il 'azhiim. |
| 30 | `lafal_a08.mp3` | Surah An-Naba' • Ayat 6 | `أَلَمْ نَجْعَلِ الْأَرْضَ مِهَادًا` | Alam naj'alil ardho mihaadaa. |

---

## 2. 100 Doa Harian Anak (`assets/audio/duas/<id>.mp3`) — Total 100 File

Letakkan berkas MP3 di dalam direktori: `assets/audio/duas/`

| No | Nama File MP3 | Judul Doa | Lafaz Arab yang Dibaca |
|---:|---|---|---|
| 1 | `dua_01.mp3` | Doa Kelapangan Hati Sebelum Belajar | `رَبِّ اشْرَحْ لِي صَدْرِي` |
| 2 | `dua_02.mp3` | Doa Kasih Sayang Untuk Kedua Orang Tua | `رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا` |
| 3 | `dua_03.mp3` | Doa Sebelum Makan | `بِسْمِ اللَّهِ ، بِسْمِ اللَّهِ فِي أَوَّلِهِ وَآخِرِهِ` |
| 4 | `dua_04.mp3` | Doa Sesudah Makan | `الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ` |
| 5 | `dua_05.mp3` | Doa Sebelum Tidur | `بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا` |
| 6 | `dua_06.mp3` | Doa Bangun Tidur | `الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ` |
| 7 | `dua_07.mp3` | Doa Masuk Masjid | `بِسْمِ اللَّهِ وَالصَّلَاةُ وَالسَّلَامُ عَلَىٰ رَسُولِ اللَّهِ ، اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ` |
| 8 | `dua_08.mp3` | Doa Keluar Masjid | `بِسْمِ اللَّهِ وَالصَّلَاةُ وَالسَّلَامُ عَلَىٰ رَسُولِ اللَّهِ ، اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ` |
| 9 | `dua_09.mp3` | Doa Keluar Rumah | `بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ` |
| 10 | `dua_10.mp3` | Doa Masuk Kamar Mandi / WC | `اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ` |
| 11 | `dua_11.mp3` | Doa Keluar Kamar Mandi / WC | `غُفْرَانَكَ` |
| 12 | `dua_12.mp3` | Doa Kebaikan Dunia & Akhirat (Sapu Jagat) | `رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ` |
| 13 | `dua_13.mp3` | Doa Masuk Rumah | `بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا` |
| 14 | `dua_14.mp3` | Doa Memakai Pakaian | `الْحَمْدُ لِلَّهِ الَّذِي كَسَانِي هَذَا الثَّوْبَ وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ` |
| 15 | `dua_15.mp3` | Doa Memakai Pakaian Baru | `اللَّهُمَّ لَكَ الْحَمْدُ أَنْتَ كَسَوْتَنِيهِ، أَسْأَلُكَ مِنْ خَيْرِهِ وَخَيْرِ مَا صُنِعَ لَهُ` |
| 16 | `dua_16.mp3` | Doa Melepas Pakaian | `بِسْمِ اللَّهِ الَّذِي لَا إِلَهَ إِلَّا هُوَ` |
| 17 | `dua_17.mp3` | Doa Ketika Bercermin | `اللَّهُمَّ كَمَا حَسَّنْتَ خَلْقِي فَحَسِّنْ خُلُقِي` |
| 18 | `dua_18.mp3` | Doa Mendoakan Orang yang Memakai Baju Baru | `تُبْلِي وَيُخْلِفُ اللَّهُ تَعَالَى` |
| 19 | `dua_19.mp3` | Doa Meletakkan Pakaian | `بِسْمِ اللَّهِ` |
| 20 | `dua_20.mp3` | Doa Menjelang Tidur (Meletakkan Tangan di Pipi) | `اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ` |
| 21 | `dua_21.mp3` | Doa Ketika Bermimpi Indah | `الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ` |
| 22 | `dua_22.mp3` | Doa Ketika Bermimpi Buruk | `أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ وَمِنْ شَرِّ مَا رَأَيْتُ` |
| 23 | `dua_23.mp3` | Doa Ketika Terbangun Kaget di Malam Hari | `أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ غَضَبِهِ وَعِقَابِهِ وَشَرِّ عِبَادِهِ` |
| 24 | `dua_24.mp3` | Doa Ketika Membalikkan Badan Saat Tidur Malam | `لَا إِلَهَ إِلَّا اللَّهُ الْوَاحِدُ الْقَهَّارُ، رَبُّ السَّمَاوَاتِ وَالْأَرْضِ وَمَا بَيْنَهُمَا الْعَزِيزُ الْغَفَّارُ` |
| 25 | `dua_25.mp3` | Doa Ketika Sulit Tidur | `اللَّهُمَّ غَارَتِ النُّجُومُ وَهَدَأَتِ الْعُيُونُ وَأَنْتَ حَيٌّ قَيُّومٌ، أَنِمْ عَيْنِي وَأَهْدِئْ لَيْلِي` |
| 26 | `dua_26.mp3` | Dzikir Pagi Saat Bangun & Memulai Hari | `اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ` |
| 27 | `dua_27.mp3` | Doa Sesudah Minum Air | `الْحَمْدُ لِلَّهِ الَّذِي سَقَانَا عَذْبًا فُرَاتًا بِرَحْمَتِهِ وَلَمْ يَجْعَلْهُ مِلْحًا أُجَاجًا بِذُنُوبِنَا` |
| 28 | `dua_28.mp3` | Doa Ketika Minum Susu | `اللَّهُمَّ بَارِكْ لَنَا فِيهِ وَزِدْنَا مِنْهُ` |
| 29 | `dua_29.mp3` | Doa Ketika Minum Air Zamzam | `اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا وَاسِعًا وَشِفَاءً مِنْ كُلِّ دَاءٍ` |
| 30 | `dua_30.mp3` | Doa Berbuka Puasa | `ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ` |
| 31 | `dua_31.mp3` | Doa Untuk Tuan Rumah yang Memberi Makan | `اللَّهُمَّ بَارِكْ لَهُمْ فِيمَا رَزَقْتَهُمْ وَاغْفِرْ لَهُمْ وَارْحَمْهُمْ` |
| 32 | `dua_32.mp3` | Doa Berbuka Puasa di Rumah Orang Lain | `أَفْطَرَ عِنْدَكُمُ الصَّائِمُونَ وَأَكَلَ طَعَامَكُمُ الْأَبْرَارُ وَصَلَّتْ عَلَيْكُمُ الْمَلَائِكَةُ` |
| 33 | `dua_33.mp3` | Doa Lupa Membaca Bismillah di Awal Makan | `بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ` |
| 34 | `dua_34.mp3` | Doa Memohon Rezeki yang Halal & Cukup | `اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ` |
| 35 | `dua_35.mp3` | Doa Memohon Tambahan Ilmu | `رَبِّ زِدْنِي عِلْمًا` |
| 36 | `dua_36.mp3` | Doa Agar Lancar Berbicara & Menghafal | `وَاحْلُلْ عُقْدَةً مِنْ لِسَانِي يَفْقَهُوا قَوْلِي` |
| 37 | `dua_37.mp3` | Doa Memohon Ilmu Bermanfaat & Amal Diterima | `اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا` |
| 38 | `dua_38.mp3` | Doa Sesudah Belajar / Penutup Majelis | `سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَسْتَغْفِرُكَ وَأَتُوبُ إِلَيْكَ` |
| 39 | `dua_39.mp3` | Doa Agar Dimudahkan Urusan Sulit | `اللَّهُمَّ لَا سَهْلَ إِلَّا مَا جَعَلْتَهُ سَهْلًا، وَأَنْتَ تَجْعَلُ الْحَزْنَ إِذَا شِئْتَ سَهْلًا` |
| 40 | `dua_40.mp3` | Doa Keteguhan Hati di Atas Agama | `يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ` |
| 41 | `dua_41.mp3` | Doa Memohon Petunjuk & Ketakwaan | `اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى` |
| 42 | `dua_42.mp3` | Doa Memohon Pemahaman Agama (Fiqih) | `اللَّهُمَّ فَقِّهْنِي فِي الدِّينِ وَعَلِّمْنِي التَّأْوِيلَ` |
| 43 | `dua_43.mp3` | Doa Agar Dijauhkan dari Rasa Malas | `اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ` |
| 44 | `dua_44.mp3` | Doa Memohon Cahaya di Dalam Hati | `اللَّهُمَّ اجْعَلْ فِي قَلْبِي نُورًا وَفِي لِسَانِي نُورًا` |
| 45 | `dua_45.mp3` | Doa Agar Tidak Mudah Lupa Hafalan | `رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا` |
| 46 | `dua_46.mp3` | Doa Sebelum Berwudhu | `بِسْمِ اللَّهِ` |
| 47 | `dua_47.mp3` | Doa Sesudah Berwudhu | `أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ، اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ` |
| 48 | `dua_48.mp3` | Doa Berjalan Menuju Masjid | `اللَّهُمَّ اجْعَلْ فِي قَلْبِي نُورًا وَاجْعَلْ فِي سَمْعِي نُورًا وَاجْعَلْ فِي بَصَرِي نُورًا` |
| 49 | `dua_49.mp3` | Doa Sesudah Mendengar Adzan | `اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ وَالصَّلَاةِ الْقَائِمَةِ، آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ` |
| 50 | `dua_50.mp3` | Bacaan Antara Adzan dan Iqamah | `اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ` |
| 51 | `dua_51.mp3` | Doa Iftitah Ringkas dalam Sholat | `سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، وَتَبَارَكَ اسْمُكَ، وَتَعَالَى جَدُّكَ، وَلَا إِلَهَ غَيْرُكَ` |
| 52 | `dua_52.mp3` | Bacaan Ruku' dalam Sholat | `سُبْحَانَ رَبِّيَ الْعَظِيمِ` |
| 53 | `dua_53.mp3` | Bacaan Bangkit dari Ruku' (I'tidal) | `سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ ، رَبَّنَا وَلَكَ الْحَمْدُ` |
| 54 | `dua_54.mp3` | Bacaan Sujud dalam Sholat | `سُبْحَانَ رَبِّيَ الْأَعْلَى` |
| 55 | `dua_55.mp3` | Doa Duduk di Antara Dua Sujud | `رَبِّ اغْفِرْ لِي وَارْحَمْنِي وَاجْبُرْنِي وَارْفَعْنِي وَارْزُقْنِي وَاهْدِنِي وَعَافِنِي` |
| 56 | `dua_56.mp3` | Dzikir Pertama Sesudah Salam Sholat | `أَسْتَغْفِرُ اللَّهَ ، أَسْتَغْفِرُ اللَّهَ ، أَسْتَغْفِرُ اللَّهَ ، اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ` |
| 57 | `dua_57.mp3` | Doa Agar Rajin Berdzikir & Bersyukur | `اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ` |
| 58 | `dua_58.mp3` | Doa Sujud Tilawah Saat Membaca Ayat Sajdah | `سَجَدَ وَجْهِي لِلَّذِي خَلَقَهُ وَشَقَّ سَمْعَهُ وَبَصَرَهُ بِحَوْلِهِ وَقُوَّتِهِ` |
| 59 | `dua_59.mp3` | Shalawat Nabi Ringkas | `اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ` |
| 60 | `dua_60.mp3` | Doa Sesudah Khatam / Selesai Membaca Al-Qur'an | `اللَّهُمَّ ارْحَمْنِي بِالْقُرْآنِ وَاجْعَلْهُ لِي إِمَامًا وَنُورًا وَهُدًى وَرَحْمَةً` |
| 61 | `dua_61.mp3` | Bacaan Ketika Bersin | `الْحَمْدُ لِلَّهِ` |
| 62 | `dua_62.mp3` | Doa Menjawab Teman yang Bersin | `يَرْحَمُكَ اللَّهُ` |
| 63 | `dua_63.mp3` | Balasan Doa Saat Didoakan Ketika Bersin | `يَهْدِيكُمُ اللَّهُ وَيُصْلِحُ بَالَكُمْ` |
| 64 | `dua_64.mp3` | Doa Berterima Kasih atas Kebaikan Orang Lain | `جَزَاكَ اللَّهُ خَيْرًا` |
| 65 | `dua_65.mp3` | Doa Menjenguk Teman atau Keluarga yang Sakit | `لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ` |
| 66 | `dua_66.mp3` | Doa Kesembuhan untuk Orang Sakit | `اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَأْسَ، اشْفِ أَنْتَ الشَّافِي لَا شِفَاءَ إِلَّا شِفَاؤُكَ شِفَاءً لَا يُغَادِرُ سَقَمًا` |
| 67 | `dua_67.mp3` | Doa Ketika Merasa Marah | `أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ` |
| 68 | `dua_68.mp3` | Ucapan Salam Lengkap Saat Bertemu Sesama Muslim | `السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ` |
| 69 | `dua_69.mp3` | Doa Memohon Akhlak yang Mulia | `اللَّهُمَّ اهْدِنِي لِأَحْسَنِ الْأَخْلَاقِ لَا يَهْدِي لِأَحْسَنِهَا إِلَّا أَنْتَ` |
| 70 | `dua_70.mp3` | Doa Keluarga Sakinah & Anak Shalih | `رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا` |
| 71 | `dua_71.mp3` | Doa Ketika Melihat Sesuatu yang Menakjubkan | `مَا شَاءَ اللَّهُ لَا قُوَّةَ إِلَّا بِاللَّهِ ، اللَّهُمَّ بَارِكْ فِيهِ` |
| 72 | `dua_72.mp3` | Doa Ketika Mendapat Kabar Gembira | `الْحَمْدُ لِلَّهِ الَّذِي بِنِعْمَتِهِ تَتِمُّ الصَّالِحَاتُ` |
| 73 | `dua_73.mp3` | Doa Ketika Mengalami Hal yang Kurang Disukai | `الْحَمْدُ لِلَّهِ عَلَى كُلِّ حَالٍ` |
| 74 | `dua_74.mp3` | Doa Masuk Pasar atau Pusat Keramaian | `لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ يُحْيِي وَيُمِيتُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ` |
| 75 | `dua_75.mp3` | Doa Memohon Ampunan untuk Diri & Kaum Mukminin | `رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ` |
| 76 | `dua_76.mp3` | Doa Naik Kendaraan Darat | `سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ` |
| 77 | `dua_77.mp3` | Doa Naik Kapal / Kendaraan Laut | `بِسْمِ اللَّهِ مَجْرَاهَا وَمُرْسَاهَا إِنَّ رَبِّي لَغَفُورٌ رَحِيمٌ` |
| 78 | `dua_78.mp3` | Doa Bepergian Jauh (Safar) | `اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى وَمِنَ الْعَمَلِ مَا تَرْضَى` |
| 79 | `dua_79.mp3` | Doa Ketika Kembali Pulang dari Bepergian | `آيِبُونَ تَائِبُونَ عَابِدُونَ لِرَبِّنَا حَامِدُونَ` |
| 80 | `dua_80.mp3` | Doa Singgah di Suatu Tempat Baru | `أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ` |
| 81 | `dua_81.mp3` | Doa Masuk Kota atau Desa Tujuan | `اللَّهُمَّ بَارِكْ لَنَا فِيهَا وَارْزُقْنَا جَنَاهَا` |
| 82 | `dua_82.mp3` | Doa Ketika Turun Hujan | `اللَّهُمَّ صَيِّبًا نَافِعًا` |
| 83 | `dua_83.mp3` | Doa Setelah Hujan Reda | `مُطِرْنَا بِفَضْلِ اللَّهِ وَرَحْمَتِهِ` |
| 84 | `dua_84.mp3` | Doa Ketika Mendengar Suara Petir | `سُبْحَانَ الَّذِي يُسَبِّحُ الرَّعْدُ بِحَمْدِهِ وَالْمَلَائِكَةُ مِنْ خِيفَتِهِ` |
| 85 | `dua_85.mp3` | Doa Ketika Angin Bertiup Kencang | `اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَهَا وَأَعُوذُ بِكَ مِنْ شَرِّهَا` |
| 86 | `dua_86.mp3` | Doa Ketika Melihat Bulan Sabit Baru (Hilal) | `اللَّهُمَّ أَهِلَّهُ عَلَيْنَا بِالْيُمْنِ وَالْإِيمَانِ وَالسَّلَامَةِ وَالْإِسْلَامِ` |
| 87 | `dua_87.mp3` | Doa Ketika Mendengar Ayam Berkokok di Pagi Hari | `اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ` |
| 88 | `dua_88.mp3` | Doa Ketika Melihat Buah Pertama yang Matang | `اللَّهُمَّ بَارِكْ لَنَا فِي ثَمَرِنَا وَبَارِكْ لَنَا فِي مَدِينَتِنَا` |
| 89 | `dua_89.mp3` | Doa Saat Jalan Menanjak & Menurun | `اللَّهُ أَكْبَرُ ، سُبْحَانَ اللَّهِ` |
| 90 | `dua_90.mp3` | Doa Kesehatan Badan, Pendengaran & Penglihatan | `اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي` |
| 91 | `dua_91.mp3` | Doa Perlindungan untuk Anak (Doa Nabi untuk Hasan & Husain) | `أُعِيذُكُمَا بِكَلِمَاتِ اللَّهِ التَّامَّةِ مِنْ كُلِّ شَيْطَانٍ وَهَامَّةٍ وَمِنْ كُلِّ عَيْنٍ لَامَّةٍ` |
| 92 | `dua_92.mp3` | Doa Ketika Bagian Tubuh Terasa Sakit | `بِسْمِ اللَّهِ ، بِسْمِ اللَّهِ ، بِسْمِ اللَّهِ ، أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ` |
| 93 | `dua_93.mp3` | Doa Ketika Sedih atau Gelisah (Doa Nabi Yunus) | `لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ` |
| 94 | `dua_94.mp3` | Doa Ketika Tertimpa Musibah Kecil maupun Besar | `إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ، اللَّهُمَّ أْجُرْنِي فِي مُصِيبَتِي وَأَخْلِفْ لِي خَيْرًا مِنْهَا` |
| 95 | `dua_95.mp3` | Dzikir Pagi & Petang Pelindung Segala Bahaya | `بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ` |
| 96 | `dua_96.mp3` | Ikrar Ridha kepada Allah, Islam & Nabi Muhammad | `رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ نَبِيًّا وَرَسُولًا` |
| 97 | `dua_97.mp3` | Kalimat Ringan di Lisan Namun Berat di Timbangan Amal | `سُبْحَانَ اللَّهِ وَبِحَمْدِهِ ، سُبْحَانَ اللَّهِ الْعَظِيمِ` |
| 98 | `dua_98.mp3` | Doa Memohon Surga & Berlindung dari Api Neraka | `اللَّهُمَّ إِنِّي أَسْأَلُكَ الْجَنَّةَ وَأَعُوذُ بِكَ مِنَ النَّارِ` |
| 99 | `dua_99.mp3` | Doa Malam Kemuliaan (Lailatul Qadar) & Ampunan | `اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي` |
| 100 | `dua_100.mp3` | Doa Syukur Nikmat & Amal Shalih (Doa Nabi Sulaiman) | `رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَى وَالِدَيَّ وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ` |
