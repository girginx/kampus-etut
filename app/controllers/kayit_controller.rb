class KayitController < ApplicationController
  skip_before_action :giris_gerekli

  def new
    @kullanici = Kullanici.new
  end

  def create
    # rol parametresi kabul edilmez: kayıt olan herkes "ogrenci" olur (yetki yükseltmeye karşı).
    @kullanici = Kullanici.new(kayit_parametreleri.merge(rol: "ogrenci"))
    if @kullanici.save
      reset_session
      session[:kullanici_id] = @kullanici.id
      redirect_to root_path, notice: "Kaydınız oluşturuldu. Hoş geldiniz!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def kayit_parametreleri
    params.require(:kullanici).permit(:ad, :soyad, :email, :bolum_id, :sifre, :sifre_tekrar)
  end
end
