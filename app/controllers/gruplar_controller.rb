class GruplarController < ApplicationController
  before_action :grubu_bul, except: [:index, :new, :create]
  before_action :yonetici_veya_admin, only: [:edit, :update, :destroy]

  def index
    @dersler = Ders.order(:kod)
    @gruplar = CalismaGrubu.aktif.includes(:ders).order(:ders_id, :ad)
    @gruplar = @gruplar.where(ders_id: params[:ders_id]) if params[:ders_id].present?
    if params[:q].present?
      # Kullanıcı girdisi parametre olarak bağlanır (SQL injection'a karşı); LIKE özel karakterleri kaçışlanır.
      @gruplar = @gruplar.where("calisma_grubu.ad ILIKE ?", "%#{CalismaGrubu.sanitize_sql_like(params[:q])}%")
    end
    @doluluk = GrupUyesi.where(grup_id: @gruplar.map(&:id), durum: "onaylandi").group(:grup_id).count
  end

  def show
    @uyelik = mevcut_kullanici.uyelikler.find_by(grup_id: @grup.id)
    @onayli_uyeler = @grup.onayli_uyeler.includes(:kullanici).order(:rol, :basvuru_tarihi)
    @bekleyenler = @grup.bekleyenler.includes(:kullanici)
    @oturumlar = @grup.oturumlar.order(baslangic: :desc)
    @yonetebilir = yonetebilir?
  end

  def new
    @grup = CalismaGrubu.new(kapasite: 6, ders_id: params[:ders_id])
  end

  def create
    @grup = CalismaGrubu.new(grup_parametreleri.merge(olusturan: mevcut_kullanici))
    if @grup.valid?
      @grup = CalismaGrubu.olustur_ve_yonetici_ata!(grup_parametreleri, mevcut_kullanici)
      redirect_to grup_path(@grup), notice: "Grup oluşturuldu. Grubun yöneticisi sizsiniz."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @grup.update(grup_parametreleri.merge(durum_parametresi))
      redirect_to grup_path(@grup), notice: "Grup güncellendi."
    else
      render :edit, status: :unprocessable_entity
    end
  rescue ActiveRecord::StatementInvalid => e
    redirect_to edit_grup_path(@grup), alert: veritabani_mesaji(e)
  end

  def destroy
    @grup.destroy!
    redirect_to gruplar_path, notice: "Grup silindi."
  end

  # Öğrencinin gruba katılma talebi: durum "beklemede" olarak açılır, yönetici onaylar.
  def basvur
    uyelik = GrupUyesi.find_by(grup_id: @grup.id, kullanici_id: mevcut_kullanici.id)
    if uyelik.nil?
      @grup.uyelikler.create!(kullanici: mevcut_kullanici, durum: "beklemede")
      redirect_to grup_path(@grup), notice: "Katılma talebiniz gönderildi. Grup yöneticisinin onayını bekliyor."
    elsif uyelik.durum.in?(%w[reddedildi ayrildi])
      uyelik.update!(durum: "beklemede", basvuru_tarihi: Time.current, karar_tarihi: nil)
      redirect_to grup_path(@grup), notice: "Katılma talebiniz yeniden gönderildi."
    else
      redirect_to grup_path(@grup), alert: "Bu gruba zaten başvurdunuz."
    end
  end

  def ayril
    uyelik = GrupUyesi.find_by!(grup_id: @grup.id, kullanici_id: mevcut_kullanici.id)
    return redirect_to(grup_path(@grup), alert: "Grup yöneticisi gruptan ayrılamaz; grubu silebilir.") if uyelik.rol == "yonetici"

    uyelik.update!(durum: "ayrildi")
    redirect_to grup_path(@grup), notice: "Gruptan ayrıldınız."
  end

  private

  def grubu_bul
    @grup = CalismaGrubu.find(params[:id])
  end

  def yonetebilir?
    mevcut_kullanici.admin? || mevcut_kullanici.yonetici_mi?(@grup)
  end

  def yonetici_veya_admin
    yetkisiz!("Bu grubu yalnızca grup yöneticisi veya admin düzenleyebilir.") unless yonetebilir?
  end

  def grup_parametreleri
    params.require(:calisma_grubu).permit(:ders_id, :ad, :aciklama, :kapasite)
  end

  def durum_parametresi
    durum = params.dig(:calisma_grubu, :durum)
    durum.in?(%w[aktif arsiv]) ? { durum: durum } : {}
  end
end
