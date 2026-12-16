module Admin
  class KullanicilarController < ApplicationController
    before_action :admin_gerekli

    def index
      @kullanicilar = Kullanici.includes(:bolum).order(:rol, :ad)
    end

    def update
      kullanici = Kullanici.find(params[:id])
      return yetkisiz!("Kendi rolünüzü değiştiremezsiniz.") if kullanici == mevcut_kullanici
      return yetkisiz!("Geçersiz rol.") unless params[:rol].in?(Kullanici::ROLLER)

      kullanici.update!(rol: params[:rol])
      redirect_to admin_kullanicilar_path, notice: "#{kullanici.tam_ad} artık #{kullanici.rol_adi}."
    end
  end
end
