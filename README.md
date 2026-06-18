# MoodMeal Web

MoodMeal Web, kullanıcının ruh haline göre yemek öneren, tarifleri filtreleyen, favorileri saklayan, haftalık yemek planı oluşturan ve otomatik alışveriş listesi çıkaran Flutter tabanlı bir web uygulamasıdır.

## Projenin Amacı

Günlük yemek seçimini daha hızlı, kişisel ve planlı hale getirmek. Kullanıcı önce ruh halini seçer; uygulama buna uygun tarifleri gösterir, favorileri kaydeder, haftalık plan yapmaya yardımcı olur ve seçilen tariflerden alışveriş listesi üretir.

## Öne Çıkan Özellikler

- Ruh haline göre yemek önerileri: Enerjik, Mutlu, Sakin, Stresli, Odaklı, Yorgun
- Akıllı öneri kartı: ruh hali, süre ve favori bilgisine göre en uygun tarifi öne çıkarır
- Arama ve filtreleme: yemek, malzeme, kategori, süre ve favori filtresi
- Favori sistemi: seçilen tarifler tarayıcıda kalıcı saklanır
- Tarif detay ekranı: malzemeler, hazırlanış adımları ve ruh hali eşleşme sebebi
- Haftalık yemek planı: Pazartesi-Pazar günlerine tarif atanabilir
- Otomatik alışveriş listesi: plandaki tariflerin malzemelerini tek listede toplar
- Alışveriş listesini kopyalama: liste tek tıkla panoya kopyalanır
- Web dashboard tasarımı: geniş ekranda kontrol paneli ve sonuç alanı ayrı düzenlenmiştir

## Kullanılan Teknolojiler

- Flutter
- Dart
- Material 3
- SharedPreferences
- Flutter widget testleri

## Çalıştırma

```powershell
cd C:\Users\hp\Desktop\proje
flutter pub get
flutter run -d chrome
```

## Test Etme

```powershell
flutter analyze
flutter test
```

Mevcut testler şunları kontrol eder:

- Ruh hali seçiminin sonuçları değiştirmesi
- Arama kutusunun listeyi filtrelemesi
- Favorilerin kayıtlı şekilde yüklenmesi
- Tarif kartından detay ekranına geçilmesi
- Haftalık planın alışveriş listesi üretmesi
- Akıllı önerinin boş güne planlanabilmesi

## Sunum İçin Kısa Açıklama

MoodMeal Web, yemek seçme kararını ruh haliyle birleştiren bir planlama uygulamasıdır. Kullanıcı ruh halini seçerek kendisine uygun tarifleri görür, tarifleri favorilere ekler, haftalık yemek planı oluşturur ve sistem bu plana göre otomatik alışveriş listesi üretir. Projede Flutter ile responsive web arayüzü, yerel veri yönetimi, kalıcı favori ve plan saklama, arama/filtreleme ve test yazımı uygulanmıştır.

## Geliştirme Fikirleri

- Tarif sayısını artırmak
- Kullanıcı profili ve beslenme tercihi eklemek
- Gerçek tarif API entegrasyonu yapmak
- Besin değerleri ve kalori hesabı eklemek
- PDF veya yazdırılabilir haftalık plan çıktısı almak
