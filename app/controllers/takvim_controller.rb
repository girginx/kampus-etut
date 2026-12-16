class TakvimController < ApplicationController
  def index
    @hafta = params[:hafta].to_i.clamp(-52, 52)
    @hafta_basi = Date.current.beginning_of_week + @hafta.weeks
    aralik = @hafta_basi.beginning_of_day..(@hafta_basi + 6.days).end_of_day
    # Öğrencinin onaylı üyesi olduğu grupların bu haftaki oturumları.
    oturumlar = CalismaOturumu.joins(grup: :uyelikler)
                              .where(grup_uyesi: { kullanici_id: mevcut_kullanici.id, durum: "onaylandi" })
                              .where(baslangic: aralik).where.not(durum: "iptal")
                              .includes(grup: :ders).order(:baslangic)
    @gunler = (0..6).map { |i| @hafta_basi + i.days }
    @gune_gore = oturumlar.group_by { |o| o.baslangic.to_date }
  end
end
