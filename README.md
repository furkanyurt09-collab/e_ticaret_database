# PostgreSQL E-Ticaret Veritabanı Yönetim Sistemi 🛒

Bu proje, bir e-ticaret platformunun arkasında çalışan kapsamlı bir ilişkisel veritabanı tasarımıdır. **PostgreSQL** kullanılarak geliştirilmiştir.

## 🚀 Proje Özellikleri

Bu veritabanı sistemi şunları yapabilir:
- **Dinamik Ürün Özellikleri:** JSONB veri tipi kullanılarak her kategoriye özel özellik (renk, RAM, beden vb.) tanımlama.
- **Otomatik Stok Takibi (Triggers):** Sipariş verildiğinde stoktan düşer, iptal edildiğinde stoğa geri ekler.
- **Finansal Tutarlılık:** Sipariş detayları değiştiğinde ana tutarı otomatik güncelleyen fonksiyonlar.
- **Denetim (Audit):** Ürün fiyat değişikliklerini (Eski/Yeni fiyat) loglayan güvenlik sistemi.
- **Gelişmiş Raporlama:** Müşteri segmentasyonu (VIP/Standart) ve ölü stok analizi yapan View'lar.

## 📂 Dosya Yapısı

- `01_tables.sql`: Veritabanı şeması ve tabloların kurulumu.
- `02_inserts.sql`: Test verileri (Ürünler, Müşteriler, Siparişler).
- `03_triggers.sql`: Otomasyonu sağlayan PL/pgSQL fonksiyonları ve triggerlar.
- `04_views_analysis.sql`: Raporlama ve analiz sorguları.

## 🛠 Kullanılan Teknolojiler

- **Veritabanı:** PostgreSQL
- **Editör:** DataGrip / pgAdmin
- **Tasarım:** DrawSQL

## 👨‍💻 Geliştirici

**Furkan Yurt** - Endüstri Mühendisi & Veri Meraklısı
