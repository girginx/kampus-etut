class GirisController < ApplicationController
  skip_before_action :giris_gerekli, only: [:new, :create]

  def new
    redirect_to root_path if giris_yapti_mi?
  end

  def create
    kullanici = Kullanici.giris_yap(params[:email], params[:sifre])
    if kullanici
      donus = session[:donus_adresi]
      reset_session # session fixation saldırısına karşı girişte yeni oturum kimliği
      session[:kullanici_id] = kullanici.id
      redirect_to(donus || root_path, notice: "Hoş geldiniz, #{kullanici.ad}!")
    else
      flash.now[:alert] = "E-posta veya şifre hatalı."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to giris_path, notice: "Çıkış yaptınız."
  end
end
