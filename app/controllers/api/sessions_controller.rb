module Api
  # GET /api/sessions             -> 200 yaklaşan oturumlar (?group_id=1 ile filtre)
  # GET /api/sessions/:id         -> 200 oturum detayı ve katılımcı sayısı | 404
  # (Rails'in giriş "session"ı ile karıştırılmasın: burada session = çalışma oturumu.)
  class SessionsController < BaseController
    def self.oturum_json(o)
      { id: o.id, grup_id: o.grup_id, konu: o.konu, konum: o.konum,
        baslangic: o.baslangic.iso8601, bitis: o.bitis.iso8601, durum: o.durum }
    end

    def index
      oturumlar = CalismaOturumu.order(:baslangic)
      oturumlar = if params[:group_id].present?
                    oturumlar.where(grup_id: params[:group_id])
                  else
                    oturumlar.where(durum: "planlandi").where("baslangic >= ?", Time.current)
                  end
      render json: oturumlar.limit(100).map { |o| self.class.oturum_json(o) }
    end

    def show
      oturum = CalismaOturumu.find(params[:id])
      render json: self.class.oturum_json(oturum).merge(
        katilimci_sayisi: oturum.katilimlar.count,
        katilim: oturum.katilimlar.group(:durum).count
      )
    end
  end
end
