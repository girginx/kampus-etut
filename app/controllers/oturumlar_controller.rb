class OturumlarController < ApplicationController
  before_action :grubu_bul, only: [:new, :create]
  before_action :oturumu_bul, except: [:new, :create]
  before_action :uye_olmali, only: [:new, :create]
  before_action :duzenleyebilir_olmali, only: [:edit, :update, :destroy, :yoklama]

  def show
    @katilimlar = @oturum.katilimlar.includes(:kullanici).order(:kayit_tarihi)
    @katilim = @katilimlar.find { |k| k.kullanici_id == mevcut_kullanici.id }
    @uye_mi = mevcut_kullanici.onayli_uye_mi?(@grup)
    @duzenleyebilir = duzenleyebilir?
  end

  def new
    baslangic = 1.day.from_now.change(hour: 15)
    @oturum = @grup.oturumlar.new(baslangic: baslangic, bitis: baslangic + 2.hours)
  end

  def create
    @oturum = @grup.oturumlar.new(oturum_parametreleri.merge(olusturan: mevcut_kullanici))
    if @oturum.save
      # Oturumu planlayan kişi otomatik olarak katılımcı listesine eklenir.
      @oturum.katilimlar.create!(kullanici: mevcut_kullanici)
      redirect_to oturum_path(@oturum), notice: "Oturum planlandı."
    else
      render :new, status: :unprocessable_entity
    end
  rescue ActiveRecord::StatementInvalid => e
    @oturum.errors.add(:base, veritabani_mesaji(e).include?("exclusion") ? "Bu grubun aynı saatlerde başka bir oturumu var." : veritabani_mesaji(e))
    render :new, status: :unprocessable_entity
  end

  def edit; end

  def update
    if @oturum.update(oturum_parametreleri.merge(durum_parametresi))
      redirect_to oturum_path(@oturum), notice: "Oturum güncellendi."
    else
      render :edit, status: :unprocessable_entity
    end
  rescue ActiveRecord::StatementInvalid => e
    @oturum.errors.add(:base, veritabani_mesaji(e).include?("exclusion") ? "Bu grubun aynı saatlerde başka bir oturumu var." : veritabani_mesaji(e))
    render :edit, status: :unprocessable_entity
  end

  def destroy
    @oturum.destroy!
    redirect_to grup_path(@grup), notice: "Oturum silindi."
  end

  # Katılım: yalnızca grubun onaylı üyeleri (trg_katilim_uyelik_kontrol trigger'ı da denetler).
  def katil
    @oturum.katilimlar.create!(kullanici: mevcut_kullanici)
    redirect_to oturum_path(@oturum), notice: "Oturuma katılacağınızı bildirdiniz."
  rescue ActiveRecord::RecordNotUnique
    redirect_to oturum_path(@oturum), alert: "Bu oturuma zaten kayıtlısınız."
  rescue ActiveRecord::StatementInvalid => e
    redirect_to oturum_path(@oturum), alert: veritabani_mesaji(e)
  end

  def vazgec
    @oturum.katilimlar.where(kullanici_id: mevcut_kullanici.id).delete_all
    redirect_to oturum_path(@oturum), notice: "Katılımınız kaldırıldı."
  end

  # Yoklama: grup yöneticisi her katılımcı için katildi / gelmedi işaretler (tek transaction).
  def yoklama
    durumlar = params.fetch(:yoklama, {}).permit!.to_h
    OturumKatilim.transaction do
      @oturum.katilimlar.each do |k|
        yeni = durumlar[k.kullanici_id.to_s]
        k.update!(durum: yeni) if yeni.in?(OturumKatilim::DURUMLAR.keys)
      end
    end
    redirect_to oturum_path(@oturum), notice: "Yoklama kaydedildi."
  end

  private

  def grubu_bul
    @grup = CalismaGrubu.find(params[:grup_id])
  end

  def oturumu_bul
    @oturum = CalismaOturumu.find(params[:id])
    @grup = @oturum.grup
  end

  def uye_olmali
    return if mevcut_kullanici.admin? || mevcut_kullanici.onayli_uye_mi?(@grup)

    yetkisiz!("Oturumu yalnızca grubun onaylı üyeleri planlayabilir.")
  end

  def duzenleyebilir?
    mevcut_kullanici.admin? || mevcut_kullanici.yonetici_mi?(@grup) || @oturum.olusturan_id == mevcut_kullanici.id
  end

  def duzenleyebilir_olmali
    yetkisiz!("Bu oturumu yalnızca planlayan kişi veya grup yöneticisi değiştirebilir.") unless duzenleyebilir?
  end

  def oturum_parametreleri
    params.require(:calisma_oturumu).permit(:konu, :konum, :baslangic, :bitis)
  end

  def durum_parametresi
    durum = params.dig(:calisma_oturumu, :durum)
    durum.in?(CalismaOturumu::DURUMLAR.keys) ? { durum: durum } : {}
  end
end
