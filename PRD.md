# Product Requirements Document (PRD)
**Nama Proyek:** HafidzCeria (Working Title)  
**Platform:** Android & iOS (Flutter)  
**Target Pengguna:** Anak Sekolah Dasar (Usia 6–12 tahun) & Orang Tua  
**Tujuan Dokumen:** Spesifikasi produk, UI/UX, dan arsitektur teknis lengkap sebagai acuan pengembangan di Antigravity.

---

## 1. Ringkasan Produk
**HafidzCeria** adalah aplikasi pendamping tahfidz Al-Qur'an untuk anak SD berbasis Flutter (Android & iOS). Aplikasi ini menggabungkan **Mushaf 15 Baris Standar Indonesia (Ayat Pojok)** dengan **metode hafalan terpandu (Sima'i)**, **animasi balik halaman buku 3D (RTL)**, **gamifikasi** (mini-game, bintang, avatar, dan *daily streak*), serta **pengingat murajaah interaktif**. 

Aplikasi dirancang 100% ramah anak, bekerja secara *offline-first*, tanpa proses login yang rumit, dan memiliki tata letak adaptif yang aman untuk perangkat layar lengkung (*quad-curve display*) seperti **Oppo Reno 12 5G**.

---

## 2. Arsitektur & Tech Stack
* **Framework:** Flutter (Dart terbaru, Null-Safety).
* **State Management:** `flutter_riverpod` (modular, terstruktur, dan mudah diuji).
* **Navigasi:** `go_router`.
* **Penyimpanan Lokal (Offline-First):** `hive` / `isar` atau `sqflite` (progres hafalan, streak, koin, avatar, jadwal alarm) + `shared_preferences` (pengaturan tema, animasi, dan preferensi ringan).
* **Audio Murottal:** `just_audio` (mendukung *looping* per ayat, pengulangan rentang ayat, *sleep timer*, dan kontrol kecepatan baca).
* **Rekam Suara Anak:** `record` (untuk fitur *Self-Check* bacaan anak, disimpan sementara di *local storage*).
* **Efek Suara (SFX):** `audioplayers` atau `just_audio` (efek suara kertas dibalik, klik tombol, dan suara menang kuis).
* **Notifikasi & Alarm:** `flutter_local_notifications` + `timezone`.
* **Animasi Balik Halaman:** Implementasi custom `CustomPainter` / `Transform` 3D RTL atau modifikasi package *page-flip* yang mendukung arah kanan-ke-kiri dan kompatibel dengan `InteractiveViewer`.
* **Cakupan Data MVP & Skalabilitas:**
  * **MVP:** Juz 30 (Halaman 582–604 pada Mushaf 15 Baris Standar Kemenag RI), dibundel *offline* dalam format gambar WebP resolusi tinggi + file JSON koordinat ayat (*bounding box*) untuk *tap-to-play* dan *Mode Tutup Ayat*.
  * **Skalabilitas:** Struktur data wajib mendukung indeks halaman `1–604` agar ekspansi ke 30 Juz (via *on-demand download*) dapat dilakukan di masa depan tanpa merombak arsitektur.

---

## 3. Spesifikasi Fungsional & Fitur Utama

### 3.1. Mushaf 15 Baris & Mode Baca
* **Standar Indonesia (Ayat Pojok):** Menampilkan halaman mushaf 15 baris agar memori visual anak sesuai dengan mushaf cetak di Indonesia.
* **Interaksi Ayat:** Mengetuk area ayat pada gambar mushaf akan menyorot (*highlight*) ayat tersebut dan memutar audio murottal khusus ayat itu.
* **Mode Portrait (1 Halaman):** Navigasi *swipe* RTL (kanan ke kiri) atau tombol panah navigasi di *bottom bar*.
* **Mode Landscape (2 Halaman Kiri–Kanan):**
  * Menggunakan `OrientationBuilder` dan `PageView.builder` dengan arah **RTL**.
  * Halaman ganjil (awal) berada di **kanan**, halaman genap (lanjutan) di **kiri**, menyerupai mushaf fisik terbuka.
  * Wajib membungkus halaman dengan `InteractiveViewer` agar anak dapat melakukan *pinch-to-zoom* jika teks terasa kecil.
* **Kontrol Tahfidz:** Tombol *Play/Pause*, *Repeat Ayat* (1x, 3x, 5x, tak terbatas), *Repeat Rentang Ayat* (misal ayat 1–5), dan tombol **"Tandai Sudah Hafal"** per ayat/surah.

### 3.2. Animasi Balik Halaman 3D (Realistis RTL)
* **Page-Curl / Book Flip RTL:** Transisi antar halaman mushaf menggunakan animasi membalik halaman buku secara realistis dengan arah **RTL (Kanan ke Kiri)**, baik pada mode 1 halaman (*portrait*) maupun 2 halaman (*landscape*).
* **Efek Suara Kertas (Paper Flip SFX):** Memutar efek suara halus kertas dibalik setiap kali halaman berpindah (tersedia tombol *toggle* untuk mematikan suara di pengaturan).
* **Anti-Bentrok Gestur & Performa:** Animasi balik halaman wajib nonaktif sementara saat pengguna sedang melakukan *pinch-to-zoom* (`InteractiveViewer`), serta tersedia opsi di pengaturan untuk beralih ke mode geser biasa (*slide*) demi performa maksimal di perangkat kelas menengah ke bawah.

### 3.3. Metode Hafalan Terpandu (Mode Dengarkan / Sima'i & Target)
* **Pemilihan Target Hafalan:** Sebelum memulai sesi, anak/orang tua dapat memilih target:
  * **Per Ayat:** Memilih rentang ayat tertentu (misal: Ayat 1–5).
  * **Setengah Halaman:** Membagi halaman 15 baris menjadi bagian atas (baris 1–7) atau bawah (baris 8–15).
  * **1 Halaman Penuh:** Langsung mengunci 1 halaman penuh sebagai target sesi.
* **Mode Dengarkan (Sima'i Timer):**
  * Anak dapat memilih durasi mendengarkan: **5 menit, 10 menit, 15 menit, atau 30 menit** (juga berfungsi sebagai *sleep timer* sebelum tidur).
  * Audio murottal akan memutar dan mengulang (*loop*) secara otomatis khusus pada ayat/halaman yang ditargetkan selama timer berjalan, disertai animasi progres waktu yang ramah anak.
* **Alur Sesi Otomatis:** Setelah timer selesai, muncul *pop-up* penyemangat dari maskot untuk langsung menguji hafalan lewat **Mode Tutup Ayat** atau **Rekam Suara**, lalu memberikan hadiah Bintang dan memperbarui *Daily Streak*.

### 3.4. Fitur Pendukung Tahfidz Anak
* **Mode Tutup Ayat (Uji Hafalan Mandiri):** Tombol khusus di halaman mushaf untuk menutupi teks ayat menggunakan *overlay* buram (*blur*) atau stiker awan lucu (berdasarkan data koordinat ayat), hanya menyisakan nomor ayat. Anak mengetuk area tertutup untuk mengintip/membuka ayat saat mengecek hafalan.
* **Pilihan Qari Suara Anak-Anak:** Menyediakan pilihan qari bersuara anak (contoh: *Muhammad Thaha Al-Junayd* atau *Ahmad Saud*) sebagai *default* agar anak SD lebih mudah meniru irama dan makhraj, selain opsi qari dewasa.
* **Rekam Suara Sendiri (*Self-Check*):** Tombol mikrofon di halaman mushaf untuk merekam bacaan anak secara lokal, lalu memutarnya kembali agar anak atau orang tua bisa membandingkannya langsung dengan suara Qari.
* **Tema Kertas Mushaf:** Menyediakan 3 pilihan latar belakang halaman mushaf yang ramah mata: **Putih Bersih**, **Krem/Sepia** (seperti kertas mushaf cetak), dan **Mode Malam** (gelap).

### 3.5. Sistem Streak & Gamifikasi
* **Daily Streak (Api Semangat):**
  * Streak bertambah `+1 hari` jika anak menyelesaikan minimal 1 sesi murajaah (mendengar/membaca minimal 1 target hafalan atau menyelesaikan 1 kuis harian).
  * Menampilkan indikator api (*flame icon*) di Beranda beserta jumlah hari berturut-turut.
  * **Streak Freeze (Pelindung Streak):** Anak dapat membeli item pelindung streak menggunakan Bintang/Koin agar streak tidak langsung hangus jika suatu hari lupa membuka aplikasi.
* **Bintang & Koin:** Didapat dari menandai hafalan baru, menyelesaikan sesi Sima'i, dan memenangkan mini-game.
* **Koleksi Avatar & Badge:** Bintang dapat ditukar untuk membuka avatar karakter anak muslim/muslimah yang ceria serta *badge* pencapaian (contoh: *Penakluk An-Naba*, *Pejuang 7 Hari Streak*).

### 3.6. Mini-Game & Kuis Interaktif
1. **Sambung Ayat:** Audio memutar satu ayat (atau menampilkan teksnya), anak memilih lanjutan ayat yang benar dari 3–4 pilihan kartu warna-warni.
2. **Tebak Nama Surah:** Audio memutar potongan ayat acak dari surah yang sudah dipelajari, anak menebak nama surahnya.
3. **Susun Puzzle Ayat:** Potongan kata/frasa dari satu ayat diacak dalam bentuk balok warna-warni; anak mengetuk/menyeret balok untuk menyusunnya menjadi ayat yang benar.

### 3.7. Alarm / Notifikasi Murajaah ("Woi Murajaah!")
* **Gaya Bahasa Ramah Anak:** Notifikasi tampil dengan persona maskot ceria (contoh: *"Woi, waktunya murajaah 5 menit yuk! Api streak-mu jangan sampai padam!"*).
* **Jadwal Kustom:** Mendukung lebih dari satu jadwal harian (misal: Ba'da Subuh dan Ba'da Maghrib).
* **Konfigurasi Platform:**
  * **Android:** Menggunakan `AndroidScheduleMode.exactAllowWhileIdle` dengan *custom notification sound* ceria dan izin `SCHEDULE_EXACT_ALARM`.
  * **iOS:** Menggunakan notifikasi lokal terjadwal dengan *custom sound* berdurasi maksimal 30 detik sesuai batasan sistem Apple.

### 3.8. Profil & Mode Orang Tua (Tanpa Login)
* **Langsung Pakai:** Tidak memerlukan registrasi/login di awal. Anak cukup memasukkan nama panggilan dan memilih avatar awal.
* **Mode Orang Tua (Dilindungi PIN 4 Digit):**
  * Melihat ringkasan progres hafalan (jumlah surah hafal, riwayat streak, skor kuis).
  * Mengatur jadwal alarm murajaah dan target harian anak.

---

## 4. Pedoman UI/UX & Adaptasi Layar Lengkung (Curved Screen)

### 4.1. Design System Anak-Anak
* **Palet Warna:**
  * Background Utama: `#FFFDF5` (Cream lembut)
  * Primary: `#2EC4B6` (Hijau Mint)
  * Secondary: `#FFBF69` (Kuning Hangat)
  * Accent: `#FF9F1C` (Oranye Ceria)
  * Teks Utama: `#2B2D42` (Biru Gelap Lembut)
* **Tipografi:**
  * Latin: **Fredoka** atau **Nunito** (tebal, membulat, mudah dibaca anak).
  * Arab: **LPMQ Isep Misbah** atau **Amiri** (harakat jelas dan tegas).
* **Komponen:** Sudut kartu membulat besar (`borderRadius: 20–24`), tombol besar (*minimum touch target* `48x48 dp`), ikon visual dominan, dan animasi mikro ceria.

### 4.2. Aturan Wajib Curved-Screen Safe Layout (Target: Oppo Reno 12 5G & Sejenisnya)
Untuk mencegah distorsi teks di tepi layar lengkung (*quad-curve*) dan bentrokan dengan *gesture back* sistem (ColorOS / Android Gesture):
1. **Wajib `SafeArea`:** Setiap halaman wajib dibungkus `SafeArea` (baik *portrait* maupun *landscape*) untuk menghindari *punch-hole* kamera depan dan *home indicator* bawah.
2. **Horizontal Safe Padding Ekstra:** Terapkan padding horizontal minimum **`20.0 dp`** pada seluruh kontainer utama, kartu menu, dan tombol interaktif agar tidak ada elemen yang jatuh ke area lengkungan layar.
3. **Bingkai Aman Mushaf (*Flat Zone*):** Pada tampilan Mushaf 15 baris (baik 1 halaman maupun 2 halaman *landscape*), beri margin/bingkai tepi kiri-kanan minimal `12–16 dp` agar huruf Arab paling pinggir tetap berada di zona datar layar.
4. **Hindari Edge-Swipe Kustom:** Jangan menempatkan tombol aksi penting tepat menempel di tepi kiri/kanan layar. Navigasi halaman mushaf mengandalkan *swipe* di area tengah layar atau tombol panah di *bottom bar*.

---

## 5. Struktur Folder (Feature-First)
```text
lib/
├── core/
│   ├── constants/       # Warna, CurvedSafePadding, path aset
│   ├── theme/           # ThemeData (Fredoka/Nunito, tema kertas mushaf)
│   └── utils/           # Helper notifikasi, audio, tanggal streak
├── features/
│   ├── home/            # Beranda, widget streak, maskot, menu utama
│   ├── mushaf/          # Viewer 15 baris, 3D flip RTL, landscape 2 hal, tutup ayat, rekam suara
│   ├── simai/           # Metode hafalan terpandu (target ayat/hal & timer dengarkan)
│   ├── games/           # Sambung Ayat, Tebak Surah, Puzzle Ayat
│   ├── reminder/        # Pengaturan alarm "Woi Murajaah!"
│   ├── gamification/    # Bintang, Avatar Shop, Badges, Streak & Streak Freeze
│   └── parent_mode/     # PIN lock, laporan progres anak
└── main.dart