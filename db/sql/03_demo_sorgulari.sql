-- =====================================================================
--  CANLI DEMO — pgAdmin sürümü
--  KULLANIM: Tüm dosyayı çalıştırmayın. Bir sorguyu fareyle seçin, F5'e basın.
--  Sonuç alttaki "Data Output" sekmesinde, hatalar "Messages" sekmesinde görünür.
--  Hata testleri veriyi değiştirmez; demo istediğiniz kadar tekrar çalıştırılabilir.
-- =====================================================================


-- 1) TABLOLAR VE SATIR SAYILARI -----------------------------------------
SELECT 'bolum' AS tablo, count(*) AS satir FROM bolum
UNION ALL SELECT 'kullanici',       count(*) FROM kullanici
UNION ALL SELECT 'ders',            count(*) FROM ders
UNION ALL SELECT 'calisma_grubu',   count(*) FROM calisma_grubu
UNION ALL SELECT 'grup_uyesi',      count(*) FROM grup_uyesi
UNION ALL SELECT 'calisma_oturumu', count(*) FROM calisma_oturumu
UNION ALL SELECT 'oturum_katilim',  count(*) FROM oturum_katilim
UNION ALL SELECT 'duyuru',          count(*) FROM duyuru;


-- 2) JOIN — Gruplar: ders, yönetici ve doluluk --------------------------
SELECT g.id, d.kod, g.ad AS grup, k.ad || ' ' || k.soyad AS yonetici,
       count(gu2.kullanici_id) FILTER (WHERE gu2.durum = 'onaylandi') || ' / ' || g.kapasite AS doluluk
  FROM calisma_grubu g
  JOIN ders d        ON d.id = g.ders_id
  JOIN grup_uyesi gu ON gu.grup_id = g.id AND gu.rol = 'yonetici'
  JOIN kullanici k   ON k.id = gu.kullanici_id
  LEFT JOIN grup_uyesi gu2 ON gu2.grup_id = g.id
 GROUP BY g.id, d.kod, g.ad, k.ad, k.soyad, g.kapasite
 ORDER BY g.id;


-- 3) GROUP BY — En çok çalışma grubu olan dersler -----------------------
SELECT d.kod, d.ad AS ders,
       count(DISTINCT g.id)                                         AS grup_sayisi,
       count(gu.kullanici_id) FILTER (WHERE gu.durum = 'onaylandi') AS toplam_uye
  FROM ders d
  LEFT JOIN calisma_grubu g ON g.ders_id = d.id AND g.durum = 'aktif'
  LEFT JOIN grup_uyesi gu   ON gu.grup_id = g.id
 GROUP BY d.id, d.kod, d.ad
 ORDER BY grup_sayisi DESC, toplam_uye DESC;


-- 4) Şifreler bcrypt ile saklanıyor (düz metin yok) ---------------------
SELECT email, rol, left(sifre_hash, 29) || '...' AS sifre_hash FROM kullanici LIMIT 4;


-- =====================================================================
--  KURAL TESTLERİ — her biri bilerek HATA verir (Messages sekmesine bakın)
-- =====================================================================

-- K1) Kapasite: "Graf Algoritmaları" grubu 3 kişilik, şu an 2 kişi.
--     İki kişi birden eklenmek isteniyor -> 3. kişi sığar, 4. kişi reddedilir.
INSERT INTO grup_uyesi (grup_id, kullanici_id, durum)
VALUES (7, 6, 'onaylandi'), (7, 7, 'onaylandi');


-- K2) Gruba üye olmayan öğrenci oturuma katılamaz
INSERT INTO oturum_katilim (oturum_id, kullanici_id) VALUES (2, 8);


-- K3) Aynı grubun saatleri çakışan iki oturumu olamaz
INSERT INTO calisma_oturumu (grup_id, olusturan_id, konu, baslangic, bitis, konum)
SELECT 1, 4, 'Çakışan oturum', baslangic + INTERVAL '1 hour', bitis + INTERVAL '1 hour', 'B-101'
  FROM calisma_oturumu WHERE id = 2;


-- K4) Bitiş saati başlangıçtan önce olamaz
INSERT INTO calisma_oturumu (grup_id, olusturan_id, konu, baslangic, bitis, konum)
VALUES (1, 4, 'Ters zaman', now() + INTERVAL '5 day', now() + INTERVAL '4 day', 'B-101');


-- K5) Bir grubun ikinci yöneticisi olamaz
UPDATE grup_uyesi SET rol = 'yonetici' WHERE grup_id = 1 AND kullanici_id = 5;


-- K6) Aynı kişi aynı gruba iki kez başvuramaz
INSERT INTO grup_uyesi (grup_id, kullanici_id) VALUES (1, 5);


-- K7) Öğrenci duyuru yazamaz
INSERT INTO duyuru (bolum_id, yazar_id, baslik, icerik) VALUES (1, 4, 'Yetkisiz', 'x');


-- K8) Öğrencisi olan bölüm silinemez (yabancı anahtar korur)
DELETE FROM bolum WHERE id = 1;
