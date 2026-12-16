class DerslerController < ApplicationController
  before_action :dersi_bul, only: [:edit, :update, :destroy]
  before_action :yonetebilir_olmali, except: [:index]

  def index
    @dersler = Ders.includes(:bolum).order(:kod)
  end

  def new
    @ders = Ders.new(bolum_id: mevcut_kullanici.bolum_id, donem: "guz")
  end

  def create
    @ders = Ders.new(ders_parametreleri)
    return yetkisiz! unless ders_yonetebilir?(@ders.bolum_id)

    if @ders.save
      redirect_to dersler_path, notice: "Ders eklendi."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    yetkisiz! unless ders_yonetebilir?(@ders.bolum_id)
  end

  def update
    return yetkisiz! unless ders_yonetebilir?(@ders.bolum_id)

    if @ders.update(ders_parametreleri)
      redirect_to dersler_path, notice: "Ders güncellendi."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    return yetkisiz! unless ders_yonetebilir?(@ders.bolum_id)

    if @ders.destroy
      redirect_to dersler_path, notice: "Ders silindi."
    else
      redirect_to dersler_path, alert: "Bu derse bağlı çalışma grupları olduğu için ders silinemez."
    end
  end

  private

  def dersi_bul
    @ders = Ders.find(params[:id])
  end

  def yonetebilir_olmali
    return if mevcut_kullanici.admin? || mevcut_kullanici.bolum_yetkilisi?

    yetkisiz!("Dersleri yalnızca admin ve bölüm yetkilileri yönetebilir.")
  end

  # Bölüm yetkilisi yalnızca kendi bölümünün derslerini yönetir.
  def ders_yonetebilir?(bolum_id)
    mevcut_kullanici.admin? || mevcut_kullanici.bolum_id == bolum_id.to_i
  end

  def ders_parametreleri
    params.require(:ders).permit(:bolum_id, :kod, :ad, :donem)
  end
end
