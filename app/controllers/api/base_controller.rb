# REST API: JSON döner. Okuma uçları herkese açıktır; yazma uçları HTTP Basic (e-posta + şifre) ister.
# API çerez kullanmadığı için CSRF token'ına ihtiyaç duymaz (ActionController::API).
module Api
  class BaseController < ActionController::API
    include ActionController::HttpAuthentication::Basic::ControllerMethods

    rescue_from ActiveRecord::RecordNotFound do
      render json: { hata: "Kayıt bulunamadı" }, status: :not_found
    end
    rescue_from ActionController::ParameterMissing do |e|
      render json: { hata: "Eksik parametre: #{e.param}" }, status: :bad_request
    end
    rescue_from ActiveRecord::StatementInvalid do |e|
      pg = e.cause
      mesaj = pg.respond_to?(:result) && pg.result ? pg.result.error_field(PG::Result::PG_DIAG_MESSAGE_PRIMARY) : "Veritabanı kuralı ihlal edildi"
      render json: { hata: mesaj }, status: :unprocessable_entity
    end

    private

    def api_kullanicisi
      @api_kullanicisi ||= authenticate_with_http_basic { |email, sifre| Kullanici.giris_yap(email, sifre) }
    end

    def kimlik_gerekli
      return if api_kullanicisi

      response.headers["WWW-Authenticate"] = 'Basic realm="Kampus Etut API"'
      render json: { hata: "Kimlik doğrulama gerekli" }, status: :unauthorized
    end

    def dogrulama_hatasi(kayit)
      render json: { hata: "Doğrulama hatası", detay: kayit.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
