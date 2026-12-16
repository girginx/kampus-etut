class ApplicationController < ActionController::Base
  # CSRF koruması: her form gizli bir authenticity_token taşır; token'ı olmayan POST/PATCH/DELETE reddedilir.
  protect_from_forgery with: :exception

  before_action :giris_gerekli
  helper_method :mevcut_kullanici, :giris_yapti_mi?

  rescue_from ActiveRecord::RecordNotFound do
    render file: Rails.public_path.join("404.html"), status: :not_found, layout: false
  end

  private

  # Oturum (session) yönetimi: kullanıcı kimliği Rails'in şifrelenmiş ve imzalı session çerezinde tutulur.
  def mevcut_kullanici
    return @mevcut_kullanici if defined?(@mevcut_kullanici)

    @mevcut_kullanici = session[:kullanici_id] && Kullanici.find_by(id: session[:kullanici_id])
  end

  def giris_yapti_mi? = mevcut_kullanici.present?

  def giris_gerekli
    return if giris_yapti_mi?

    session[:donus_adresi] = request.fullpath if request.get?
    redirect_to giris_path, alert: "Devam etmek için giriş yapın."
  end

  def admin_gerekli
    yetkisiz! unless mevcut_kullanici.admin?
  end

  def yetkisiz!(mesaj = "Bu işlem için yetkiniz yok.")
    redirect_back fallback_location: root_path, alert: mesaj
  end

  # Veritabanı kısıtları ve trigger'lar ihlal edildiğinde PostgreSQL'in mesajını kullanıcıya gösterir.
  def veritabani_mesaji(hata)
    pg = hata.cause
    if pg.respond_to?(:result) && pg.result
      pg.result.error_field(PG::Result::PG_DIAG_MESSAGE_PRIMARY)
    else
      "İşlem veritabanı kuralına takıldı."
    end
  end
end
