# Grup yöneticisinin başvuruları onaylaması / reddetmesi ve üyeyi çıkarması.
class UyeliklerController < ApplicationController
  before_action :hazirla

  def update
    karar = params[:karar]
    return yetkisiz!("Geçersiz işlem.") unless karar.in?(%w[onaylandi reddedildi ayrildi])

    # Transaction + satır kilidi: aynı anda iki onay verilse bile kapasite aşılmaz.
    # Veritabanındaki trg_kapasite_kontrol trigger'ı da aynı kuralı ikinci kez denetler.
    @grup.with_lock do
      @uyelik.update!(durum: karar, karar_tarihi: Time.current)
    end
    mesaj = { "onaylandi" => "Başvuru onaylandı.", "reddedildi" => "Başvuru reddedildi.", "ayrildi" => "Üye gruptan çıkarıldı." }[karar]
    redirect_to grup_path(@grup), notice: mesaj
  rescue ActiveRecord::StatementInvalid => e
    redirect_to grup_path(@grup), alert: veritabani_mesaji(e)
  end

  private

  def hazirla
    @grup = CalismaGrubu.find(params[:grup_id])
    unless mevcut_kullanici.admin? || mevcut_kullanici.yonetici_mi?(@grup)
      return yetkisiz!("Başvuruları yalnızca grup yöneticisi yönetebilir.")
    end

    @uyelik = GrupUyesi.find_by!(grup_id: @grup.id, kullanici_id: params[:id])
    yetkisiz!("Grup yöneticisinin üyeliği değiştirilemez.") if @uyelik.rol == "yonetici"
  end
end
