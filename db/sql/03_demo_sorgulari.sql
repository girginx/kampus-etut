SELECT 'bolum' AS tablo, count(*) AS satir FROM bolum
UNION ALL SELECT 'kullanici',       count(*) FROM kullanici
UNION ALL SELECT 'ders',            count(*) FROM ders
UNION ALL SELECT 'calisma_grubu',   count(*) FROM calisma_grubu
UNION ALL SELECT 'grup_uyesi',      count(*) FROM grup_uyesi
UNION ALL SELECT 'calisma_oturumu', count(*) FROM calisma_oturumu
UNION ALL SELECT 'oturum_katilim',  count(*) FROM oturum_katilim
UNION ALL SELECT 'duyuru',          count(*) FROM duyuru;

SELECT g.id, d.kod, g.ad AS grup, k.ad || ' ' || k.soyad AS yonetici,
       count(gu2.kullanici_id) FILTER (WHERE gu2.durum = 'onaylandi') || ' / ' || g.kapasite AS doluluk
  FROM calisma_grubu g
  JOIN ders d        ON d.id = g.ders_id
  JOIN grup_uyesi gu ON gu.grup_id = g.id AND gu.rol = 'yonetici'
  JOIN kullanici k   ON k.id = gu.kullanici_id
  LEFT JOIN grup_uyesi gu2 ON gu2.grup_id = g.id
 GROUP BY g.id, d.kod, g.ad, k.ad, k.soyad, g.kapasite
 ORDER BY g.id;

SELECT d.kod, d.ad AS ders,
       count(DISTINCT g.id)                                         AS grup_sayisi,
       count(gu.kullanici_id) FILTER (WHERE gu.durum = 'onaylandi') AS toplam_uye
  FROM ders d
  LEFT JOIN calisma_grubu g ON g.ders_id = d.id AND g.durum = 'aktif'
  LEFT JOIN grup_uyesi gu   ON gu.grup_id = g.id
 GROUP BY d.id, d.kod, d.ad
 ORDER BY grup_sayisi DESC, toplam_uye DESC;

SELECT email, rol, left(sifre_hash, 29) || '...' AS sifre_hash FROM kullanici LIMIT 4;

INSERT INTO grup_uyesi (grup_id, kullanici_id, durum)
VALUES (7, 6, 'onaylandi'), (7, 7, 'onaylandi');

INSERT INTO oturum_katilim (oturum_id, kullanici_id) VALUES (2, 8);

INSERT INTO calisma_oturumu (grup_id, olusturan_id, konu, baslangic, bitis, konum)
SELECT 1, 4, 'Çakışan oturum', baslangic + INTERVAL '1 hour', bitis + INTERVAL '1 hour', 'B-101'
  FROM calisma_oturumu WHERE id = 2;

INSERT INTO calisma_oturumu (grup_id, olusturan_id, konu, baslangic, bitis, konum)
VALUES (1, 4, 'Ters zaman', now() + INTERVAL '5 day', now() + INTERVAL '4 day', 'B-101');

UPDATE grup_uyesi SET rol = 'yonetici' WHERE grup_id = 1 AND kullanici_id = 5;

INSERT INTO grup_uyesi (grup_id, kullanici_id) VALUES (1, 5);

INSERT INTO duyuru (bolum_id, yazar_id, baslik, icerik) VALUES (1, 4, 'Yetkisiz', 'x');

DELETE FROM bolum WHERE id = 1;
