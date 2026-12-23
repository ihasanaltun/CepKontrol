# CepKontrol (Akıllı Bütçe Yönetimi)

CepKontrol, özellikle üniversite öğrencilerinin günlük ve aylık gelir-gider takibi yapabildiği, bütçe ve kategori limiti belirleyebildiği, harcama analizlerini grafiklerle görüntüleyebildiği ve döviz kuru bilgilerini takip edebildiği Flutter tabanlı kişisel bütçe yönetimi uygulamasıdır.

**Ders:** BST3007 Mobil Uygulama Geliştirme  
**Depo:** https://github.com/ihasanaltun/CepKontrol

## Grup Adı ve Ekip Üyeleri

- **Grup Adı:** İlteriş
- **Mobil Uygulama Adı:** CepKontrol (Akıllı Bütçe Yönetimi)

| Ekip Üyesi | Öğrenci No | GitHub | Sorumlu Olduğu Branch | Görev ve Modüller |
| :--- | :---: | :--- | :--- | :--- |
| Hacı Hasan Altun | 240508029 | [@ihasanaltun](https://github.com/ihasanaltun) | `main`, `feat/core-db` | Proje iskeleti, `main.dart`, `transaction_model.dart`, `dashboard_screen.dart` (Ana Ekran), `daily_limit_card.dart` |
| Muhammed Enes Yıldırım | 240508014 | [@humanisde](https://github.com/humanisde) | `feat/transactions-budget`, `style/ui-darkmode-polish` | `transactions_screen.dart`, `add_edit_transaction_screen.dart`, `budget_settings_screen.dart`, ortak Material 3 tema / Dark Mode düzenlemeleri |
| Abdurrahman Başer | 240508001 | [@abdurrahmanbaser](https://github.com/abdurrahmanbaser) | `feat/charts-api` | `analytics_currency_screen.dart`, `currency_model.dart`, `summary_metric_card.dart` |

## Uygulamanın Temel Özellikleri

- Günlük harcama limiti hesaplama ve ilerleme çubuğu takibi
- Gelir ve gider işlemlerini ekleme, listeleme, düzenleme ve geri alma (Undo) destekli silme
- Kategori ve ödeme yöntemine göre işlem sınıflandırma, arama ve çoklu filtreleme
- Aylık bütçe hedefi belirleme, düzenlenebilir kategori limitleri ve güncel harcama özeti
- Harcama analizleri (donut grafik) ve döviz/altın kuru bilgisi görüntüleme
- Açık ve koyu tema (Dark/Light Mode) desteği

## Güncel Durum (Aşama 1)

- 5 işlevsel ekranın temel arayüzleri ve ekranlar arası gezinme altyapısı geçici (mock) verilerle çalışır durumda.
- Ortak Material Design 3 teması, Açık/Karanlık Tema uyumu ve `CustomPaint` tabanlı özel grafikler **PR #1** ve **PR #3** ile `main` dalına birleştirildi.
- Tüm `.dart` dosyalarında standart `package:flutter/material.dart` import yapısı kullanılıyor.

## Kullanılan ve Planlanan Teknolojiler

- **Mobil Çatı:** Flutter (Dart) — Material Design 3 *(Aktif)*
- **Grafik ve Görselleştirme:** Yerleşik `CustomPaint` *(Aşama 1'de aktif)* / `fl_chart` *(ileri aşamalar için planlanan)*
- **Yerel Veritabanı:** SQLite (`sqflite`) *(Planlanan)*
- **Tercih Saklama:** `shared_preferences` *(Planlanan)*
- **Durum Yönetimi (State Management):** `provider` *(Planlanan)*
- **Ağ / API İstekleri:** `http` (Döviz kuru verileri için) *(Planlanan)*
- **Sürüm Kontrolü:** Git & GitHub

## Proje Klasör Yapısı

```text
lib/
├── models/      Veri modelleri (TransactionModel, CurrencyModel)
├── providers/   Durum yönetimi (State Management - planlanan)
├── screens/     Uygulama ekranları (5 ekran)
├── services/    Veritabanı ve API servisleri (planlanan)
├── widgets/     Ortak kullanılan arayüz bileşenleri (DailyLimitCard, SummaryMetricCard)
└── main.dart    Uygulama başlangıç, tema ve navigasyon dosyası
