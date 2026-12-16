module Api
  # GET    /api/groups           -> 200 grup listesi (?ders=BIL301 ile filtre)
  # GET    /api/groups/:id       -> 200 grup detayı | 404
  # POST   /api/groups           -> 201 oluşturuldu | 401 | 422
  # PATCH  /api/groups/:id       -> 200 güncellendi | 401 | 403 | 422
  # DELETE /api/groups/:id       -> 204 silindi | 401 | 403
  class GroupsController < BaseController
    before_action :kimlik_gerekli, only: [:create, :update, :destroy]
    before_action :grubu_bul, only: [:show, :update, :destroy]
    before_action :yetki_kontrol, only: [:update, :destroy]

    def index
      gruplar = CalismaGrubu.aktif.includes(:ders).order(:id)
      gruplar = gruplar.joins(:ders).where(ders: { kod: params[:ders].to_s.upcase }) if params[:ders].present?
      sayilar = GrupUyesi.where(grup_id: gruplar.map(&:id), durum: "onaylandi").group(:grup_id).count
      render json: gruplar.map { |g| grup_json(g, sayilar[g.id] || 0) }
    end

    def show
      render json: grup_json(@grup, @grup.onayli_uye_sayisi).merge(
        yonetici: @grup.yonetici&.tam_ad,
        oturumlar: @grup.oturumlar.order(:baslangic).map { |o| SessionsController.oturum_json(o) }
      )
    end

    def create
      grup = CalismaGrubu.new(grup_parametreleri.merge(olusturan: api_kullanicisi))
      return dogrulama_hatasi(grup) unless grup.valid?

      grup = CalismaGrubu.olustur_ve_yonetici_ata!(grup_parametreleri, api_kullanicisi)
      render json: grup_json(grup, 1), status: :created, location: api_group_url(grup)
    end

    def update
      if @grup.update(grup_parametreleri)
        render json: grup_json(@grup, @grup.onayli_uye_sayisi)
      else
        dogrulama_hatasi(@grup)
      end
    end

    def destroy
      @grup.destroy!
      head :no_content
    end

    private

    def grubu_bul
      @grup = CalismaGrubu.find(params[:id])
    end

    def yetki_kontrol
      return if api_kullanicisi.admin? || api_kullanicisi.yonetici_mi?(@grup)

      render json: { hata: "Bu grubu yalnızca grup yöneticisi veya admin değiştirebilir" }, status: :forbidden
    end

    def grup_parametreleri
      params.require(:group).permit(:ders_id, :ad, :aciklama, :kapasite)
    end

    def grup_json(g, uye_sayisi)
      { id: g.id, ad: g.ad, aciklama: g.aciklama, ders: { id: g.ders_id, kod: g.ders.kod, ad: g.ders.ad },
        kapasite: g.kapasite, onayli_uye_sayisi: uye_sayisi, durum: g.durum }
    end
  end
end
