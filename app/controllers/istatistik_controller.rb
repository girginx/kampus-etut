class IstatistikController < ApplicationController
  def index
    # JOIN + GROUP BY + aggregate: derslere göre aktif grup ve onaylı üye sayıları.
    # Sorgu metninde kullanıcı girdisi yoktur.
    @dersler = Ders.joins(:bolum)
                   .joins("LEFT JOIN calisma_grubu g ON g.ders_id = ders.id AND g.durum = 'aktif'")
                   .joins("LEFT JOIN grup_uyesi gu ON gu.grup_id = g.id AND gu.durum = 'onaylandi'")
                   .group("ders.id, ders.kod, ders.ad, bolum.ad")
                   .select("ders.id, ders.kod, ders.ad, bolum.ad AS bolum_adi,
                            COUNT(DISTINCT g.id) AS grup_sayisi, COUNT(gu.kullanici_id) AS uye_sayisi")
                   .order("grup_sayisi DESC, uye_sayisi DESC, ders.kod")

    # Tamamlanan oturumlarda katılım oranı (yoklama istatistiği).
    @katilim = CalismaGrubu.joins(oturumlar: :katilimlar)
                           .where(calisma_oturumu: { durum: "tamamlandi" })
                           .group("calisma_grubu.id, calisma_grubu.ad")
                           .select("calisma_grubu.id, calisma_grubu.ad,
                                    COUNT(*) FILTER (WHERE oturum_katilim.durum = 'katildi') AS katilan,
                                    COUNT(*) AS kayitli")
                           .order("calisma_grubu.ad")

    @ozet = {
      grup: CalismaGrubu.aktif.count,
      uye: GrupUyesi.where(durum: "onaylandi").distinct.count(:kullanici_id),
      oturum: CalismaOturumu.where(durum: "planlandi").where("baslangic >= ?", Time.current).count
    }
  end
end
