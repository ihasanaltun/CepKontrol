CepKontrol

CepKontrol, kullanıcıların günlük ve aylık gelir-gider takibi yapabildiği, bütçe limiti belirleyebildiği ve harcama analizlerini görüntüleyebildiği Flutter tabanlı kişisel bütçe takip uygulamasıdır.

Grup Adı ve Ekip Üyeleri

Grup Adı:İlteriş
Mobil Uygulama Adı: CepKontrol

Ekip Üyesi Sorumlu Olduğu Branch Görev ve Modüller;

-Hacı Hasan Altun `main`, `feat/core-db`,
Proje iskeleti, `main.dart`, `transaction_model.dart`, 
`dashboard_screen.dart` (Ana Ekran), 
`daily_limit_card.dart`

-Muhammed Enes Yıldırım `feat/transactions-budget`, 
`transactions_screen.dart`, 
`add_edit_transaction_screen.dart`, 
`budget_settings_screen.dart`

-Abdurrahman Başer `feat/charts-api`, 
`analytics_currency_screen.dart`, 
`currency_model.dart`, 
`summary_metric_card.dart`

Uygulamanın Temel Özellikleri

Günlük harcama limiti hesaplama ve ilerleme çubuğu takibi
Gelir ve gider işlemlerini ekleme, listeleme, düzenleme ve silme
Kategori ve ödeme yöntemine göre işlem sınıflandırma
Aylık bütçe hedefi belirleme ve güncel harcama özeti
Harcama analizleri ve döviz kuru bilgisi görüntüleme
Açık ve koyu tema (Dark/Light Mode) desteği

Kullanılması Planlanan Teknolojiler

Mobil Çatı: Flutter (Dart)
Yerel Veritabanı: SQLite (`sqflite`)
Durum Yönetimi (State Management):`provider`
Grafik ve Görselleştirme:`fl_chart`
Ağ / API İstekleri:`http` (Döviz kuru verileri için)
Sürüm Kontrolü:Git & GitHub

Proje Klasör Yapısı

text
lib/
├── models/      Veri modelleri (TransactionModel vb.)
├── providers/   Durum yönetimi (State Management)
├── screens/     Uygulama ekranları
├── services/    Veritabanı ve API servisleri
├── widgets/     Ortak kullanılan arayüz bileşenleri
└── main.dart    Uygulama başlangıç ve navigasyon dosyası