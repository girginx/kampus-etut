UPDATE calisma_oturumu
   SET baslangic = baslangic + (CURRENT_DATE - DATE '2026-11-06') * INTERVAL '1 day',
       bitis     = bitis     + (CURRENT_DATE - DATE '2026-11-06') * INTERVAL '1 day';
