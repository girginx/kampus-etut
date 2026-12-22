SET TIME ZONE 'Europe/Istanbul';
CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO bolum (ad, fakulte) VALUES
 ('Bilgisayar Mühendisliği', 'Mühendislik Fakültesi'),
 ('Elektrik-Elektronik Mühendisliği', 'Mühendislik Fakültesi'),
 ('Matematik', 'Fen Fakültesi');

INSERT INTO kullanici (bolum_id, ad, soyad, email, sifre_hash, rol) VALUES
 (1, 'Sistem', 'Yöneticisi', 'admin@kampus.edu.tr',  crypt('Demo1234!', gen_salt('bf', 10)), 'admin'),
 (1, 'Ayşe',   'Demir',      'ayse.demir@kampus.edu.tr', crypt('Demo1234!', gen_salt('bf', 10)), 'bolum_yetkilisi'),
 (3, 'Kemal',  'Arslan',     'kemal.arslan@kampus.edu.tr', crypt('Demo1234!', gen_salt('bf', 10)), 'bolum_yetkilisi'),
 (1, 'Mehmet', 'Yılmaz',     'mehmet.yilmaz@ogr.kampus.edu.tr', crypt('Demo1234!', gen_salt('bf', 10)), 'ogrenci'),
 (1, 'Zeynep', 'Kaya',       'zeynep.kaya@ogr.kampus.edu.tr',   crypt('Demo1234!', gen_salt('bf', 10)), 'ogrenci'),
 (1, 'Can',    'Öztürk',     'can.ozturk@ogr.kampus.edu.tr',    crypt('Demo1234!', gen_salt('bf', 10)), 'ogrenci'),
 (1, 'Elif',   'Şahin',      'elif.sahin@ogr.kampus.edu.tr',    crypt('Demo1234!', gen_salt('bf', 10)), 'ogrenci'),
 (2, 'Burak',  'Çelik',      'burak.celik@ogr.kampus.edu.tr',   crypt('Demo1234!', gen_salt('bf', 10)), 'ogrenci'),
 (2, 'Selin',  'Aydın',      'selin.aydin@ogr.kampus.edu.tr',   crypt('Demo1234!', gen_salt('bf', 10)), 'ogrenci'),
 (3, 'Emre',   'Koç',        'emre.koc@ogr.kampus.edu.tr',      crypt('Demo1234!', gen_salt('bf', 10)), 'ogrenci'),
 (3, 'Deniz',  'Polat',      'deniz.polat@ogr.kampus.edu.tr',   crypt('Demo1234!', gen_salt('bf', 10)), 'ogrenci');

INSERT INTO ders (bolum_id, kod, ad, donem) VALUES
 (1, 'BIL301', 'Veritabanı Sistemleri',        'guz'),
 (1, 'BIL205', 'Veri Yapıları ve Algoritmalar', 'guz'),
 (1, 'BIL342', 'Web Programlama',              'guz'),
 (2, 'EEM211', 'Devre Analizi',                'guz'),
 (3, 'MAT101', 'Analiz I',                     'guz'),
 (3, 'MAT221', 'Lineer Cebir',                 'guz');

INSERT INTO calisma_grubu (ders_id, olusturan_id, ad, aciklama, kapasite) VALUES
 (1, 4,  'SQL Ustaları',        'Normalizasyon ve JOIN pratikleri', 5),
 (1, 5,  'Vize Hazırlık DB',    'Geçmiş vize soruları çözümü',      4),
 (2, 6,  'Algoritma Kampı',     'Haftalık LeetCode seti',           6),
 (3, 7,  'Web Projeleri',       'Dönem projesi dayanışması',        5),
 (4, 8,  'Devre Çözüm Grubu',   'Thevenin / Norton tekrarları',     4),
 (5, 10, 'Limit-Türev Etüdü',   'Final öncesi yoğun tekrar',        6),
 (2, 4,  'Graf Algoritmaları',  'BFS, DFS, Dijkstra',               3);

INSERT INTO grup_uyesi (grup_id, kullanici_id, rol, durum, karar_tarihi)
SELECT id, olusturan_id, 'yonetici', 'onaylandi', olusturma_tarihi FROM calisma_grubu;

INSERT INTO grup_uyesi (grup_id, kullanici_id, durum, karar_tarihi) VALUES
 (1, 5,  'onaylandi',  now()), (1, 6, 'onaylandi', now()), (1, 7, 'onaylandi', now()),
 (1, 9,  'beklemede',  NULL),
 (2, 4,  'onaylandi',  now()), (2, 6, 'reddedildi', now()),
 (3, 4,  'onaylandi',  now()), (3, 5, 'onaylandi', now()), (3, 7, 'beklemede', NULL),
 (4, 4,  'onaylandi',  now()), (4, 6, 'onaylandi', now()),
 (5, 9,  'onaylandi',  now()),
 (6, 11, 'onaylandi',  now()), (6, 8, 'onaylandi', now()),
 (7, 5,  'onaylandi',  now());

INSERT INTO calisma_oturumu (grup_id, olusturan_id, konu, baslangic, bitis, konum, durum) VALUES
 (1, 4, '3NF ve BCNF örnekleri',  date_trunc('day', now()) - INTERVAL '6 day' + TIME '14:00', date_trunc('day', now()) - INTERVAL '6 day' + TIME '16:00', 'Kütüphane Etüt Odası 3', 'tamamlandi'),
 (1, 4, 'JOIN türleri pratik',    date_trunc('day', now()) + INTERVAL '1 day' + TIME '15:00', date_trunc('day', now()) + INTERVAL '1 day' + TIME '17:00', 'Kütüphane Etüt Odası 3', 'planlandi'),
 (2, 5, 'Vize 2024 soruları',     date_trunc('day', now()) + INTERVAL '2 day' + TIME '10:00', date_trunc('day', now()) + INTERVAL '2 day' + TIME '12:00', 'Online (Meet)',          'planlandi'),
 (3, 6, 'Dinamik programlama',    date_trunc('day', now()) - INTERVAL '3 day' + TIME '18:00', date_trunc('day', now()) - INTERVAL '3 day' + TIME '20:00', 'Mühendislik B-204',      'tamamlandi'),
 (3, 6, 'Greedy algoritmalar',    date_trunc('day', now()) + INTERVAL '3 day' + TIME '18:00', date_trunc('day', now()) + INTERVAL '3 day' + TIME '20:00', 'Mühendislik B-204',      'planlandi'),
 (4, 7, 'REST API tasarımı',      date_trunc('day', now()) + INTERVAL '4 day' + TIME '13:00', date_trunc('day', now()) + INTERVAL '4 day' + TIME '15:00', 'Online (Zoom)',          'planlandi'),
 (6, 10,'Türev uygulamaları',     date_trunc('day', now()) + INTERVAL '1 day' + TIME '09:00', date_trunc('day', now()) + INTERVAL '1 day' + TIME '11:00', 'Fen Fak. Etüt Salonu',   'planlandi');

INSERT INTO oturum_katilim (oturum_id, kullanici_id, durum) VALUES
 (1, 4, 'katildi'), (1, 5, 'katildi'), (1, 6, 'gelmedi'), (1, 7, 'katildi'),
 (2, 4, 'katilacak'), (2, 5, 'katilacak'), (2, 7, 'katilacak'),
 (3, 5, 'katilacak'), (3, 4, 'katilacak'),
 (4, 6, 'katildi'), (4, 4, 'katildi'), (4, 5, 'gelmedi'),
 (5, 6, 'katilacak'), (5, 4, 'katilacak'),
 (6, 7, 'katilacak'), (6, 4, 'katilacak'), (6, 6, 'katilacak'),
 (7, 10,'katilacak'), (7, 11,'katilacak');

INSERT INTO duyuru (bolum_id, yazar_id, baslik, icerik) VALUES
 (1, 2, 'Vize haftası etüt odaları', 'Kütüphane etüt odaları vize haftasında 22:00''ye kadar açıktır.'),
 (1, 2, 'BIL301 ek ofis saati',      'Perşembe 14:00-16:00 arası ek ofis saati düzenlenecektir.'),
 (3, 3, 'MAT101 tekrar dersi',       'Cumartesi 10:00''da Fen Fakültesi amfisinde tekrar dersi yapılacaktır.'),
 (2, 1, 'EEM laboratuvar duyurusu',  'Devre laboratuvarı bu hafta etüt grupları için de açıktır.');
