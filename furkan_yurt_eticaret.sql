-- 1. Kategoriler Tablosu
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    parent_id INTEGER, -- Ana kategorilerin parent_id'si NULL olabilir
    name VARCHAR(255) NOT NULL,
    description TEXT,
    CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id) REFERENCES categories (id)
);

-- 2. Ürünler Tablosu
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    category_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    sku VARCHAR(255) NOT NULL UNIQUE, -- Her ürünün barkodu benzersiz olmalı
    description TEXT,
    price DECIMAL(10, 2) NOT NULL, -- Fiyat alanı genişletildi
    stock_quantity INTEGER DEFAULT 0,
    attributes JSONB, -- JSONB null olabilir, her ürünün özelliği olmayabilir
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories (id)
);

-- 3. Müşteriler Tablosu
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE, -- Aynı mail ile 2. kayıt engellenir
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Teslimat Adresleri Tablosu
CREATE TABLE shipping_addresses (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    title VARCHAR(100) NOT NULL, -- Örn: Evim
    address_line TEXT NOT NULL,
    city VARCHAR(100) NOT NULL,
    zip_code VARCHAR(20) NOT NULL,
    country VARCHAR(100) NOT NULL,
    CONSTRAINT fk_shipping_customer FOREIGN KEY (customer_id) REFERENCES customers (id)
);

-- 5. Siparişler Tablosu
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    shipping_address_id INTEGER NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) DEFAULT 'Pending',
    total_amount DECIMAL(10, 2) NOT NULL,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers (id),
    CONSTRAINT fk_orders_address FOREIGN KEY (shipping_address_id) REFERENCES shipping_addresses (id)
);

-- 6. Sipariş Detayları Tablosu
CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders (id),
    CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products (id)
);

-- 7. Yorumlar Tablosu
CREATE TABLE reviews (
    id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL,
    customer_id INTEGER NOT NULL,
    rating INTEGER CHECK (rating >= 1 AND rating <= 5), -- Puan 1-5 arası olmalı
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES products (id),
    CONSTRAINT fk_reviews_customer FOREIGN KEY (customer_id) REFERENCES customers (id)
);



-- 1. KATEGORİLER
-- Ana kategorilerin parent_id'si NULL olur.
INSERT INTO categories (name, description, parent_id) VALUES
('Elektronik', 'Genel elektronik', NULL),          -- ID: 1
('Moda & Giyim', 'Giyim ürünleri', NULL),          -- ID: 2
('Müzik & Stüdyo', 'Müzik ekipmanları', NULL),     -- ID: 3
('Ev & Yaşam', 'Ev gereçleri', NULL),              -- ID: 4
('Spor & Outdoor', 'Spor malzemeleri', NULL),      -- ID: 5
('Kitap & Hobi', 'Hobi ürünleri', NULL),           -- ID: 6
('Bilgisayar', 'Laptop/PC', 1),                    -- ID: 7
('Akıllı Telefonlar', 'Telefonlar', 1),            -- ID: 8
('Oyun Konsolları', 'Konsollar', 1),               -- ID: 9
('Erkek Giyim', 'Erkek giyim', 2),                 -- ID: 10
('Ayakkabı & Çanta', 'Ayakkabılar', 2),            -- ID: 11
('Ses Kartları', 'Audio Interface', 3),            -- ID: 12
('Stüdyo Monitörleri', 'Hoparlörler', 3),          -- ID: 13
('Müzik Yazılımları', 'DAW/VST', 3),               -- ID: 14
('Kamp Malzemeleri', 'Çadır vb.', 5),              -- ID: 15
('Kozmetik', 'Kişisel bakım', NULL),               -- ID: 16
('Otomotiv', 'Araç ürünleri', NULL),               -- ID: 17
('Mutfak Gereçleri', 'Tencere vb.', 4),            -- ID: 18
('Parfüm', 'Parfümler', 16);                       -- ID: 19

-- 2. ALT KATEGORİLERİ EKLEME (Parent ID = Yukarıdaki ID'ler)
-- Şimdi yukarıdaki ana başlıklara detay ekliyoruz.

-- Elektronik (ID: 1) Altındakiler:
INSERT INTO categories (name, description, parent_id) VALUES
('Bilgisayar', 'Laptop, masaüstü ve tabletler', 1),                          -- ID: 7
('Akıllı Telefonlar', 'Android ve iOS telefonlar', 1),                       -- ID: 8
('Oyun Konsolları', 'PlayStation, Xbox ve konsol aksesuarları', 1);          -- ID: 9

-- Moda (ID: 2) Altındakiler:
INSERT INTO categories (name, description, parent_id) VALUES
('Erkek Giyim', 'Tişört, pantolon ve dış giyim', 2),                         -- ID: 10
('Ayakkabı & Çanta', 'Spor ve klasik ayakkabılar', 2);                       -- ID: 11

-- Müzik & Stüdyo (ID: 3) Altındakiler:
INSERT INTO categories (name, description, parent_id) VALUES
('Ses Kartları', 'USB, Thunderbolt ve Firewire ses kartları', 3),            -- ID: 12
('Stüdyo Monitörleri', 'Referans hoparlörler ve kulaklıklar', 3),            -- ID: 13
('Müzik Yazılımları', 'DAW programları ve VST pluginler', 3);                -- ID: 14

-- Spor (ID: 5) Altındakiler:
INSERT INTO categories (name, description, parent_id) VALUES
('Kamp Malzemeleri', 'Çadır, uyku tulumu ve kamp ekipmanları', 5);           -- ID: 15


-- 3. ÜRÜNLERİ YÜKLE (Artık ID'ler kesinlikle tutuyor)
INSERT INTO products (category_id, name, sku, price, stock_quantity, attributes) VALUES
-- ELEKTRONİK
(7, 'MacBook Air M2', 'APP-MBA-M2', 42000.00, 15, '{"brand": "Apple", "chip": "M2", "ram": "8GB"}'),
(7, 'Monster Tulpar T7', 'MON-TLP-T7', 38500.00, 8, '{"brand": "Monster", "gpu": "RTX 4060"}'),
(8, 'iPhone 15 Pro', 'APP-IP15-PRO', 75000.00, 20, '{"brand": "Apple", "storage": "128GB"}'),
(8, 'Samsung Galaxy S24 Ultra', 'SAM-S24-ULT', 68000.00, 12, '{"brand": "Samsung", "storage": "512GB"}'),
(9, 'PlayStation 5 Slim', 'SNY-PS5-SLM', 27000.00, 30, '{"brand": "Sony", "edition": "Digital"}'),
(9, 'Xbox Series X', 'MS-XBX-SRX', 26000.00, 25, '{"brand": "Microsoft", "storage": "1TB"}'),

-- MODA
(10, 'Mavi Jeans - Jake Slim', 'MAVI-JAKE-01', 1200.00, 100, '{"brand": "Mavi", "size": "32/30"}'),
(10, 'Lacoste Polo Yaka Tişört', 'LAC-POLO-WHT', 3500.00, 50, '{"brand": "Lacoste", "size": "L"}'),
(11, 'Nike Air Force 1', 'NKE-AF1-001', 4500.00, 40, '{"brand": "Nike", "size": 42}'),
(11, 'Adidas Ultraboost', 'ADS-ULT-BLK', 5200.00, 35, '{"brand": "Adidas", "size": 43}'),

-- MÜZİK
(12, 'Universal Audio Apollo Twin X', 'UAD-TWIN-X', 45000.00, 5, '{"brand": "Universal Audio", "dsp": "Duo"}'),
(12, 'Focusrite Scarlett 2i2', 'FOC-SCA-2i2', 8500.00, 60, '{"brand": "Focusrite", "gen": "4th"}'),
(13, 'Yamaha HS8 (Çift)', 'YAM-HS8-PR', 22000.00, 10, '{"brand": "Yamaha", "woofer": "8 inch"}'),
(14, 'FL Studio 21 Producer Edition', 'IMG-FL-PRO', 9500.00, 999, '{"brand": "Image-Line", "type": "DAW"}'),

-- EV & YAŞAM & DİĞER
(18, 'Karaca Bio Granit Tencere Seti', 'KAR-BIO-SET', 3500.00, 25, '{"brand": "Karaca", "pieces": 7}'),
(18, 'Philips Airfryer XXL', 'PHI-AF-XXL', 8900.00, 45, '{"brand": "Philips", "capacity": "7.3L"}'),
(15, 'Decathlon 4 Kişilik Çadır', 'DEC-TENT-4P', 4500.00, 30, '{"brand": "Quechua", "capacity": "4P"}'),
(19, 'Dior Sauvage Elixir', 'DIOR-SAV-ELX', 6500.00, 40, '{"brand": "Dior", "volume": "60ml"}'),
(19, 'Chanel Coco Mademoiselle', 'CHN-COCO-EDP', 7200.00, 35, '{"brand": "Chanel", "volume": "100ml"}'),
(17, 'Bosch Aerotwin Silecek Seti', 'BOS-WIP-AER', 650.00, 150, '{"brand": "Bosch", "size": "600mm"}');

-- 3. MÜŞTERİLER
INSERT INTO customers (first_name, last_name, email, phone, password_hash) VALUES
('Furkan', 'Yurt', 'furkan@example.com', '5551112233', 'hash_furkan_123'), -- ID: 1 (Admin/Sen)
('Ayşe', 'Yılmaz', 'ayse@mail.com', '5321234567', 'hash_ayse_456'),       -- ID: 2
('Mehmet', 'Demir', 'mehmet@tech.com', '5429876543', 'hash_mehmet_789'),   -- ID: 3
('Selin', 'Kaya', 'selin@music.com', '5351112233', 'hash_selin_321'),      -- ID: 4
('Burak', 'Can', 'burak@game.com', '5054445566', 'hash_burak_654'),        -- ID: 5
('Zeynep', 'Çelik', 'zeynep@design.com', '5337778899', 'hash_zeynep_987'), -- ID: 6
('Can', 'Öztürk', 'can@studio.com', '5300001122', 'hash_can_000'),         -- ID: 7
('Elif', 'Aksoy', 'elif@home.com', '5442223344', 'hash_elif_111'),         -- ID: 8
('Murat', 'Koç', 'murat@spor.com', '5326667788', 'hash_murat_222'),        -- ID: 9
('Gizem', 'Arslan', 'gizem@art.com', '5559990011', 'hash_gizem_333');      -- ID: 10

-- 1. TEMİZLİK: Her şeye temiz bir sayfa açıyoruz
TRUNCATE TABLE customers, shipping_addresses, orders, order_items, reviews RESTART IDENTITY CASCADE;

-- 2. MÜŞTERİLERİ EKLE (Önce bunlar oluşmalı ki ID alabilsinler)
INSERT INTO customers (first_name, last_name, email, phone, password_hash) VALUES
('Furkan', 'Yurt', 'furkan@example.com', '5551112233', 'hash_furkan_123'), -- ID: 1 Olacak
('Ayşe', 'Yılmaz', 'ayse@mail.com', '5321234567', 'hash_ayse_456'),       -- ID: 2
('Mehmet', 'Demir', 'mehmet@tech.com', '5429876543', 'hash_mehmet_789'),   -- ID: 3
('Selin', 'Kaya', 'selin@music.com', '5351112233', 'hash_selin_321'),      -- ID: 4
('Burak', 'Can', 'burak@game.com', '5054445566', 'hash_burak_654'),        -- ID: 5
('Zeynep', 'Çelik', 'zeynep@design.com', '5337778899', 'hash_zeynep_987'), -- ID: 6
('Can', 'Öztürk', 'can@studio.com', '5300001122', 'hash_can_000'),         -- ID: 7
('Elif', 'Aksoy', 'elif@home.com', '5442223344', 'hash_elif_111'),         -- ID: 8
('Murat', 'Koç', 'murat@spor.com', '5326667788', 'hash_murat_222'),        -- ID: 9
('Gizem', 'Arslan', 'gizem@art.com', '5559990011', 'hash_gizem_333');      -- ID: 10

-- 3. ADRESLERİ EKLE (Artık ID:1 var olduğu için hata vermeyecek)
INSERT INTO shipping_addresses (customer_id, title, address_line, city, zip_code, country) VALUES
-- Furkan (ID: 1)
(1, 'Ev Adresim', 'Bağdat Caddesi No:10 D:5', 'İstanbul', '34000', 'Türkiye'),
(1, 'Ofis', 'Teknopark B Blok No:3', 'İstanbul', '34100', 'Türkiye'),
-- Ayşe (ID: 2)
(2, 'Ev', 'Atatürk Mah. Lale Sok. No:5', 'Ankara', '06000', 'Türkiye'),
-- Mehmet (ID: 3)
(3, 'İş Yeri', 'Organize Sanayi Bölgesi 5. Cadde', 'Bursa', '16000', 'Türkiye'),
-- Selin (ID: 4)
(4, 'Stüdyo', 'Karanfil Sokak No:8 (Bodrum Kat)', 'İzmir', '35000', 'Türkiye'),
-- Burak (ID: 5)
(5, 'Yurt', 'Üniversite Kampüsü Yurt Binası', 'Eskişehir', '26000', 'Türkiye'),
-- Zeynep (ID: 6)
(6, 'Atölye', 'Sanat Sokağı No:20', 'Antalya', '07000', 'Türkiye'),
-- Can (ID: 7)
(7, 'Ev', 'Sahil Yolu No:45', 'Muğla', '48000', 'Türkiye'),
-- Elif (ID: 8)
(8, 'Yazlık', 'Ayvalık Merkez Mah.', 'Balıkesir', '10000', 'Türkiye'),
-- Murat (ID: 9)
(9, 'Spor Salonu', 'Fit City Center', 'İstanbul', '34300', 'Türkiye'),
-- Gizem (ID: 10)
(10, 'Ev', 'Çankaya Mah. 12. Cadde', 'Ankara', '06500', 'Türkiye');



-- 1. SİPARİŞ BAŞLIKLARINI OLUŞTURMA
-- Önce siparişin "kabuğunu" oluşturuyoruz. Toplam tutarları şimdilik manuel hesaplayıp yazıyoruz.
INSERT INTO orders (customer_id, shipping_address_id, status, total_amount) VALUES
(1, 1, 'Delivered', 117000.00), -- Sipariş ID: 1 (Furkan - Teknoloji alışverişi)
(4, 5, 'Shipped', 30500.00),    -- Sipariş ID: 2 (Selin - Stüdyo ekipmanı)
(5, 6, 'Processing', 27000.00), -- Sipariş ID: 3 (Burak - Oyun konsolu)
(2, 3, 'Pending', 12400.00),    -- Sipariş ID: 4 (Ayşe - Ev eşyası)
(10, 11, 'Delivered', 7200.00); -- Sipariş ID: 5 (Gizem - Parfüm)


-- 2. SİPARİŞ DETAYLARINI (SEPETİ) EKLEME
-- Burası çalıştığı an STOKLAR DÜŞECEK (Trigger sayesinde)
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
-- Sipariş 1 (Furkan): 1 MacBook Air + 1 iPhone 15 Pro
(1, 1, 1, 42000.00), -- Ürün ID 1 (MacBook)
(1, 3, 1, 75000.00), -- Ürün ID 3 (iPhone)

-- Sipariş 2 (Selin): 1 Ses Kartı + 1 Çift Hoparlör
(2, 12, 1, 8500.00),  -- Ürün ID 12 (Focusrite)
(2, 13, 1, 22000.00), -- Ürün ID 13 (Yamaha HS8)

-- Sipariş 3 (Burak): 1 PlayStation 5
(3, 5, 1, 27000.00),  -- Ürün ID 5 (PS5)

-- Sipariş 4 (Ayşe): 1 Airfryer + 1 Tencere Seti
(4, 16, 1, 8900.00), -- Ürün ID 16 (Airfryer)
(4, 15, 1, 3500.00), -- Ürün ID 15 (Tencere Seti)

-- Sipariş 5 (Gizem): 1 Chanel Parfüm
(5, 19, 1, 7200.00); -- Ürün ID 19 (Chanel)

-- 1. YORUMLARI EKLE
INSERT INTO reviews (product_id, customer_id, rating, comment) VALUES
-- Selin (Müzisyen) -> Focusrite Ses Kartı (ID: 12)
(12, 4, 5, 'Dip ses sorunu yok, gitarlarım artık kristal netliğinde duyuluyor. Tavsiye ederim.'),

-- Burak (Oyuncu) -> PlayStation 5 (ID: 5)
(5, 5, 5, 'Yükleme süreleri inanılmaz kısa, fan sesi neredeyse hiç yok. Harika bir konsol.'),

-- Ayşe (Ev Hanımı) -> Philips Airfryer (ID: 16)
(16, 2, 4, 'Patatesleri çok güzel yapıyor ama haznesi biraz daha büyük olabilirdi.'),

-- Mehmet (Teknoloji Sever) -> Monster Laptop (ID: 2)
(2, 3, 3, 'Performansı süper ama fan sesi uçak kalkıyor gibi. Kulaklıksız oynamak zor.'),

-- Gizem (Tasarımcı) -> Chanel Parfüm (ID: 19)
(19, 10, 5, 'Kalıcılığı mükemmel, sabah sıktım akşama kadar kokusu gitmedi.'),

-- Furkan (Yazılımcı) -> MacBook Air M2 (ID: 1)
(1, 1, 5, 'Pili asla bitmiyor, tüm gün kod yazıyorum şarj aletini yanıma almıyorum bile.'),

-- Zeynep (Tasarımcı) -> Mavi Jeans (ID: 7 - Mavi Jeans ID'si önceki adımda 7. sıradaydı, kontrol edelim: ID 10 olabilir)
-- Not: Önceki ürün yüklemesinde Mavi Jeans ID 7 (Elektronik altındakiler bitince 7. sırada kategori 10'a ait ürün)
-- Ürün ID'lerini tam tutturmak için yukarıdaki listeyi referans alıyoruz:
-- Mavi Jeans ID'si: 7 (Kategori 7'den sonra ürünler 1'den başlıyor)
-- Düzeltme: Ürün ID'leri SERIAL olduğu için 1'den 19'a kadar gitti.
-- Mavi Jeans ID'si: 7
(7, 6, 4, 'Kumaşı çok kaliteli ama bir beden büyük almanızı öneririm.');

SELECT
    o.id as siparis_no,
    c.first_name || ' ' || c.last_name as musteri,
    p.name as urun,
    oi.quantity as adet,
    p.attributes ->> 'brand' as marka -- JSON içinden marka bilgisini çekiyoruz
FROM orders o
JOIN customers c ON o.customer_id = c.id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id;

select * from categories;
select * from products;
TRUNCATE TABLE products RESTART IDENTITY CASCADE;
TRUNCATE TABLE categories, products RESTART IDENTITY CASCADE;

-- 1. TEMİZLİK: Müşteriler ve onlara bağlı olan (Adres, Sipariş vb.) tabloları temizle
TRUNCATE TABLE customers, shipping_addresses, orders, order_items, reviews RESTART IDENTITY CASCADE;

select * from orders;

SELECT
    o.id AS Siparis_No,
    c.first_name || ' ' || c.last_name AS Musteri,
    o.status AS Durum,
    p.name AS Urun,
    oi.quantity AS Adet,
    oi.unit_price AS Satis_Fiyati,
    p.stock_quantity AS Kalan_Stok
FROM orders o
JOIN customers c ON o.customer_id = c.id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
ORDER BY o.id;

select * from reviews;

--- Hangi ürünün kaç yorumu var ve ortalama puanı kaç?
SELECT
    p.name AS Urun_Adi,
    COUNT(r.id) AS Yorum_Sayisi,
    ROUND(AVG(r.rating), 1) AS Ortalama_Puan
FROM products p
JOIN reviews r ON p.id = r.product_id
GROUP BY p.name
ORDER BY Ortalama_Puan DESC;


-- Hiç satılmayan ürünleri listele
SELECT
    c.name AS Kategori,
    p.name AS Urun_Adi,
    p.sku AS Stok_Kodu,
    p.price AS Fiyat,
    p.stock_quantity AS Depodaki_Stok_Adedi,
    (p.price * p.stock_quantity) AS Bagli_Sermaye -- Bu ürünlerde ne kadar paramız yatıyor?
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
LEFT JOIN categories c ON p.category_id = c.id
WHERE oi.id IS NULL -- İşte sihirli kısım burası: Sipariş detayı OLMAYANLAR
ORDER BY Bagli_Sermaye DESC; -- En çok paramızı bağlayan ürünü en üste al


CREATE OR REPLACE FUNCTION calculate_order_total(p_order_id INTEGER)
RETURNS DECIMAL(10, 2) AS $$
DECLARE
    v_total DECIMAL(10, 2);
BEGIN
    -- 1. Sipariş detaylarına git, o siparişe ait satırları bul
    -- 2. (Miktar * Birim Fiyat) işlemini yap ve hepsini topla (SUM)
    -- 3. Eğer sipariş boşsa (NULL), sonucu 0 olarak döndür (COALESCE)
    SELECT COALESCE(SUM(quantity * unit_price), 0)
    INTO v_total
    FROM order_items
    WHERE order_id = p_order_id;

    -- Hesaplanan değeri dışarı fırlat
    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

-- Sadece hesapla ve ekrana yazdır
SELECT calculate_order_total(2) AS Siparis_2_Gercek_Toplam;

SELECT
    id AS Siparis_No,
    total_amount AS Tabloda_Yazan_Tutar,
    calculate_order_total(id) AS Hesaplanan_Gercek_Tutar,
    (total_amount - calculate_order_total(id)) AS Fark -- Fark 0 olmalı
FROM orders
ORDER BY id;

CREATE OR REPLACE FUNCTION update_order_total_trigger_func()
RETURNS TRIGGER AS $$
DECLARE
    v_order_id INTEGER;
BEGIN
    -- Eğer işlem silme (DELETE) ise, silinen kaydın (OLD) sipariş ID'sini al
    IF (TG_OP = 'DELETE') THEN
        v_order_id := OLD.order_id;
    -- Eğer işlem ekleme (INSERT) veya güncelleme (UPDATE) ise, yeni kaydın (NEW) sipariş ID'sini al
    ELSE
        v_order_id := NEW.order_id;
    END IF;

    -- İlgili siparişin toplam tutarını hesapla ve güncelle
    UPDATE orders
    SET total_amount = calculate_order_total(v_order_id)
    WHERE id = v_order_id;

    RETURN NULL; -- After trigger olduğu için dönüş değeri önemsizdir
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auto_update_order_total
AFTER INSERT OR UPDATE OR DELETE ON order_items
FOR EACH ROW
EXECUTE FUNCTION update_order_total_trigger_func();

SELECT id, total_amount FROM orders WHERE id = 1;

-- Sipariş 1'e PS5 (Product ID: 5) ekliyoruz
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (1, 5, 1, 27000.00);

SELECT id, total_amount FROM orders WHERE id = 1;

CREATE OR REPLACE FUNCTION stock_status(p_product_id INTEGER)
RETURNS VARCHAR(20) AS $$
DECLARE
    v_stock INTEGER;
    v_status VARCHAR(20);
BEGIN
    -- 1. Ürünün güncel stok miktarını çek
    SELECT stock_quantity INTO v_stock
    FROM products
    WHERE id = p_product_id;

    -- 2. Eğer ürün yoksa (NULL dönerse) bilgi ver
    IF v_stock IS NULL THEN
        RETURN 'Ürün Yok';
    END IF;

    -- 3. Mantıksal kontrolleri yap (IF-ELSE Yapısı)
    IF v_stock = 0 THEN
        v_status := 'Tükendi 🔴';
    ELSIF v_stock <= 10 THEN
        v_status := 'Az 🟠'; -- Kritik seviye
    ELSIF v_stock <= 50 THEN
        v_status := 'Orta 🟡';
    ELSE
        v_status := 'Bol 🟢';
    END IF;

    -- 4. Durumu döndür
    RETURN v_status;
END;
$$ LANGUAGE plpgsql;

-- Tek bir ürün için test (Örn: FL Studio - 999 stok ile "Bol" olmalı)
SELECT name, stock_quantity, stock_status(id)
FROM products
WHERE id = 14;

-- Kritik seviyedeki bir ürün için test (Örn: Apollo Twin - 5 stok ile "Az" olmalı)
SELECT name, stock_quantity, stock_status(id)
FROM products
WHERE id = 12;

CREATE OR REPLACE VIEW v_stock_report AS
SELECT
    p.id,
    c.name AS Kategori,
    p.name AS Urun,
    p.stock_quantity AS Stok_Adedi,
    stock_status(p.id) AS Durum -- Fonksiyonumuzu burada kullanıyoruz
FROM products p
JOIN categories c ON p.category_id = c.id
ORDER BY p.stock_quantity; -- En az olanları en üste getir

SELECT * FROM v_stock_report;

CREATE TABLE product_price_logs (
    id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL,
    old_price DECIMAL(10, 2), -- Eski Fiyat
    new_price DECIMAL(10, 2), -- Yeni Fiyat
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Değişim Zamanı
    changed_by VARCHAR(100) DEFAULT CURRENT_USER -- Değiştiren Kullanıcı (Veritabanı kullanıcısı)
);

CREATE OR REPLACE FUNCTION log_price_change_func()
RETURNS TRIGGER AS $$
BEGIN
    -- Sadece FİYAT sütunu değiştiyse çalış
    -- OLD: Güncellemeden önceki satır verisi
    -- NEW: Güncellemeden sonraki satır verisi
    IF OLD.price <> NEW.price THEN
        INSERT INTO product_price_logs (product_id, old_price, new_price)
        VALUES (OLD.id, OLD.price, NEW.price);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_audit_price_change
AFTER UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION log_price_change_func();

UPDATE products
SET price = 48000.00
WHERE id = 1; -- MacBook Air M2'nin ID'si

SELECT * FROM product_price_logs ORDER BY changed_at DESC;

CREATE OR REPLACE FUNCTION restore_stock_on_cancel_func()
RETURNS TRIGGER AS $$
BEGIN
    -- Kontrol: Sipariş durumu 'Cancelled' yapıldıysa VE eskiden 'Cancelled' değilse
    -- (Yani ilk kez iptal ediliyorsa)
    IF NEW.status = 'Cancelled' AND OLD.status <> 'Cancelled' THEN

        -- order_items tablosundan bu siparişe ait ürünleri bul
        -- ve products tablosundaki stoklarını artır
        UPDATE products p
        SET stock_quantity = p.stock_quantity + oi.quantity
        FROM order_items oi
        WHERE p.id = oi.product_id
          AND oi.order_id = NEW.id;

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_restore_stock
AFTER UPDATE ON orders
FOR EACH ROW
EXECUTE FUNCTION restore_stock_on_cancel_func();

SELECT id, name, stock_quantity FROM products WHERE id = 1;

-- Sipariş Başlığı (Durum: Pending)
INSERT INTO orders (customer_id, shipping_address_id, total_amount, status)
VALUES (1, 1, 42000.00, 'Pending') RETURNING id;

-- Diyelim ki Sipariş ID: 6 döndü.
-- Sipariş Detayı (1 Adet MacBook)
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (6, 1, 1, 42000.00);

SELECT id, name, stock_quantity FROM products WHERE id = 1;


UPDATE orders
SET status = 'Cancelled'
WHERE id = 6; -- Az önce oluşturduğun siparişin ID'si

SELECT id, name, stock_quantity FROM products WHERE id = 1;


SELECT
    c.id AS Museri_ID,
    c.first_name || ' ' || c.last_name AS Ad_Soyad,

    -- Toplam Sipariş Sayısı
    COUNT(o.id) AS Toplam_Siparis,

    -- Toplam Harcama (NULL ise 0 yaz)
    COALESCE(SUM(o.total_amount), 0) AS Toplam_Harcama,

    -- Ortalama Sepet Tutarı (Virgülden sonra 2 hane)
    COALESCE(ROUND(AVG(o.total_amount), 2), 0) AS Ortalama_Sepet

FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
-- İptal edilen siparişleri ciroya dahil etmemek için filtre:
-- AND o.status <> 'Cancelled' (İsteğe bağlı bu satırı açabilirsin)
GROUP BY c.id, c.first_name, c.last_name
ORDER BY Toplam_Harcama DESC; -- En çok kazandıran en üstte


CREATE OR REPLACE VIEW v_customer_summary AS
SELECT
    c.id,
    c.first_name || ' ' || c.last_name AS Ad_Soyad,
    COUNT(o.id) AS Siparis_Adedi,
    COALESCE(SUM(o.total_amount), 0) AS Ciro,
    COALESCE(ROUND(AVG(o.total_amount), 2), 0) AS Ort_Sepet,

    -- Müşteri Segmentasyonu (Otomatik Etiketleme)
    CASE
        WHEN SUM(o.total_amount) > 50000 THEN 'VIP Müşteri 💎'
        WHEN SUM(o.total_amount) > 10000 THEN 'Sadık Müşteri 🥇'
        WHEN SUM(o.total_amount) > 0 THEN 'Standart Müşteri 👤'
        ELSE 'Potansiyel Müşteri (Alım Yok) ⚪'
    END AS Segment

FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id AND o.status != 'Cancelled' -- İptalleri cirodan düş
GROUP BY c.id, c.first_name, c.last_name;


SELECT * FROM v_customer_summary ORDER BY Ciro DESC;

