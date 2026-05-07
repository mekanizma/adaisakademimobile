# API Entegrasyon ve Ekran Esleme Raporu

Bu rapor, `v1.json` OpenAPI dokumani baz alinarak Flutter uygulamasinin mevcut ekranlariyla endpoint eslesmesini ve eksik veri ihtiyaclarini ozetler.

## Yapilan Revizyonlar

- API base adresi uygulama tarafinda `https://api.adaisakademi.com` olarak sabitlendi (`ApiClient`).
- Login ekrani demo yerine gercek `POST /SystemUsers/Login` endpointine baglandi.
- Token alindiginda ilgili providerlar API'den veri cekmeye calisacak sekilde guncellendi:
  - Is ilanlari: `POST /JobPostings/ListOpen`
  - Basvurularim: `POST /JobApplications/MyApplications`
  - Kurumsal ilanlar: `POST /JobPostings/ListByEmployer`
  - Kurumsal aday listesi: `POST /JobApplications/List` (ilan bazli)
  - Bildirimler: `POST /SystemUsers/MyNotifications`
  - Profil ozeti (sinirli alan): `POST /Workers/GetSelfSummary`
- API'den veri gelmezse veya yetki yoksa mevcut tasarimi bozmamak icin mock veriler fallback olarak korunur.

## Ekran Bazli Eslesme ve Eksikler

### Bireysel - Login (`/login`)
- Kullanilan endpoint:
  - `POST /SystemUsers/Login`
- Ihtiyac duyulan veri:
  - `accessToken`, `refreshToken`, `systemUserId`
- Not:
  - Rol secimi UI'da var (Bireysel/Kurumsal), API token tarafinda kullanici tipi ayrimi response'dan dogrudan ayiklanmiyor; su an secilen role gore oturum etiketi tutuluyor.

### Bireysel - Home / Search / Job Detail (`/home`, `/search`, `/job/:id`)
- Kullanilan endpoint:
  - `POST /JobPostings/ListOpen`
- Ihtiyac duyulan veri:
  - Ilan basligi, sirket adi/logo, lokasyon, calisma tipi, ucret araligi, etiketler, yayinlanma zamani, detay aciklamasi
- Bulunan durum:
  - `JobPostingSummaryModel` yalnizca ozet alanlar veriyor (title, shift, wage, headCount).
- Eksik/uyumsuz:
  - Sirket adi/logo, lokasyon, etiketler, detay aciklama API ozetinde yok.
  - `GET/POST` tarzinda "ilan detay + isveren gorunur bilgileri" tek bir worker-friendly endpoint gerekli.

### Bireysel - Basvurularim (`/applications`)
- Kullanilan endpoint:
  - `POST /JobApplications/MyApplications`
- Ihtiyac duyulan veri:
  - Basvuru durumu, basvuru zamani, bagli ilan kimligi, QR/checkin kodu
- Bulunan durum:
  - `WorkerJobApplicationListItemModel` durum ve tarih veriyor.
- Eksik/uyumsuz:
  - QR kodu veya check-in tokeni bu response'ta yok.
  - Basvuru kartinda gereken ilan baslik/sirket/lokasyon bilgileri icin join endpoint ihtiyaci var.

### Bireysel - Check-in (`/checkin`)
- Olasi endpointler:
  - `POST /ShiftAssignments/CheckIn`
  - `POST /ShiftAssignments/CheckOut`
  - `POST /ShiftAssignments/MyAssignments`
- Ihtiyac duyulan veri:
  - QR'dan assignment eslestirme, anlik check-in/out gecmisi, assignment durumu
- Eksik/uyumsuz:
  - UI akisi QR metnini dogrudan uygulama tarafinda cozuluyor; API tarafi `assignmentId` ve `checkInTokenHash` bekliyor.
  - QR iceriginden assignment/token turetme kontrati dokumanda acik degil.

### Bireysel - Profil (`/profile`)
- Kullanilan endpoint (sinirli):
  - `POST /Workers/GetSelfSummary`
- Ihtiyac duyulan veri:
  - Ad-soyad, unvan, lokasyon, CV listesi, beceriler, deneyimler, gizlilik ayarlari
- Bulunan durum:
  - `WorkerSelfDetailModel` daha cok ozet metadata veriyor.
- Eksik/uyumsuz:
  - CV dosyalari, deneyim detaylari, ayar/gizlilik alanlari icin bu ekrana uygun tekil "profil full view model" endpoint baglantisi gerekiyor (`GetSelfFullDetail` ile daha yakin ama UI modeliyle birebir degil).

### Bireysel - Bildirimler (sheet)
- Kullanilan endpoint:
  - `POST /SystemUsers/MyNotifications`
- Ihtiyac duyulan veri:
  - Baslik, mesaj, okundu bilgisi, goreli zaman, bildirim tipi
- Bulunan durum:
  - Baslik/icerik/okundu durumu mevcut.
- Eksik/uyumsuz:
  - UI'daki tip siniflamasi (mulakat, basvuru, mesaj, sistem) API'de dogrudan net degil; templateCode -> UI kind mapping sozlesmesi gerekli.

### Kurumsal - Ilanlar (`/corporate/postings`)
- Kullanilan endpoint:
  - `POST /JobPostings/ListByEmployer`
- Ihtiyac duyulan veri:
  - Departman, lokasyon, tip, durum, goruntulenme, bugun yeni aday, aday sayisi
- Bulunan durum:
  - Ozet ilan modeli temel alanlari sagliyor.
- Eksik/uyumsuz:
  - Departman, goruntulenme, bugun yeni aday gibi KPI alanlari response'ta yok.

### Kurumsal - Adaylar / Operasyonlar (`/corporate/operations`)
- Kullanilan endpoint:
  - `POST /JobApplications/List` (ilan bazli)
- Ihtiyac duyulan veri:
  - Aday ad-soyad, unvan, lokasyon, eslesme skoru, basvuru durumu, basvuru tarihi
- Bulunan durum:
  - `JobApplicationListItemModel` yalnizca workerId + durum + tarih veriyor.
- Eksik/uyumsuz:
  - Aday kimlik kartini besleyecek profil verisi yok (ad, unvan, lokasyon, avatar, match score).
  - Isveren operasyon ekrani icin "application + worker summary composite" endpoint onerilir.

### Kurumsal - Sirket (`/corporate/company`)
- Potansiyel endpoint:
  - `POST /Employers/GetDetail`
- Ihtiyac duyulan veri:
  - Sirket tanitimi, sosyal baglantilar, ekip, guvenlik oturumlari, faturalama KPI
- Eksik/uyumsuz:
  - Mevcut endpoint daha cok isveren temel/profil odakli; UI'daki billing/security/session detaylarinin tam karsiligi yok.
  - Ayrica endpoint employerId talep ediyor; aktif kullanici-organization baglantisi akisi netlestirilmeli.

## Teknik Notlar

- Koruyucu yaklasimla tasarim bozulmadi: tum degisiklikler mevcut provider ve UI yapisini koruyup yalnizca veri kaynagini canli API ile zenginlestirecek sekilde uygulandi.
- Authentication bagimli endpointlerde token yoksa fallback davranisi aktif.
