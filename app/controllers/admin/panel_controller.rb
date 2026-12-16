module Admin
  # Yönetim paneli: sistemin genel durumu ve yönetim sayfalarına kısayollar (yalnızca admin).
  class PanelController < ApplicationController
    before_action :admin_gerekli

    def index
      @sayilar = {
        "Kullanıcı" => Kullanici.count,
        "Aktif grup" => CalismaGrubu.aktif.count,
        "Yaklaşan oturum" => CalismaOturumu.where(durum: "planlandi").where("baslangic >= ?", Time.current).count,
        "Bekleyen başvuru" => GrupUyesi.where(durum: "beklemede").count,
        "Ders" => Ders.count,
        "Duyuru" => Duyuru.count
      }
      @rollere_gore = Kullanici.group(:rol).count
      @son_kullanicilar = Kullanici.includes(:bolum).order(olusturma_tarihi: :desc).limit(5)
      @bekleyenler = GrupUyesi.where(durum: "beklemede").includes(:kullanici, grup: :ders).order(:basvuru_tarihi).limit(8)
      # Doluluk oranı en yüksek gruplar (JOIN + GROUP BY + aggregate)
      @dolu_gruplar = CalismaGrubu.aktif.joins(:ders)
                                  .joins("LEFT JOIN grup_uyesi gu ON gu.grup_id = calisma_grubu.id AND gu.durum = 'onaylandi'")
                                  .group("calisma_grubu.id, calisma_grubu.ad, calisma_grubu.kapasite, ders.kod, calisma_grubu.ders_id")
                                  .select("calisma_grubu.id, calisma_grubu.ad, calisma_grubu.kapasite, calisma_grubu.ders_id,
                                           ders.kod AS ders_kodu, COUNT(gu.kullanici_id) AS uye_sayisi")
                                  .order(Arel.sql("COUNT(gu.kullanici_id)::float / calisma_grubu.kapasite DESC"))
                                  .limit(5)
    end
  end
end
