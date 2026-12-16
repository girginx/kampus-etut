-- Örnek verideki oturum tarihleri yükleme gününe göre oluşturulur.
-- Örnek veri 6 Kasım 2026'da yüklendiyse, oturumları bugüne taşımak için:
UPDATE calisma_oturumu
   SET baslangic = baslangic + (CURRENT_DATE - DATE '2026-11-06') * INTERVAL '1 day',
       bitis     = bitis     + (CURRENT_DATE - DATE '2026-11-06') * INTERVAL '1 day';
