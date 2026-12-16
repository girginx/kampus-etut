class DuyurularController < ApplicationController
  before_action :duyuruyu_bul, only: [:edit, :update, :destroy]
  before_action :yazabilir_olmali, only: [:new, :create]
  before_action :sahibi_olmali, only: [:edit, :update, :destroy]

  def index
    @bolumler = Bolum.order(:ad)
    @secili_bolum = params[:bolum_id].presence || mevcut_kullanici.bolum_id
    @duyurular = Duyuru.where(bolum_id: @secili_bolum).includes(:yazar, :bolum).yeniden_eskiye
  end

  def new
    @duyuru = Duyuru.new(bolum_id: mevcut_kullanici.bolum_id)
  end

  def create
    @duyuru = Duyuru.new(duyuru_parametreleri.merge(yazar: mevcut_kullanici))
    unless mevcut_kullanici.duyuru_yazabilir_mi?(@duyuru.bolum_id)
      return yetkisiz!("Yalnızca kendi bölümünüze duyuru yazabilirsiniz.")
    end

    if @duyuru.save
      redirect_to duyurular_path(bolum_id: @duyuru.bolum_id), notice: "Duyuru yayınlandı."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @duyuru.update(duyuru_parametreleri.except(:bolum_id))
      redirect_to duyurular_path(bolum_id: @duyuru.bolum_id), notice: "Duyuru güncellendi."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @duyuru.destroy!
    redirect_to duyurular_path(bolum_id: @duyuru.bolum_id), notice: "Duyuru silindi."
  end

  private

  def duyuruyu_bul
    @duyuru = Duyuru.find(params[:id])
  end

  def yazabilir_olmali
    return if mevcut_kullanici.admin? || mevcut_kullanici.bolum_yetkilisi?

    yetkisiz!("Duyuruları yalnızca bölüm yetkilileri yayınlayabilir.")
  end

  def sahibi_olmali
    return if mevcut_kullanici.admin? || @duyuru.yazar_id == mevcut_kullanici.id

    yetkisiz!("Bu duyuruyu yalnızca yazan kişi değiştirebilir.")
  end

  def duyuru_parametreleri
    params.require(:duyuru).permit(:bolum_id, :baslik, :icerik)
  end
end
