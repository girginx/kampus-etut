class PanelController < ApplicationController
  def index
    k = mevcut_kullanici
    @yaklasan = CalismaOturumu.joins(grup: :uyelikler)
                              .where(grup_uyesi: { kullanici_id: k.id, durum: "onaylandi" })
                              .where(durum: "planlandi", baslangic: Time.current..7.days.from_now)
                              .includes(grup: :ders).order(:baslangic)
    @uyelikler = k.uyelikler.includes(grup: :ders).where.not(durum: "ayrildi").order(basvuru_tarihi: :desc)
    yonetilen = k.uyelikler.where(rol: "yonetici").select(:grup_id)
    @bekleyen_basvurular = GrupUyesi.where(grup_id: yonetilen, durum: "beklemede").includes(:kullanici, :grup)
    @duyurular = Duyuru.where(bolum_id: k.bolum_id).includes(:yazar).yeniden_eskiye.limit(5)
  end
end
